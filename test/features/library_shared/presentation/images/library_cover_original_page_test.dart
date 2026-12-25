import 'dart:io' as io;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/app/theme/app_theme_family.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/library_shared/data/providers/library_cover_providers.dart';
import 'package:y300/features/library_shared/data/services/library_cover_decode_scheduler.dart';
import 'package:y300/features/library_shared/data/services/library_cover_store.dart';
import 'package:y300/features/library_shared/domain/models/library_cover_asset.dart';
import 'package:y300/features/library_shared/presentation/images/library_cover_original_page.dart';
import 'package:y300/shared/widgets/image_lightbox/image_lightbox_page.dart';

import '../../../../test_support/localized_test_app.dart';

Future<io.File> _writeTestPng(
  io.Directory dir,
  String name, {
  required int width,
  required int height,
  required bool whiteBorder,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = whiteBorder ? Colors.white : const Color(0xFF1F2A44),
  );
  canvas.drawRect(
    Rect.fromLTWH(width * 0.25, height * 0.25, width * 0.5, height * 0.5),
    Paint()
      ..color = whiteBorder ? const Color(0xFF222222) : const Color(0xFFE0A458),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  final file = io.File('${dir.path}/$name');
  await file.writeAsBytes(Uint8List.sublistView(data!));
  return file;
}

final class _FakeCoverStore implements LibraryCoverStore {
  _FakeCoverStore(this.file);

  final io.File file;

  @override
  Future<int> calculateUsageBytes() async => 0;

  @override
  Future<void> deleteAsset(String assetId) async {}

  @override
  Future<void> deleteOlderRevisions(LibraryCoverAssetRef asset) async {}

  @override
  Future<io.File> ensureAvailable(LibraryCoverAssetRef asset) async => file;

  @override
  Future<io.File> fileFor(LibraryCoverAssetRef asset) async => file;

  @override
  Future<void> installLocalFile({
    required LibraryCoverAssetRef asset,
    required String sourcePath,
  }) async {}

  @override
  Future<void> invalidate(LibraryCoverAssetRef asset) async {}
}

void main() {
  late io.Directory tempDir;

  setUp(() async {
    tempDir = await io.Directory.systemTemp.createTemp('y300_cover_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildPage({
    required io.File file,
    required LibraryCoverAssetRef asset,
    required bool eInk,
    Brightness brightness = Brightness.light,
  }) {
    final theme = AppTheme.build(
      family: AppThemeFamily.warmPaper,
      brightness: brightness,
      eInkMode: eInk,
    );
    return ProviderScope(
      key: ValueKey<String>('scope-${asset.assetId}'),
      overrides: [
        libraryCoverStoreProvider.overrideWithValue(_FakeCoverStore(file)),
        libraryCoverDecodeSchedulerProvider.overrideWithValue(
          LibraryCoverDecodeScheduler(maxConcurrent: 2),
        ),
      ],
      child: LocalizedTestApp(
        theme: theme,
        darkTheme: theme,
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        home: EInkModeScope(
          enabled: eInk,
          child: LibraryCoverOriginalPage(
            key: ValueKey<String>(asset.assetId),
            asset: asset,
          ),
        ),
      ),
    );
  }

  Future<void> waitForCoverReport(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump();
      final lightbox = tester.widget<ImageLightboxPage<void>>(
        find.byType(ImageLightboxPage<void>),
      );
      if (lightbox.eInkContrastReportFor?.call(0) != null) {
        return;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
    }
    await tester.pump();
  }

  Future<void> waitForCoverDecoded(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump();
      final lightbox = tester.widget<ImageLightboxPage<void>>(
        find.byType(ImageLightboxPage<void>),
      );
      if (lightbox.initialAspectRatioFor?.call(0) != null) {
        return;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
    }
    await tester.pump();
  }

  testWidgets(
    'cover viewer fills viewport via ImageLightboxPage and supports double-tap zoom',
    (tester) async {
      final file = await tester.runAsync(
        () => _writeTestPng(
          tempDir,
          'dark_cover.png',
          width: 120,
          height: 180,
          whiteBorder: false,
        ),
      );
      expect(file, isNotNull);

      await tester.pumpWidget(
        buildPage(
          file: file!,
          asset: const LibraryCoverAssetRef(
            assetId: 'comic/1/dark',
            revision: 1,
            kind: LibraryCoverAssetKind.source,
          ),
          eInk: false,
        ),
      );
      await waitForCoverDecoded(tester);
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ImageLightboxPage<void>), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      final lightbox = tester.widget<ImageLightboxPage<void>>(
        find.byType(ImageLightboxPage<void>),
      );
      expect(lightbox.initialAspectRatioFor?.call(0), closeTo(120 / 180, 0.01));

      final image = tester.widget<Image>(
        find.byKey(const Key('library-cover-original-image')),
      );
      expect(image.width, double.infinity);
      expect(image.height, double.infinity);
      expect(image.fit, BoxFit.contain);

      final backdrop = tester.widget<ColoredBox>(
        find.byKey(const Key('image-lightbox-backdrop')),
      );
      expect(backdrop.color, Colors.black);

      final center = tester.getCenter(
        find.byKey(const Key('image-lightbox-page-view')),
      );
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(center);
      await tester.pumpAndSettle();

      final zoomed = tester.widget<Transform>(
        find.byKey(const Key('image-lightbox-transform')),
      );
      expect(zoomed.transform.getMaxScaleOnAxis(), closeTo(2.0, 0.05));

      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(center);
      await tester.pumpAndSettle();

      final reset = tester.widget<Transform>(
        find.byKey(const Key('image-lightbox-transform')),
      );
      expect(reset.transform.getMaxScaleOnAxis(), closeTo(1.0, 0.01));
    },
  );

  testWidgets(
    'eInk light hides toggle for dark cover and shows toggle for white-bordered cover',
    (tester) async {
      final darkFile = await tester.runAsync(
        () => _writeTestPng(
          tempDir,
          'opaque_dark.png',
          width: 64,
          height: 96,
          whiteBorder: false,
        ),
      );
      await tester.pumpWidget(
        buildPage(
          file: darkFile!,
          asset: const LibraryCoverAssetRef(
            assetId: 'comic/2/dark',
            revision: 1,
            kind: LibraryCoverAssetKind.source,
          ),
          eInk: true,
          brightness: Brightness.light,
        ),
      );
      await waitForCoverReport(tester);

      final lightBackdrop = tester.widget<ColoredBox>(
        find.byKey(const Key('image-lightbox-backdrop')),
      );
      expect(lightBackdrop.color, const Color(0xFFFFFFFF));
      expect(
        find.byKey(const Key('image-lightbox-background-toggle-button')),
        findsNothing,
      );

      final whiteFile = await tester.runAsync(
        () => _writeTestPng(
          tempDir,
          'white_border.png',
          width: 64,
          height: 96,
          whiteBorder: true,
        ),
      );
      await tester.pumpWidget(
        buildPage(
          file: whiteFile!,
          asset: const LibraryCoverAssetRef(
            assetId: 'comic/3/white',
            revision: 1,
            kind: LibraryCoverAssetKind.source,
          ),
          eInk: true,
          brightness: Brightness.light,
        ),
      );
      await waitForCoverReport(tester);

      final toggle = find.byKey(
        const Key('image-lightbox-background-toggle-button'),
      );
      expect(toggle, findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      final toggledBackdrop = tester.widget<ColoredBox>(
        find.byKey(const Key('image-lightbox-backdrop')),
      );
      expect(toggledBackdrop.color, Colors.black);
    },
  );
}

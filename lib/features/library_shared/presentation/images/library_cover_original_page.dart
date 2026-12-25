import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/library_shared/data/providers/library_cover_providers.dart';
import 'package:y300/features/library_shared/domain/models/library_cover_asset.dart';
import 'package:y300/features/library_shared/domain/services/library_cover_decode_policy.dart';
import 'package:y300/features/library_shared/presentation/images/library_cover_image_provider.dart';
import 'package:y300/shared/widgets/image_lightbox/image_canvas_contrast_analyzer.dart';
import 'package:y300/shared/widgets/image_lightbox/image_lightbox_page.dart';
import 'package:y300/shared/widgets/library_cover_placeholder.dart';

/// Full-resolution cover viewer backed by [ImageLightboxPage].
///
/// The decoded original bitmap is evicted when the route closes so it cannot
/// displace shelf thumbnails from the shared Flutter image cache.
class LibraryCoverOriginalPage extends ConsumerStatefulWidget {
  const LibraryCoverOriginalPage({super.key, required this.asset});

  final LibraryCoverAssetRef asset;

  @override
  ConsumerState<LibraryCoverOriginalPage> createState() =>
      _LibraryCoverOriginalPageState();
}

class _LibraryCoverOriginalPageState
    extends ConsumerState<LibraryCoverOriginalPage> {
  late final LibraryCoverImageProvider _provider;
  late final ImageLightboxContrastCache _contrastCache;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  ImageInfo? _resolvedInfo;
  Size? _resolvedSize;
  Size? _reportedSize;
  bool _inInitState = true;

  @override
  void initState() {
    super.initState();
    _provider = LibraryCoverImageProvider(
      asset: widget.asset,
      usage: LibraryCoverUsage.original,
      decodeTarget: const LibraryCoverDecodeTarget.original(),
      store: ref.read(libraryCoverStoreProvider),
      scheduler: ref.read(libraryCoverDecodeSchedulerProvider),
    );
    _contrastCache = ImageLightboxContrastCache(
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
    _attachStream();
    _inInitState = false;
  }

  void _attachStream() {
    final stream = _provider.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (info, synchronousCall) {
        final previous = _resolvedInfo;
        _resolvedInfo = info.clone();
        previous?.dispose();
        final size = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        final sizeChanged = _resolvedSize != size;
        _resolvedSize = size;
        if (_inInitState || synchronousCall) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _maybeAnalyzeResolvedCover();
            if (sizeChanged) {
              setState(() {});
            }
          });
          return;
        }
        if (!mounted) return;
        _maybeAnalyzeResolvedCover();
        if (sizeChanged) {
          setState(() {});
        }
      },
      onError: (_, _) {
        // 失败占位由 Image.errorBuilder 呈现；这里只吞掉未监听的流异常。
      },
    );
    _imageStream = stream..addListener(listener);
    _imageListener = listener;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolvedInfo != null && EInkModeScope.of(context)) {
      _maybeAnalyzeResolvedCover();
    }
  }

  void _maybeAnalyzeResolvedCover() {
    final info = _resolvedInfo;
    if (!mounted || info == null || !EInkModeScope.of(context)) {
      return;
    }
    _contrastCache.analyzeUiImage(
      index: 0,
      identity: '${widget.asset.assetId}@${widget.asset.revision}',
      image: info.image,
      defaultCanvasColor: Theme.of(context).scaffoldBackgroundColor,
    );
  }

  @override
  void dispose() {
    final stream = _imageStream;
    final listener = _imageListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    _imageStream = null;
    _imageListener = null;
    _resolvedInfo?.dispose();
    _resolvedInfo = null;
    _contrastCache.dispose();
    PaintingBinding.instance.imageCache.evict(
      _provider.cacheKey,
      includeLive: true,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedSize = _resolvedSize;
    return ImageLightboxPage<void>(
      key: const Key('library-cover-original-lightbox'),
      itemCount: 1,
      initialIndex: 0,
      initialAspectRatioFor: (_) =>
          resolvedSize == null || resolvedSize.height <= 0
          ? null
          : resolvedSize.width / resolvedSize.height,
      eInkContrastReportFor: _contrastCache.reportFor,
      itemBuilder: (context, index, onSizeResolved) {
        if (resolvedSize != null && _reportedSize != resolvedSize) {
          _reportedSize = resolvedSize;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              onSizeResolved(resolvedSize);
            }
          });
        }
        return SizedBox.expand(
          child: Image(
            key: const Key('library-cover-original-image'),
            image: _provider,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) =>
                LibraryCoverPlaceholder(
                  key: const Key('library-cover-original-placeholder'),
                  color: ImageLightboxPage.backdropColorOf(context),
                ),
          ),
        );
      },
    );
  }
}

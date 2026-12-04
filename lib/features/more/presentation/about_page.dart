import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:version/version.dart';
import 'package:y300/features/app_update/domain/services/app_version_codec.dart';
import 'package:y300/features/app_update/presentation/app_release_notes_page.dart';
import 'package:y300/features/app_update/presentation/widgets/app_update_check_tile.dart';
import 'package:y300/features/more/data/about_providers.dart';
import 'package:y300/features/more/domain/models/about_app_info.dart';
import 'package:y300/features/more/presentation/more_text_resolver.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});

  static final Uri githubRepositoryUri = Uri.parse(
    'https://github.com/QAQadws/y300',
  );

  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  static const AppVersionCodec _versionCodec = AppVersionCodec();

  @override
  Widget build(BuildContext context) {
    final appInfo = ref.watch(aboutAppInfoProvider);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppPageAppBar(title: l10n.moreAbout),
      body: EInkScrollPager(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                key: const Key('about-page-list'),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _AboutHeader(appInfo: appInfo.value),
                  AppGroupedSection(
                    title: l10n.moreAboutVersionSection,
                    children: [
                      const AppUpdateCheckTile(showVersionSubtitle: false),
                      AppGroupedRow(
                        key: const Key('about-release-notes-entry'),
                        leading: const Icon(Icons.history_outlined),
                        title: l10n.moreAboutReleaseNotes,
                        showChevron: true,
                        enabled: _installedVersion(appInfo.value) != null,
                        onTap: () => _openReleaseNotes(appInfo.value),
                      ),
                    ],
                  ),
                  AppGroupedSection(
                    title: l10n.moreAboutProjectSection,
                    children: [
                      AppGroupedRow(
                        key: const Key('about-github-entry'),
                        leading: const _GitHubIcon(),
                        title: l10n.moreAboutGitHub,
                        trailing: const Icon(Icons.open_in_new, size: 18),
                        onTap: _openGitHubRepository,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Version? _installedVersion(AboutAppInfo? appInfo) {
    if (appInfo == null) {
      return null;
    }
    return _versionCodec.parseVersionName(appInfo.version.trim());
  }

  void _openReleaseNotes(AboutAppInfo? appInfo) {
    final installedVersion = _installedVersion(appInfo);
    if (installedVersion == null) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppReleaseNotesPage(installedVersion: installedVersion),
      ),
    );
  }

  Future<void> _openGitHubRepository() async {
    var opened = false;
    try {
      opened = await ref
          .read(aboutExternalLinkLauncherProvider)
          .open(AboutPage.githubRepositoryUri);
    } on Object {
      opened = false;
    }
    if (!mounted || opened) {
      return;
    }
    showTransientSnackBar(
      context,
      AppLocalizations.of(context).moreAboutOpenGitHubFailed,
    );
  }
}

class _AboutHeader extends StatelessWidget {
  const _AboutHeader({required this.appInfo});

  final AboutAppInfo? appInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        children: [
          Image.asset(
            'assets/app_icon_transparent.png',
            width: 88,
            height: 88,
            filterQuality: FilterQuality.medium,
          ),
          const SizedBox(height: 14),
          Text('Y300', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            MoreTextResolver.aboutVersion(
              AppLocalizations.of(context),
              appInfo,
            ),
            key: const Key('about-version-label'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _GitHubIcon extends StatelessWidget {
  const _GitHubIcon();

  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    return SizedBox.square(
      dimension: 24,
      child: CustomPaint(painter: _GitHubMarkPainter(color)),
    );
  }
}

class _GitHubMarkPainter extends CustomPainter {
  const _GitHubMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // 24x24 视图框下的 GitHub Invertocat 轮廓。
    final path = Path()
      ..moveTo(12, 2)
      ..cubicTo(6.475, 2, 2, 6.475, 2, 12)
      ..cubicTo(2, 16.425, 4.8625, 20.1625, 8.8375, 21.4875)
      ..cubicTo(9.3375, 21.575, 9.525, 21.275, 9.525, 21.0125)
      ..cubicTo(9.525, 20.775, 9.5125, 19.9875, 9.5125, 19.15)
      ..cubicTo(7, 19.6125, 6.35, 18.5375, 6.15, 17.975)
      ..cubicTo(6.0375, 17.6875, 5.55, 16.8, 5.125, 16.5625)
      ..cubicTo(4.775, 16.375, 4.275, 15.9125, 5.1125, 15.9)
      ..cubicTo(5.9, 15.8875, 6.4625, 16.625, 6.65, 16.925)
      ..cubicTo(7.55, 18.4375, 8.9875, 18.0125, 9.5625, 17.75)
      ..cubicTo(9.65, 17.1, 9.9125, 16.6625, 10.2, 16.4125)
      ..cubicTo(7.975, 16.1625, 5.65, 15.3, 5.65, 11.475)
      ..cubicTo(5.65, 10.3875, 6.0375, 9.4875, 6.675, 8.7875)
      ..cubicTo(6.575, 8.5375, 6.225, 7.5125, 6.775, 6.1375)
      ..cubicTo(6.775, 6.1375, 7.6125, 5.875, 9.525, 7.1625)
      ..cubicTo(10.325, 6.9375, 11.175, 6.825, 12.025, 6.825)
      ..cubicTo(12.875, 6.825, 13.725, 6.9375, 14.525, 7.1625)
      ..cubicTo(16.4375, 5.8625, 17.275, 6.1375, 17.275, 6.1375)
      ..cubicTo(17.825, 7.5125, 17.475, 8.5375, 17.375, 8.7875)
      ..cubicTo(18.0125, 9.4875, 18.4, 10.375, 18.4, 11.475)
      ..cubicTo(18.4, 15.3125, 16.0625, 16.1625, 13.8375, 16.4125)
      ..cubicTo(14.2, 16.725, 14.5125, 17.325, 14.5125, 18.2625)
      ..cubicTo(14.5125, 19.6, 14.5, 20.675, 14.5, 21.0125)
      ..cubicTo(14.5, 21.275, 14.6875, 21.5875, 15.1875, 21.4875)
      ..cubicTo(19.1375, 20.1625, 22, 16.4125, 22, 12)
      ..cubicTo(22, 6.475, 17.525, 2, 12, 2)
      ..close();
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

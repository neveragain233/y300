import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_confirm_dialog.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/app/storage/local_backup_providers.dart';
import 'package:y300/features/backup/domain/models/local_backup_models.dart';
import 'package:y300/features/backup/presentation/local_backup_text_resolver.dart';
import 'package:y300/features/backup/presentation/local_backup_ui_state.dart';
import 'package:y300/l10n/app_localizations.dart';

class LocalBackupSection extends ConsumerStatefulWidget {
  const LocalBackupSection({super.key, required this.enabled, this.onRestored});

  final bool enabled;
  final VoidCallback? onRestored;

  @override
  ConsumerState<LocalBackupSection> createState() => _LocalBackupSectionState();
}

class _LocalBackupSectionState extends ConsumerState<LocalBackupSection> {
  @override
  Widget build(BuildContext context) {
    // Trigger onRestored even if the sheet was dismissed and reopened while
    // the restore was still running.
    ref.listen<LocalBackupUiState>(localBackupUiStateProvider, (
      previous,
      next,
    ) {
      if (previous?.busyPhase == LocalBackupBusyPhase.restoring &&
          !next.isBusy &&
          next.status?.kind == LocalBackupStatusKind.restoreSuccess) {
        widget.onRestored?.call();
      }
    });
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final uiState = ref.watch(localBackupUiStateProvider);
    final canAct = widget.enabled && !uiState.isBusy;
    final busyLabel = switch (uiState.busyPhase) {
      LocalBackupBusyPhase.exporting => l10n.backupExportInProgress,
      LocalBackupBusyPhase.inspecting => l10n.backupInspectInProgress,
      LocalBackupBusyPhase.restoring => l10n.backupRestoreInProgress,
      null => null,
    };
    final status = uiState.status;
    final statusText = status == null
        ? null
        : switch (status.kind) {
            LocalBackupStatusKind.exportSuccess => l10n.backupExportSuccess(
              status.fileName ?? '',
            ),
            LocalBackupStatusKind.restoreSuccess => l10n.backupRestoreSuccess,
            LocalBackupStatusKind.failure => LocalBackupTextResolver.failure(
              l10n,
              status.failureCode ?? LocalBackupFailureCode.storageIo,
            ),
          };
    final statusIsError = status?.kind == LocalBackupStatusKind.failure;
    return AppGroupedSection(
      key: const Key('data-storage-backup-section'),
      title: l10n.backupSectionTitle,
      children: [
        AppGroupedRow(title: l10n.backupExportAction, subtitle: l10n.backupSectionDescription,
          key: const Key('local-backup-export-button'), leading: const Icon(Icons.upload_file_outlined),
          enabled: canAct, onTap: canAct ? () => unawaited(_exportBackup()) : null),
        AppGroupedRow(title: l10n.backupImportAction,
          key: const Key('local-backup-import-button'), leading: const Icon(Icons.restore_outlined),
          enabled: canAct, onTap: canAct ? () => unawaited(_importBackup()) : null),
        if (busyLabel != null || statusText != null)
          Padding(padding: const EdgeInsets.all(16), child: Semantics(liveRegion: true,
            child: Text(busyLabel ?? statusText!, key: Key(busyLabel != null ? 'local-backup-busy-status' : 'local-backup-status-message'),
              style: theme.textTheme.bodySmall?.copyWith(color: statusIsError ? scheme.error : scheme.onSurfaceVariant)))),
      ],
    );
  }

  Future<void> _exportBackup() async {
    final uiController = ref.read(localBackupUiStateProvider.notifier);
    if (!widget.enabled || ref.read(localBackupUiStateProvider).isBusy) return;
    final service = ref.read(localBackupServiceProvider);
    uiController.setBusy(LocalBackupBusyPhase.exporting);
    try {
      final result = await service.exportToFile();
      uiController.setIdle(
        result == null
            ? null
            : LocalBackupStatus.exportSuccess(result.fileName),
      );
    } on LocalBackupException catch (error) {
      uiController.setIdle(LocalBackupStatus.failure(error.code));
    } catch (_) {
      uiController.setIdle(
        const LocalBackupStatus.failure(LocalBackupFailureCode.storageIo),
      );
    }
  }

  Future<void> _importBackup() async {
    final uiController = ref.read(localBackupUiStateProvider.notifier);
    if (!widget.enabled || ref.read(localBackupUiStateProvider).isBusy) return;
    final service = ref.read(localBackupServiceProvider);
    final refresher = ref.read(localBackupPostRestoreRefresherProvider);
    uiController.setBusy(LocalBackupBusyPhase.inspecting);

    LocalBackupInspection? inspection;
    try {
      inspection = await service.pickAndInspectBackup();
    } on LocalBackupException catch (error) {
      uiController.setIdle(LocalBackupStatus.failure(error.code));
      return;
    } catch (_) {
      uiController.setIdle(
        const LocalBackupStatus.failure(LocalBackupFailureCode.invalidArchive),
      );
      return;
    }

    if (inspection == null) {
      uiController.setIdle();
      return;
    }
    uiController.setIdle();
    if (!mounted) return;

    final confirmed = await _confirmRestore(inspection);
    if (!confirmed) return;

    uiController.setBusy(LocalBackupBusyPhase.restoring);
    try {
      await service.restoreBackup(inspection.payload);
      await refresher.refreshAfterRestore();
      uiController.setIdle(const LocalBackupStatus.restoreSuccess());
    } on LocalBackupException catch (error) {
      uiController.setIdle(LocalBackupStatus.failure(error.code));
    } catch (_) {
      uiController.setIdle(
        const LocalBackupStatus.failure(
          LocalBackupFailureCode.restoreFailedRolledBack,
        ),
      );
    }
  }

  Future<bool> _confirmRestore(LocalBackupInspection inspection) async {
    final l10n = AppLocalizations.of(context);
    final manifest = inspection.manifest;
    final summary = manifest.summary;
    final formattedTime = LocalBackupTextResolver.formatExportedAt(
      context,
      manifest.exportedAt,
    );
    final result = await showAppFormDialog<bool>(
      context: context, destructive: true,
        dialogKey: const Key('local-backup-restore-dialog'),
        title: l10n.backupRestoreConfirmTitle,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.backupRestoreConfirmMessage),
              const SizedBox(height: 12),
              Text(
                l10n.backupPreviewFileName(inspection.fileName),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.backupPreviewExportedAt(formattedTime),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.backupPreviewAppVersion(manifest.appVersion),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.backupPreviewSummary(
                  summary.comics,
                  summary.novels,
                  summary.favorites,
                  summary.bookmarks,
                  summary.historyEntries,
                  summary.preferences,
                ),
                key: const Key('local-backup-preview-summary'),
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        actions: [
          AppDialogAction(
            key: const Key('local-backup-restore-cancel'),
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(false),
            label: l10n.commonCancel,
          ),
          AppDialogAction(
            key: const Key('local-backup-restore-confirm'),
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
            label: l10n.backupRestoreConfirmButton,
          ),
        ],
    );
    return result == true;
  }
}

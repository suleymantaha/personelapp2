import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/services/app_backup_service.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

enum BackupMode { export, import }

enum BackupNoticeType { success, warning, error }

class BackupNotice {
  BackupNotice({required this.type, required this.message});

  final BackupNoticeType type;
  final String message;
}

class BackupExportPanel extends StatelessWidget {
  const BackupExportPanel({
    required this.isLoading,
    required this.hasExportedJson,
    required this.onExport,
    required this.onCopy,
    super.key,
  });

  final bool isLoading;
  final bool hasExportedJson;
  final VoidCallback onExport;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BackupInfoCard(
          icon: Icons.inventory_2_outlined,
          title: context.l10n.backupWhatsIncludedTitle,
          text: context.l10n.backupWhatsIncludedText,
        ),
        const SizedBox(height: 12),
        BackupInfoCard(
          icon: Icons.folder_outlined,
          title: context.l10n.backupKeepSafeTitle,
          text: context.l10n.backupKeepSafeText,
        ),
        const SizedBox(height: 12),
        BackupInfoCard(
          icon: Icons.privacy_tip_outlined,
          title: context.l10n.backupSecurityTitle,
          text: context.l10n.backupSecurityText,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          key: const Key('backup-create'),
          onPressed: isLoading ? null : onExport,
          icon: const Icon(Icons.save_alt_rounded),
          label: Text(context.l10n.backupSaveToDeviceButton),
        ),
        if (hasExportedJson) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            key: const Key('backup-copy'),
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded),
            label: Text(context.l10n.backupCopyTextButton),
          ),
        ],
      ],
    );
  }
}

class BackupRestorePanel extends StatelessWidget {
  const BackupRestorePanel({
    required this.isLoading,
    required this.preview,
    required this.onPickFile,
    required this.onPaste,
    required this.onRestore,
    super.key,
  });

  final bool isLoading;
  final AppBackupPreview? preview;
  final VoidCallback onPickFile;
  final VoidCallback onPaste;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('backup-pick-file'),
          onPressed: isLoading ? null : onPickFile,
          icon: const Icon(Icons.folder_open_rounded),
          label: Text(context.l10n.backupPickFileButton),
        ),
        TextButton.icon(
          key: const Key('backup-paste'),
          onPressed: isLoading ? null : onPaste,
          icon: const Icon(Icons.content_paste_rounded),
          label: Text(context.l10n.backupPasteFromClipboardButton),
        ),
        if (preview != null) ...[
          const SizedBox(height: 12),
          BackupPreviewCard(preview: preview!),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('backup-restore'),
            onPressed: isLoading ? null : onRestore,
            icon: const Icon(Icons.restore_rounded),
            label: Text(context.l10n.backupRestoreExecuteButton),
          ),
        ],
      ],
    );
  }
}

class BackupPreviewCard extends StatelessWidget {
  const BackupPreviewCard({required this.preview, super.key});

  final AppBackupPreview preview;

  @override
  Widget build(BuildContext context) {
    final date = preview.exportedAt.millisecondsSinceEpoch == 0
        ? context.l10n.backupLegacyDateText
        : DateFormat('dd.MM.yyyy HH:mm').format(preview.exportedAt.toLocal());
    return BackupInfoCard(
      icon: Icons.fact_check_outlined,
      title: preview.legacy
          ? context.l10n.backupLegacyTitle
          : context.l10n.backupVerifiedFullTitle,
      text: context.l10n.backupPreviewStats(
        date,
        preview.personnelCount,
        preview.activityCount,
        preview.assignmentCount,
        preview.temgundrapDocumentCount,
      ),
    );
  }
}

class BackupInfoCard extends StatelessWidget {
  const BackupInfoCard({
    required this.icon,
    required this.title,
    required this.text,
    super.key,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BackupNoticeCard extends StatelessWidget {
  const BackupNoticeCard({required this.notice, super.key});

  final BackupNotice notice;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (notice.type) {
      BackupNoticeType.success => (
          Icons.check_circle_outline,
          context.approvedColor,
        ),
      BackupNoticeType.warning => (
          Icons.warning_amber_rounded,
          context.warningColor,
        ),
      BackupNoticeType.error => (Icons.error_outline, colors.error),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(notice.message)),
        ],
      ),
    );
  }
}

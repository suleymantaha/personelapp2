import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/providers/providers.dart';
import 'package:personelapp2/core/services/app_backup_service.dart';
import 'package:personelapp2/core/services/backup_file_gateway.dart';
import 'package:personelapp2/core/services/session_storage.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';
import 'package:personelapp2/features/personnel/presentation/dialogs/backup_restore_widgets.dart';

Future<bool> showBackupRestoreSurface({
  required BuildContext context,
  required AppDatabase database,
}) async {
  final useBottomSheet = MediaQuery.sizeOf(context).width < 600;
  if (useBottomSheet) {
    return await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          enableDrag: false,
          useSafeArea: true,
          backgroundColor: VisualPalette.transparent,
          builder: (context) =>
              BackupRestoreDialog(database: database, isBottomSheet: true),
        ) ??
        false;
  }
  return await showDialog<bool>(
        context: context,
        builder: (context) => BackupRestoreDialog(database: database),
      ) ??
      false;
}

class BackupRestoreDialog extends ConsumerStatefulWidget {
  const BackupRestoreDialog({
    required this.database,
    this.isBottomSheet = false,
    this.backupService,
    this.fileGateway,
    super.key,
  });

  final AppDatabase database;
  final bool isBottomSheet;
  final AppBackupService? backupService;
  final BackupFileGateway? fileGateway;

  @override
  ConsumerState<BackupRestoreDialog> createState() =>
      _BackupRestoreDialogState();
}

class _BackupRestoreDialogState extends ConsumerState<BackupRestoreDialog> {
  late final AppBackupService _service =
      widget.backupService ?? AppBackupService(widget.database);
  late final BackupFileGateway _fileGateway =
      widget.fileGateway ?? DeviceBackupFileGateway();
  String _exportedJson = '';
  String _pendingImportJson = '';
  BackupMode _mode = BackupMode.export;
  BackupNotice? _notice;
  AppBackupPreview? _preview;
  bool _isLoading = false;
  bool _didImport = false;

  void _close() {
    if (!_isLoading) Navigator.pop(context, _didImport);
  }

  Future<void> _exportBackup() async {
    final l10n = context.l10n;
    setState(() {
      _isLoading = true;
      _notice = null;
    });
    try {
      final json = await _service.exportBackupJson();
      _exportedJson = json;
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      final saved = await _fileGateway.saveBackup(
        json,
        shareOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      );
      if (!mounted) return;
      setState(() {
        _notice = BackupNotice(
          type: saved ? BackupNoticeType.success : BackupNoticeType.warning,
          message: saved
              ? l10n.backupExportSuccess
              : l10n.backupSaveCancelled,
        );
      });
    } on Object catch (error, stackTrace) {
      _reportBackupError(
        l10n.backupLibraryName,
        l10n.backupCreateFailed,
        error,
        stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _notice = BackupNotice(
          type: BackupNoticeType.error,
          message: l10n.backupCreateFailed,
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickBackup() async {
    final l10n = context.l10n;
    setState(() {
      _isLoading = true;
      _notice = null;
      _preview = null;
    });
    try {
      final contents = await _fileGateway.openBackup();
      if (contents == null || !mounted) return;
      await _loadBackupText(contents);
      if (!mounted) return;
      await _importBackup();
    } on FormatException catch (error) {
      if (mounted) _showError(error.message);
    } on Object catch (error, stackTrace) {
      _reportBackupError(
        l10n.backupLibraryName,
        l10n.backupFileReadError,
        error,
        stackTrace,
      );
      if (mounted) _showError(l10n.backupFileReadError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadBackupText(String contents) async {
    final l10n = context.l10n;
    final preview = await _service.inspectBackupJson(contents);
    if (!mounted) return;
    setState(() {
      _pendingImportJson = contents;
      _preview = preview;
      _notice = BackupNotice(
        type: BackupNoticeType.success,
        message: l10n.backupVerifiedReady,
      );
    });
  }

  Future<void> _importBackup() async {
    final l10n = context.l10n;
    final input = _pendingImportJson.trim();
    if (input.isEmpty) {
      _showError(l10n.backupPickFilePrompt);
      return;
    }
    try {
      final preview = _preview ?? await _service.inspectBackupJson(input);
      if (!mounted) return;
      final confirmed = await _confirmRestore(preview);
      if (!confirmed || !mounted) return;
      setState(() {
        _isLoading = true;
        _notice = null;
      });
      final result = await _service.restoreBackupJson(input);
      final updatedSession = await SessionStorage.loadValidatedSession(
            widget.database,
          ) ??
          UserSessionState.defaultAdmin;
      if (!mounted) return;
      ref.read(userSessionProvider.notifier).state = updatedSession;
      ref.invalidate(allPersonnelProvider);
      ref.invalidate(allSquadsProvider);
      ref.invalidate(allCommandersProvider);
      ref.invalidate(filteredActivitiesProvider);
      ref.invalidate(pendingAssignmentsProvider);
      setState(() {
        _didImport = true;
        _notice = BackupNotice(
          type: BackupNoticeType.success,
          message: result.legacy
              ? l10n.backupLegacyRestoreSuccess(result.importedPersonnel)
              : l10n.backupFullRestoreSuccess(
                  result.importedPersonnel,
                  result.importedActivities,
                  result.importedTemgundrapDocuments,
                ),
        );
      });
    } on FormatException catch (error) {
      if (mounted) _showError(error.message);
    } on Object catch (error, stackTrace) {
      _reportBackupError(
        l10n.backupLibraryName,
        l10n.backupRestoreFailedDataPreserved,
        error,
        stackTrace,
      );
      if (mounted) _showError(l10n.backupRestoreFailedDataPreserved);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _confirmRestore(AppBackupPreview preview) async {
    if (preview.legacy) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(context.l10n.backupConfirmOverwriteTitle),
            content: Text(context.l10n.backupConfirmOverwriteContent),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.commonDismiss),
              ),
              FilledButton(
                key: const Key('backup-confirm-restore'),
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.l10n.backupModeImport),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _copyBackup() async {
    if (_exportedJson.isEmpty) return;
    final l10n = context.l10n;
    await Clipboard.setData(ClipboardData(text: _exportedJson));
    if (!mounted) return;
    setState(() {
      _notice = BackupNotice(
        type: BackupNoticeType.success,
        message: l10n.backupTextCopied,
      );
    });
  }

  Future<void> _pasteBackup() async {
    final l10n = context.l10n;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      if (mounted) _showError(l10n.backupClipboardEmpty);
      return;
    }
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      await _loadBackupText(text);
      if (!mounted) return;
      await _importBackup();
    } on FormatException catch (error) {
      if (mounted) _showError(error.message);
    } on Object catch (error, stackTrace) {
      _reportBackupError(
        l10n.backupLibraryName,
        l10n.backupClipboardReadError,
        error,
        stackTrace,
      );
      if (mounted) _showError(l10n.backupClipboardReadError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    setState(() {
      _notice = BackupNotice(type: BackupNoticeType.error, message: message);
    });
  }

  void _reportBackupError(
    String libraryName,
    String description,
    Object error,
    StackTrace stackTrace,
  ) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: libraryName,
        context: ErrorDescription(description),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final keyboardVisible = mediaQuery.viewInsets.bottom > 0;
    final maxHeight = (mediaQuery.size.height -
            mediaQuery.viewInsets.bottom -
            mediaQuery.padding.top -
            (widget.isBottomSheet ? 12 : 48))
        .clamp(
      360.0,
      mediaQuery.size.height * (widget.isBottomSheet ? .94 : .88),
    );
    final colors = Theme.of(context).colorScheme;
    final surface = PopScope<bool>(
      canPop: !_isLoading,
      child: AbsorbPointer(
        absorbing: _isLoading,
        child: Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(24),
              bottom: Radius.circular(widget.isBottomSheet ? 0 : 24),
            ),
          ),
          child: SizedBox(
            width: widget.isBottomSheet ? double.infinity : 620,
            height: maxHeight,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.storage_rounded,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.backupDialogTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(context.l10n.backupDialogSubtitle),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _isLoading ? null : _close,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                if (_isLoading) const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      6,
                      20,
                      keyboardVisible ? 12 : 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<BackupMode>(
                          segments: [
                            ButtonSegment(
                              value: BackupMode.export,
                              icon: const Icon(Icons.save_alt_rounded),
                              label: Text(context.l10n.backupTabExport),
                            ),
                            ButtonSegment(
                              value: BackupMode.import,
                              icon: const Icon(Icons.restore_rounded),
                              label: Text(context.l10n.backupTabImport),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: _isLoading
                              ? null
                              : (selection) => setState(() {
                                    _mode = selection.first;
                                    _notice = null;
                                  }),
                        ),
                        if (_notice != null) ...[
                          const SizedBox(height: 12),
                          BackupNoticeCard(notice: _notice!),
                        ],
                        const SizedBox(height: 16),
                        if (_mode == BackupMode.export)
                          BackupExportPanel(
                            isLoading: _isLoading,
                            hasExportedJson: _exportedJson.isNotEmpty,
                            onExport: _exportBackup,
                            onCopy: _copyBackup,
                          )
                        else
                          BackupRestorePanel(
                            isLoading: _isLoading,
                            preview: _preview,
                            onPickFile: _pickBackup,
                            onPaste: _pasteBackup,
                            onRestore: _importBackup,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (widget.isBottomSheet) {
      return AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
        child: surface,
      );
    }
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: VisualPalette.transparent,
      child: surface,
    );
  }
}

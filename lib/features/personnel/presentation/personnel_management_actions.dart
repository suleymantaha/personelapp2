part of 'personnel_management_screen.dart';

extension _PersonnelManagementActions on _PersonnelManagementScreenState {
  Future<void> _showAddPersonnelDialog() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            0,
            AppSpacing.pagePadding,
            AppSpacing.pagePadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.personnelAddModalTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                key: const Key('add-single-personnel-option'),
                leading: const Icon(Icons.person_add_alt_1_rounded),
                title: Text(context.l10n.personnelAddSingleOptionTitle),
                subtitle: Text(context.l10n.personnelAddSingleOptionSubtitle),
                onTap: () => Navigator.of(context).pop('single'),
              ),
              ListTile(
                key: const Key('add-personnel-from-text-option'),
                leading: const Icon(Icons.content_paste_go_rounded),
                title: Text(context.l10n.personnelAddBulkOptionTitle),
                subtitle: Text(context.l10n.personnelAddBulkOptionSubtitle),
                onTap: () => Navigator.of(context).pop('bulk'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;

    if (action == 'single') {
      await showDialog<void>(
        context: context,
        builder: (context) => const PersonnelFormDialog(),
      );
      return;
    }

    final result = await showBulkPersonnelImportDialog(context);
    if (!mounted || result == null) return;
    AppNotifications.success(
      context.l10n.personnelBulkImportSuccess(
        result.addedCount,
        result.updatedCount,
        result.skippedCount,
      ),
    );
  }

  Future<void> _showEditPersonnelDialog(PersonelTableData p) async {
    await showDialog<void>(
      context: context,
      builder: (context) => PersonnelFormDialog(personnelToEdit: p),
    );
  }

  Future<void> _showMakeCommanderDialog(PersonelTableData p) =>
      showMakeCommanderDialog(context, ref, p);

  Future<void> _showCommanderDelegationDialog() =>
      showCommanderDelegationDialog(context, ref);
}

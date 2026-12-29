import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

class DailyOutputGroupEditorDialog extends StatefulWidget {
  const DailyOutputGroupEditorDialog({
    super.key,
    this.initialGroup,
    this.canDelete = false,
  });

  final DailyOutputGroup? initialGroup;
  final bool canDelete;

  @override
  State<DailyOutputGroupEditorDialog> createState() =>
      _DailyOutputGroupEditorDialogState();
}

class _DailyOutputGroupEditorDialogState
    extends State<DailyOutputGroupEditorDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _includeCtrl;
  late final TextEditingController _excludeCtrl;
  late bool _includeCarryover;

  @override
  void initState() {
    super.initState();
    final g = widget.initialGroup;
    _nameCtrl = TextEditingController(text: g?.name ?? '');
    _includeCtrl = TextEditingController(
      text: g?.todayKeywords.join(', ') ?? '',
    );
    _excludeCtrl = TextEditingController(
      text: g?.excludeKeywords.join(', ') ?? '',
    );
    _includeCarryover = g?.includePreviousDayCarryover ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _includeCtrl.dispose();
    _excludeCtrl.dispose();
    super.dispose();
  }

  List<String> _splitKeywords(String raw) => raw
      .split(',')
      .map((e) => TurkishStringNormalizer.toUpperTr(e.trim()))
      .where((e) => e.isNotEmpty)
      .toList();

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final id = widget.initialGroup?.id ??
        'grp_${DateTime.now().millisecondsSinceEpoch}';
    Navigator.of(context).pop(
      DailyOutputGroup(
        id: id,
        name: name,
        todayKeywords: _splitKeywords(_includeCtrl.text),
        excludeKeywords: _splitKeywords(_excludeCtrl.text),
        includePreviousDayCarryover: _includeCarryover,
        enabled: widget.initialGroup?.enabled ?? true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final isNew = widget.initialGroup == null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NizamSheetHeader(
                  title: isNew
                      ? l10n.dailyBatchAddGroup
                      : l10n.dailyBatchEditGroup,
                  subtitle: l10n.archiveBatchEditorSubtitle,
                  onClose: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.dailyBatchGroupNameLabel,
                    hintText: l10n.dailyBatchGroupNameHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _includeCtrl,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.dailyBatchTodayKeywordsLabel,
                    hintText: l10n.dailyBatchTodayKeywordsHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _excludeCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.dailyBatchExcludeKeywordsLabel,
                    hintText: l10n.dailyBatchExcludeKeywordsHint,
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: cs.surfaceContainerHigh,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: cs.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    title: Text(
                      l10n.dailyBatchIncludeCarryoverLabel,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(l10n.archiveBatchCarryoverHelper),
                    value: _includeCarryover,
                    onChanged: (v) => setState(() => _includeCarryover = v),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (widget.canDelete) ...[
                      IconButton(
                        tooltip: l10n.dailyBatchDeleteGroup,
                        onPressed: () => Navigator.of(context).pop('__DELETE__'),
                        icon: const Icon(Icons.delete_outline_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              cs.error.withValues(alpha: 0.14),
                          foregroundColor: cs.error,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.commonCancel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        child: Text(l10n.commonSave),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DailyOutputGroupsManagerDialog extends StatefulWidget {
  const DailyOutputGroupsManagerDialog({
    super.key,
    required this.initialGroups,
  });

  final List<DailyOutputGroup> initialGroups;

  @override
  State<DailyOutputGroupsManagerDialog> createState() =>
      _DailyOutputGroupsManagerDialogState();
}

class _DailyOutputGroupsManagerDialogState
    extends State<DailyOutputGroupsManagerDialog> {
  late List<DailyOutputGroup> _groups = List.of(widget.initialGroups);

  Future<void> _editOrAdd({int? index}) async {
    final result = await showDialog<Object?>(
      context: context,
      builder: (_) => DailyOutputGroupEditorDialog(
        initialGroup: index == null ? null : _groups[index],
        canDelete: index != null && _groups.length > 1,
      ),
    );
    if (!mounted || result == null) return;
    if (result == '__DELETE__' && index != null) {
      setState(() => _groups.removeAt(index));
      return;
    }
    if (result is DailyOutputGroup) {
      setState(() {
        if (index == null) {
          _groups.add(result);
        } else {
          _groups[index] = result;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NizamSheetHeader(
                title: l10n.dailyBatchManageGroups,
                subtitle: l10n.archiveBatchManageSubtitle,
                trailing: OutlinedButton.icon(
                  onPressed: () => setState(
                    () => _groups =
                        List.of(DailyOutputGroupPreferences.defaultGroups),
                  ),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.restart_alt_rounded, size: 17),
                  label: Text(l10n.archiveBatchResetShort),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < _groups.length; i++)
                        _buildGroupCard(_groups[i], i, cs, l10n),
                      const SizedBox(height: 4),
                      OutlinedButton.icon(
                        onPressed: () => _editOrAdd(),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(l10n.dailyBatchAddGroup),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(_groups),
                      child: Text(l10n.commonSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupCard(
    DailyOutputGroup group, int index, ColorScheme cs, AppLocalizations l10n,
  ) {
    final visibleKeywords = group.todayKeywords.take(4).toList();
    final extraCount = group.todayKeywords.length - visibleKeywords.length;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  group.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _editOrAdd(index: index),
                icon: const Icon(Icons.edit_outlined, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: cs.surface,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          if (visibleKeywords.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final kw in visibleKeywords)
                  ArchiveMetricPill(label: kw, color: cs.primary),
                if (extraCount > 0) ArchiveMetricPill(label: '+$extraCount'),
              ],
            ),
          ],
          if (group.includePreviousDayCarryover) ...[
            const SizedBox(height: 8),
            ArchiveMetricPill(
              icon: Icons.history_rounded,
              label: l10n.archiveBatchCarryoverIncludedBadge,
              color: context.pendingColor,
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';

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
      .map((e) => e.trim().toUpperCase())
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
    final isNew = widget.initialGroup == null;
    return AlertDialog(
      title: Text(isNew ? l10n.dailyBatchAddGroup : l10n.dailyBatchEditGroup),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: l10n.dailyBatchGroupNameLabel,
                  hintText: l10n.dailyBatchGroupNameHint,
                  border: const OutlineInputBorder(),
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
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _excludeCtrl,
                decoration: InputDecoration(
                  labelText: l10n.dailyBatchExcludeKeywordsLabel,
                  hintText: l10n.dailyBatchExcludeKeywordsHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.dailyBatchIncludeCarryoverLabel),
                value: _includeCarryover,
                onChanged: (v) => setState(() => _includeCarryover = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.canDelete)
          TextButton(
            onPressed: () => Navigator.of(context).pop('__DELETE__'),
            child: Text(
              l10n.dailyBatchDeleteGroup,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(l10n.commonSave),
        ),
      ],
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
    return AlertDialog(
      title: Text(l10n.dailyBatchManageGroups),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _groups.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      _groups[i].name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      _groups[i].todayKeywords.join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editOrAdd(index: i),
                    ),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => _editOrAdd(),
                icon: const Icon(Icons.add),
                label: Text(l10n.dailyBatchAddGroup),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(
            () => _groups = List.of(DailyOutputGroupPreferences.defaultGroups),
          ),
          child: Text(l10n.dailyBatchResetGroups),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_groups),
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_description_templates.dart';

typedef _Template = ({String type, String text});

Future<void> showTemgundrapDescriptionTemplates(BuildContext context) async {
  final repo = TemgundrapRepository();
  final entries = await repo.getDescriptionTemplates();
  if (!context.mounted) return;
  final edited = await showDialog<Map<String, List<String>>>(
    context: context,
    builder: (_) => _TemplatesDialog(entries: entries),
  );
  if (edited != null) await repo.saveDescriptionTemplates(edited);
}

class _TemplatesDialog extends StatefulWidget {
  const _TemplatesDialog({required this.entries});
  final Map<String, List<String>> entries;

  @override
  State<_TemplatesDialog> createState() => _TemplatesDialogState();
}

class _TemplatesDialogState extends State<_TemplatesDialog> {
  late final List<_Template> _items = [
    for (final group in widget.entries.entries)
      for (final text in group.value) (type: group.key, text: text),
  ];

  Future<void> _edit([int? index]) async {
    final existing = index == null ? null : _items[index];
    final entry = await showDialog<_Template>(
      context: context,
      builder: (_) => _TemplateEditor(existing: existing),
    );
    if (entry == null || !mounted) return;
    final duplicate = _items.indexWhere((item) =>
        TemgundrapDescriptionTemplates.typeKey(item.type) ==
            TemgundrapDescriptionTemplates.typeKey(entry.type) &&
        item.text == entry.text);
    if (duplicate >= 0 && duplicate != index) return;
    setState(() {
      if (index == null) {
        _items.add(entry);
      } else {
        _items[index] = entry;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: Text(l10n.temgundrapDescriptionTemplatesTitle),
      content: SizedBox(
        width: (MediaQuery.sizeOf(context).width - 64).clamp(280.0, 500.0),
        height: (MediaQuery.sizeOf(context).height * 0.5).clamp(220.0, 360.0),
        child: _items.isEmpty
            ? Center(child: Text(l10n.temgundrapDescriptionTemplatesEmpty))
            : ListView.builder(
                itemCount: _items.length,
                itemBuilder: (_, index) {
                  final item = _items[index];
                  return ListTile(
                    title: Text(item.type),
                    subtitle: Text(
                      item.text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _edit(index),
                    trailing: IconButton(
                      tooltip: l10n.temgundrapDescriptionTemplatesRemoveTooltip,
                      onPressed: () => setState(() => _items.removeAt(index)),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.temgundrapDescriptionTemplatesCancel),
        ),
        TextButton.icon(
          onPressed: () => _edit(),
          icon: const Icon(Icons.add),
          label: Text(l10n.temgundrapDescriptionTemplatesAdd),
        ),
        FilledButton(
          onPressed: () {
            final result = <String, List<String>>{};
            for (final item in _items) {
              result.putIfAbsent(item.type, () => []).add(item.text);
            }
            Navigator.pop(context, result);
          },
          child: Text(l10n.temgundrapDescriptionTemplatesSave),
        ),
      ],
    );
  }
}

class _TemplateEditor extends StatefulWidget {
  const _TemplateEditor({required this.existing});
  final _Template? existing;

  @override
  State<_TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<_TemplateEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _type =
      TextEditingController(text: widget.existing?.type);
  late final TextEditingController _text =
      TextEditingController(text: widget.existing?.text);

  @override
  void dispose() {
    _type.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.existing == null
            ? l10n.temgundrapDescriptionTemplatesAddTitle
            : l10n.temgundrapDescriptionTemplatesEditTitle,
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _type,
              decoration: InputDecoration(
                labelText: l10n.temgundrapDescriptionTemplatesActivityTypeLabel,
                suffixIcon: PopupMenuButton<String>(
                  tooltip: l10n.temgundrapDescriptionTemplatesPickTypeTooltip,
                  onSelected: (value) => _type.text = value,
                  itemBuilder: (_) => [
                    for (final value in DutyOrLeaveType.allDuties
                        .where(DutyOrLeaveType.isOperationalDuty))
                      PopupMenuItem(value: value, child: Text(value)),
                  ],
                ),
              ),
              validator: (value) => value!.trim().isEmpty
                  ? l10n.temgundrapDescriptionTemplatesTypeRequired
                  : null,
            ),
            TextFormField(
              controller: _text,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: l10n.temgundrapDescriptionTemplatesTextLabel,
              ),
              validator: (value) => value!.trim().isEmpty
                  ? l10n.temgundrapDescriptionTemplatesTextRequired
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.temgundrapDescriptionTemplatesCancel),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(
                context,
                (type: _type.text.trim(), text: _text.text.trim()),
              );
            }
          },
          child: Text(l10n.temgundrapDescriptionTemplatesApply),
        ),
      ],
    );
  }
}

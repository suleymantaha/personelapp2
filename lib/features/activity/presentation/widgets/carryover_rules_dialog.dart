import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/activity/services/carryover_duty_preferences.dart';

class CarryoverRulesDialog extends StatefulWidget {
  const CarryoverRulesDialog({
    super.key,
    required this.initialRules,
    required this.onSave,
  });

  final Set<String> initialRules;
  final Future<void> Function(Set<String> rules) onSave;

  @override
  State<CarryoverRulesDialog> createState() => _CarryoverRulesDialogState();
}

class _CarryoverRulesDialogState extends State<CarryoverRulesDialog> {
  late Set<String> _rules = Set<String>.from(widget.initialRules);
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addRule() {
    final text = _controller.text.trim().toUpperCase();
    if (text.isEmpty) return;
    setState(() {
      _rules.add(text);
      _controller.clear();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(_rules);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sorted = _rules.toList()..sort();

    return AlertDialog(
      title: Text(l10n.monthlyBatchCarryoverRulesTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.monthlyBatchCarryoverRulesDesc,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: l10n.monthlyBatchCarryoverAddHint,
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addRule(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: _saving ? null : _addRule,
                    child: Text(l10n.temgundrapDescriptionTemplatesAdd),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final rule in sorted)
                    InputChip(
                      label: Text(rule),
                      onDeleted: _saving
                          ? null
                          : () => setState(() => _rules.remove(rule)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => setState(
                    () => _rules = Set<String>.from(
                      CarryoverDutyPreferences.defaultRules,
                    ),
                  ),
          child: Text(l10n.monthlyBatchCarryoverReset),
        ),
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.temgundrapDescriptionTemplatesCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(l10n.temgundrapDescriptionTemplatesSave),
        ),
      ],
    );
  }
}

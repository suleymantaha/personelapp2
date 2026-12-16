import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';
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
    final cs = Theme.of(context).colorScheme;
    final sorted = _rules.toList()..sort();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.readableContentWidth,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NizamSheetHeader(
                  title: l10n.monthlyBatchCarryoverRulesTitle,
                  subtitle: l10n.monthlyBatchCarryoverSubtitle,
                  trailing: TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () => setState(
                              () => _rules = Set<String>.from(
                                CarryoverDutyPreferences.defaultRules,
                              ),
                            ),
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: Text(l10n.archiveBatchResetShort),
                  ),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: cs.outlineVariant),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: l10n.monthlyBatchCarryoverAddHint,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onSubmitted: (_) => _addRule(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 46,
                      child: FilledButton.tonalIcon(
                        onPressed: _saving ? null : _addRule,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(l10n.temgundrapDescriptionTemplatesAdd),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.monthlyBatchActiveRulesHeader(sorted.length),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final rule in sorted)
                      InputChip(
                        label: Text(
                          rule,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        onDeleted: _saving
                            ? null
                            : () => setState(() => _rules.remove(rule)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.monthlyBatchCarryoverInfoHint,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Divider(height: 1, color: cs.outlineVariant),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(false),
                          child: Text(l10n.temgundrapDescriptionTemplatesCancel),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: Text(l10n.temgundrapDescriptionTemplatesSave),
                        ),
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

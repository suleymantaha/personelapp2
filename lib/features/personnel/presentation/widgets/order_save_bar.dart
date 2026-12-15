import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';

class OrderSaveBar extends StatelessWidget {
  const OrderSaveBar(
      {super.key,
      required this.dirty,
      required this.saving,
      required this.onCancel,
      required this.onSave});
  final bool dirty, saving;
  final VoidCallback? onCancel, onSave;
  @override
  Widget build(BuildContext context) => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (dirty)
              Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(context.l10n.personnelOrderUnsavedChanges,
                      style: const TextStyle(fontSize: 12))),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: onCancel,
                      child: Text(context.l10n.commonDismiss))),
              const SizedBox(width: 12),
              Expanded(
                  child: FilledButton(
                      onPressed: onSave,
                      child: Text(saving
                          ? context.l10n.commonSavingEllipsis
                          : context.l10n.commonSave)))
            ]),
          ])));
}

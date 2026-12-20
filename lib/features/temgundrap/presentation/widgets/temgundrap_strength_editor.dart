import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapStrengthEditor extends StatelessWidget {
  const TemgundrapStrengthEditor({
    required this.value,
    required this.onChanged,
    this.embedded = false,
    super.key,
  });
  final TemgundrapStrength value;
  final ValueChanged<TemgundrapStrength> onChanged;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final values = [
      value.officer,
      value.nco,
      value.specialistGendarmerie,
      value.specialistSergeant,
    ];
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.temgundrapStrengthTitle,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              context.l10n.temgundrapStrengthTotal(value.total),
              key: const Key('strength-total'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 520
                ? (constraints.maxWidth - 24) / 4
                : (constraints.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(temgundrapRankLabels.length, (index) {
                return SizedBox(
                  width: width,
                  child: _StrengthField(
                    fieldKey: Key('strength-${temgundrapRankLabels[index]}'),
                    label: temgundrapRankLabels[index],
                    value: values[index],
                    onChanged: (next) {
                      final updated = [...values]..[index] = next;
                      onChanged(
                        TemgundrapStrength(
                          officer: updated[0],
                          nco: updated[1],
                          specialistGendarmerie: updated[2],
                          specialistSergeant: updated[3],
                        ),
                      );
                    },
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
    if (embedded) return content;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: content));
  }
}

class _StrengthField extends StatefulWidget {
  const _StrengthField({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Key fieldKey;
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_StrengthField> createState() => _StrengthFieldState();
}

class _StrengthFieldState extends State<_StrengthField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  String _textFor(int value) => value == 0 ? '' : '$value';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _textFor(widget.value));
    _focusNode = FocusNode()..addListener(_selectValueOnFocus);
  }

  @override
  void didUpdateWidget(covariant _StrengthField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = _textFor(widget.value);
    if (_controller.text != text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  void _selectValueOnFocus() {
    if (!_focusNode.hasFocus || _controller.text.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_focusNode.hasFocus || _controller.text.isEmpty) return;
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_selectValueOnFocus)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: widget.fieldKey,
      controller: _controller,
      focusNode: _focusNode,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(isDense: true, labelText: widget.label, hintText: '0'),
      onChanged: (text) => widget.onChanged(int.tryParse(text) ?? 0),
    );
  }
}

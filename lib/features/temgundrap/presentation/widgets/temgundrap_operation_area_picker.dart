import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';

class TemgundrapOperationAreaPicker extends StatefulWidget {
  const TemgundrapOperationAreaPicker({
    required this.onChanged,
    this.initialValue,
    this.areas = defaultTemgundrapOperationAreas,
    super.key,
  });

  final String? initialValue;
  final List<String> areas;
  final ValueChanged<String> onChanged;

  @override
  State<TemgundrapOperationAreaPicker> createState() =>
      _TemgundrapOperationAreaPickerState();
}

class _TemgundrapOperationAreaPickerState
    extends State<TemgundrapOperationAreaPicker> {
  final _customAreaController = TextEditingController();
  String? _selectedArea;

  bool get _isCustom => _selectedArea == customTemgundrapOperationArea;

  @override
  void initState() {
    super.initState();
    _syncFromValue(widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant TemgundrapOperationAreaPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue ||
        oldWidget.areas != widget.areas) {
      _syncFromValue(widget.initialValue);
    }
  }

  void _syncFromValue(String? rawValue) {
    final initial = rawValue?.trim() ?? '';
    if (initial.isEmpty) {
      _selectedArea = null;
      _customAreaController.clear();
      return;
    }
    if (widget.areas.contains(initial) &&
        initial != customTemgundrapOperationArea) {
      _selectedArea = initial;
      _customAreaController.clear();
    } else {
      _selectedArea = customTemgundrapOperationArea;
      _customAreaController.text = initial;
    }
  }

  @override
  void dispose() {
    _customAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: const Key('operation-area-picker'),
          initialValue: _selectedArea,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: context.l10n.temgundrapOperationArea,
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          selectedItemBuilder: (_) => widget.areas
              .map(
                (area) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    area.replaceAll('\n', ' '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          items: widget.areas
              .map((area) => DropdownMenuItem(value: area, child: Text(area)))
              .toList(),
          validator: (_) {
            if (_selectedArea == null) return context.l10n.temgundrapOperationAreaRequired;
            if (_isCustom && _customAreaController.text.trim().isEmpty) {
              return context.l10n.temgundrapEnterCustomOperationArea;
            }
            return null;
          },
          onChanged: (value) {
            setState(() {
              _selectedArea = value;
              if (!_isCustom) _customAreaController.clear();
            });
            widget.onChanged(
              value == null || value == customTemgundrapOperationArea
                  ? ''
                  : value,
            );
          },
        ),
        if (_isCustom) ...[
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('operation-area-custom'),
            controller: _customAreaController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: context.l10n.temgundrapTypeOperationArea,
              hintText: context.l10n.temgundrapAreaHint,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? context.l10n.temgundrapEnterCustomOperationArea
                : null,
            onChanged: (value) => widget.onChanged(value.trim()),
          ),
        ],
      ],
    );
  }
}

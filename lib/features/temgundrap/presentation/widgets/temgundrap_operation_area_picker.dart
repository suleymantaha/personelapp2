import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_searchable_picker_sheet.dart';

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

  Future<void> _searchArea() async {
    final picked = await showTemgundrapSearchSheet<String>(
      context: context,
      title: context.l10n.temgundrapOperationArea,
      selectedValue: _selectedArea,
      options: [
        for (final area in widget.areas)
          TemgundrapSearchOption(value: area, label: area),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedArea = picked;
      if (!_isCustom) _customAreaController.clear();
    });
    widget.onChanged(picked == customTemgundrapOperationArea ? '' : picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: KeyedSubtree(
                key: ValueKey('area-wrap-$_selectedArea'),
                child: DropdownButtonFormField<String>(
                  key: const Key('operation-area-picker'),
                  initialValue: _selectedArea,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: context.l10n.temgundrapOperationArea,
                  prefixIcon: const Icon(Icons.location_on_outlined),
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
                      value == null || value == customTemgundrapOperationArea ? '' : value,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: IconButton(
                key: const Key('search-area-button'),
                tooltip: context.l10n.commonSearch,
                onPressed: _searchArea,
                icon: const Icon(Icons.search_rounded),
              ),
            ),
          ],
        ),
        if (_isCustom) ...[
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('operation-area-custom'),
            controller: _customAreaController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              isDense: true,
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

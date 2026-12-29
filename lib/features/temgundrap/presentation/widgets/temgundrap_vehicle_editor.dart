import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapVehicleEditor extends StatefulWidget {
  const TemgundrapVehicleEditor({
    required this.catalog,
    required this.vehicles,
    required this.onAdd,
    required this.onRemove,
    this.embedded = false,
    super.key,
  });
  final Map<String, List<String>> catalog;
  final List<TemgundrapVehicleAssignment> vehicles;
  final ValueChanged<TemgundrapVehicleAssignment> onAdd;
  final ValueChanged<int> onRemove;
  final bool embedded;
  @override
  State<TemgundrapVehicleEditor> createState() =>
      _TemgundrapVehicleEditorState();
}

class _TemgundrapVehicleEditorState extends State<TemgundrapVehicleEditor> {
  String? _model;
  final _plateController = TextEditingController();

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  void _selectPlate(String plate) {
    _plateController.text = plate;
    setState(() {});
  }

  void _addVehicle() {
    final model = _model;
    final plate = TurkishStringNormalizer.toUpperTr(_plateController.text.trim());
    if (model == null || plate.isEmpty) return;
    widget.onAdd(TemgundrapVehicleAssignment(model: model, plate: plate));
    _plateController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final plates = _model == null
        ? const <String>[]
        : widget.catalog[_model] ?? const <String>[];
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.temgundrapVehicles,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 480;
            final modelField = DropdownButtonFormField<String>(
              key: const Key('vehicle-model'),
              initialValue: _model,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                labelText: context.l10n.temgundrapVehicleModel,
              ),
              items: widget.catalog.keys
                  .map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (value) => setState(() {
                _model = value;
                _plateController.clear();
              }),
            );
            final plateField = TextFormField(
              key: const Key('vehicle-plate'),
              controller: _plateController,
              enabled: _model != null,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                isDense: true,
                labelText: context.l10n.temgundrapPlateLabel,
                hintText: context.l10n.temgundrapPlateHint,
              ),
              onChanged: (_) => setState(() {}),
              onFieldSubmitted: (_) => _addVehicle(),
            );
            final addButton = FilledButton.tonalIcon(
              key: const Key('vehicle-add'),
              onPressed: _model == null || _plateController.text.trim().isEmpty ? null : _addVehicle,
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.l10n.commonAdd),
            );
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  modelField,
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: plateField),
                      const SizedBox(width: 8),
                      addButton,
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: modelField),
                const SizedBox(width: 8),
                Expanded(child: plateField),
                const SizedBox(width: 8),
                addButton,
              ],
            );
          },
        ),
        if (_model != null && plates.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.l10n.temgundrapRegisteredPlates,
                  style: const TextStyle(fontSize: 12),
                ),
                ...plates.map(
                  (plate) => ActionChip(
                    key: Key('saved-plate-$plate'),
                    visualDensity: VisualDensity.compact,
                    label: Text(plate, style: const TextStyle(fontSize: 12)),
                    onPressed: () => _selectPlate(plate),
                  ),
                ),
              ],
            ),
          ),
        if (widget.vehicles.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final entry in widget.vehicles.asMap().entries)
                InputChip(
                  key: Key('vehicle-${entry.value.plate}'),
                  label: Text('${entry.value.model} • ${entry.value.plate}'),
                  onDeleted: () => widget.onRemove(entry.key),
                ),
            ],
          ),
        ],
      ],
    );
    if (widget.embedded) return content;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: content));
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

Future<TemgundrapCatalogData?> showTemgundrapCatalogManager(
  BuildContext context, {
  TemgundrapCatalogStore? store,
}) async {
  final catalogStore = store ?? TemgundrapCatalogStore();
  final initial = await catalogStore.load();
  if (!context.mounted) return null;
  final updated = await showDialog<TemgundrapCatalogData>(
    context: context,
    builder: (_) => _CatalogManagerDialog(initial: initial),
  );
  if (updated == null) return null;
  try {
    await catalogStore.save(updated);
    return updated;
  } catch (error) {
    if (context.mounted) {
      AppNotifications.error(context.l10n.temgundrapSaveFailed('$error'));
    }
    return null;
  }
}

class _CatalogManagerDialog extends StatefulWidget {
  const _CatalogManagerDialog({required this.initial});
  final TemgundrapCatalogData initial;

  @override
  State<_CatalogManagerDialog> createState() => _CatalogManagerDialogState();
}

class _CatalogManagerDialogState extends State<_CatalogManagerDialog> {
  late Map<String, List<String>> _vehicles;
  late List<String> _areas;
  late List<String> _purposes;

  final _modelController = TextEditingController();
  final _plateController = TextEditingController();
  final _areaController = TextEditingController();
  final _purposeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vehicles = {
      for (final e in widget.initial.vehicles.entries) e.key: [...e.value],
    };
    _areas = [...widget.initial.operationAreas];
    _purposes = [...widget.initial.purposes];
  }

  @override
  void dispose() {
    _modelController.dispose();
    _plateController.dispose();
    _areaController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  void _addVehicle() {
    final model = TurkishStringNormalizer.toUpperTr(_modelController.text.trim());
    final plate = TurkishStringNormalizer.toUpperTr(_plateController.text.trim());
    if (model.isEmpty) return;
    setState(() {
      final list = _vehicles.putIfAbsent(model, () => []);
      if (plate.isNotEmpty && !list.contains(plate)) list.add(plate);
      _plateController.clear();
    });
  }

  void _addListItem(List<String> target, TextEditingController controller) {
    final value = TurkishStringNormalizer.toUpperTr(controller.text.trim());
    if (value.isEmpty || target.contains(value)) return;
    setState(() {
      target.add(value);
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 3,
      child: AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        title: Text(l10n.temgundrapCatalogManagerTitle),
        content: SizedBox(
          width: (MediaQuery.sizeOf(context).width - 64).clamp(280.0, 560.0),
          height: (MediaQuery.sizeOf(context).height * 0.54).clamp(260.0, 420.0),
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(text: l10n.temgundrapCatalogVehiclesTab),
                  Tab(text: l10n.temgundrapCatalogAreasTab),
                  Tab(text: l10n.temgundrapCatalogPurposesTab),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildVehiclesTab(l10n),
                    _buildSimpleListTab(
                      items: _areas,
                      controller: _areaController,
                      label: l10n.temgundrapCatalogAddAreaLabel,
                      keyPrefix: 'catalog-area',
                    ),
                    _buildSimpleListTab(
                      items: _purposes,
                      controller: _purposeController,
                      label: l10n.temgundrapCatalogAddPurposeLabel,
                      keyPrefix: 'catalog-purpose',
                    ),
                  ],
                ),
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
            key: const Key('catalog-save'),
            onPressed: () => Navigator.pop(
              context,
              widget.initial.copyWith(
                vehicles: _vehicles,
                operationAreas: _areas,
                purposes: _purposes,
              ),
            ),
            child: Text(l10n.temgundrapDescriptionTemplatesSave),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesTab(AppLocalizations l10n) {
    final rows = <(String model, String plate)>[
      for (final entry in _vehicles.entries)
        for (final plate in entry.value) (entry.key, plate),
    ];
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('catalog-vehicle-model'),
                controller: _modelController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.temgundrapCatalogModelLabel,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const Key('catalog-vehicle-plate'),
                controller: _plateController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.temgundrapPlateLabel,
                  hintText: l10n.temgundrapPlateHint,
                ),
                onSubmitted: (_) => _addVehicle(),
              ),
            ),
            IconButton(
              key: const Key('catalog-vehicle-add'),
              onPressed: _addVehicle,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: rows.length,
            itemBuilder: (_, idx) {
              final item = rows[idx];
              return ListTile(
                dense: true,
                title: Text('${item.$1} | ${item.$2}'),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => setState(() {
                    _vehicles[item.$1]?.remove(item.$2);
                  }),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleListTab({
    required List<String> items,
    required TextEditingController controller,
    required String label,
    required String keyPrefix,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: Key('$keyPrefix-input'),
                controller: controller,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(isDense: true, labelText: label),
                onSubmitted: (_) => _addListItem(items, controller),
              ),
            ),
            IconButton(
              key: Key('$keyPrefix-add'),
              onPressed: () => _addListItem(items, controller),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, idx) => ListTile(
              dense: true,
              title: Text(items[idx]),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => setState(() => items.removeAt(idx)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

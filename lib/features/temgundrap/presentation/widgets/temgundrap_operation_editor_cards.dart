import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_presets.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_defaults.dart';
import 'package:personelapp2/features/temgundrap/presentation/view_models/temgundrap_operation_draft.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_commander_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_operation_area_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_preset_picker.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_strength_editor.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_time_section.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_vehicle_editor.dart';

class TemgundrapEditorMissionCard extends StatelessWidget {
  const TemgundrapEditorMissionCard({
    required this.draft,
    required this.catalog,
    required this.purposeItems,
    required this.selectedPresetId,
    required this.onSelectPreset,
    required this.onSavePreset,
    required this.onDeletePreset,
    super.key,
  });

  final TemgundrapOperationDraft draft;
  final TemgundrapCatalogData catalog;
  final Set<String> purposeItems;
  final String? selectedPresetId;
  final ValueChanged<TemgundrapMissionPreset> onSelectPreset;
  final VoidCallback onSavePreset;
  final VoidCallback onDeletePreset;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TemgundrapPresetPicker(
              embedded: true,
              presets: catalog.allPresets,
              selectedPresetId: selectedPresetId,
              onSelect: onSelectPreset,
              onSaveCurrent: onSavePreset,
              onDeleteSelected: onDeletePreset,
            ),
            const Divider(height: 20),
            KeyedSubtree(
              key: ValueKey('issuing-unit-wrap-${draft.issuingUnit}'),
              child: DropdownButtonFormField<String>(
                key: const Key('issuing-unit'),
                initialValue: draft.issuingUnit,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: context.l10n.temgundrapIssuingUnit,
                ),
                items: {
                  defaultTemgundrapIssuingUnit,
                  if (draft.issuingUnit.trim().isNotEmpty) draft.issuingUnit,
                }
                    .map((u) => DropdownMenuItem(
                          value: u,
                          child: Text(u, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) => draft.setIssuingUnit(v ?? ''),
              ),
            ),
            const SizedBox(height: 10),
            TemgundrapOperationAreaPicker(
              initialValue: draft.operationArea,
              areas: catalog.areaOptionsWithCustom,
              onChanged: draft.setOperationArea,
            ),
            const SizedBox(height: 10),
            KeyedSubtree(
              key: ValueKey('purpose-wrap-${draft.purpose}'),
              child: DropdownButtonFormField<String>(
                key: const Key('operation-purpose'),
                initialValue: draft.purpose,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: context.l10n.temgundrapOperationPurpose,
                ),
                selectedItemBuilder: (_) => purposeItems
                    .map((e) => Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            e.replaceAll('\n', ' '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                items: purposeItems
                    .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                    .toList(),
                onChanged: (v) => draft.setPurpose(v ?? ''),
              ),
            ),
          ],
        ),
      );
}

class TemgundrapEditorForceCard extends StatelessWidget {
  const TemgundrapEditorForceCard({
    required this.draft,
    required this.catalog,
    required this.personnel,
    required this.onPhoneLearned,
    super.key,
  });

  final TemgundrapOperationDraft draft;
  final TemgundrapCatalogData catalog;
  final AsyncValue<List<PersonelTableData>> personnel;
  final Future<void> Function(int personnelId, String phone) onPhoneLearned;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            personnel.when(
              data: (items) => TemgundrapCommanderPicker(
                embedded: true,
                initialValue: draft.commander,
                options: items
                    .map((item) => TemgundrapCommanderOption(
                          id: item.id,
                          name: item.adSoyad,
                          rank: item.rutbe,
                          phone: item.telefon ?? '',
                        ))
                    .toList(),
                onChanged: draft.setCommander,
                onPhoneLearned: onPhoneLearned,
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text(
                context.l10n.temgundrapPersonnelListLoadError(error.toString()),
              ),
            ),
            const Divider(height: 24),
            TemgundrapStrengthEditor(
              embedded: true,
              value: draft.strength,
              onChanged: draft.setStrength,
            ),
            const Divider(height: 24),
            TemgundrapVehicleEditor(
              embedded: true,
              catalog: catalog.vehicles,
              vehicles: draft.vehicles,
              onAdd: (v) {
                if (!draft.addVehicle(v)) {
                  AppNotifications.info(
                    context.l10n.temgundrapVehiclePlateAlreadyExists,
                  );
                }
              },
              onRemove: draft.removeVehicle,
            ),
          ],
        ),
      );
}

class TemgundrapEditorScheduleCard extends StatelessWidget {
  const TemgundrapEditorScheduleCard({
    required this.draft,
    required this.descriptionController,
    required this.onStartTap,
    required this.onEndTap,
    required this.onPickDescriptionTemplate,
    super.key,
  });

  final TemgundrapOperationDraft draft;
  final TextEditingController descriptionController;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;
  final VoidCallback onPickDescriptionTemplate;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TemgundrapTimeSection(
              embedded: true,
              startAt: draft.startAt,
              endAt: draft.endAt,
              onStartTap: onStartTap,
              onEndTap: onEndTap,
              onEndPlusOneDay: () => draft.setEnd(DateTime(
                draft.endAt.year,
                draft.endAt.month,
                draft.endAt.day + 1,
                draft.endAt.hour,
                draft.endAt.minute,
              )),
              onStartTimeChanged: draft.setStart,
              onEndTimeChanged: draft.setEnd,
            ),
            const Divider(height: 24),
            TextFormField(
              key: const Key('operation-description'),
              controller: descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                isDense: true,
                labelText: context.l10n.temgundrapDescription,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const Key('pick-description-template'),
                onPressed: onPickDescriptionTemplate,
                icon: const Icon(Icons.description_outlined, size: 18),
                label: Text(context.l10n.temgundrapUseDescriptionTemplate),
              ),
            ),
          ],
        ),
      );
}

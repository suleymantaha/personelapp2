import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/notifications/app_notification.dart';
import 'package:personelapp2/core/utils/turkish_string_normalizer.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_catalog_store.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_presets.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/view_models/temgundrap_operation_draft.dart';

class TemgundrapPresetPicker extends StatelessWidget {
  const TemgundrapPresetPicker({
    required this.presets,
    required this.selectedPresetId,
    required this.onSelect,
    required this.onSaveCurrent,
    required this.onDeleteSelected,
    this.embedded = false,
    super.key,
  });

  final List<TemgundrapMissionPreset> presets;
  final String? selectedPresetId;
  final ValueChanged<TemgundrapMissionPreset> onSelect;
  final VoidCallback onSaveCurrent;
  final VoidCallback onDeleteSelected;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = presets
        .where((p) => p.id == selectedPresetId)
        .cast<TemgundrapMissionPreset?>()
        .firstOrNull;
    final canDelete = selected != null && !selected.isBuiltIn;

    final content = Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            key: const Key('operation-preset-picker'),
            initialValue: selected?.id,
            isExpanded: true,
            decoration: InputDecoration(
              isDense: true,
              labelText: l10n.temgundrapPresetSectionTitle,
              hintText: l10n.temgundrapPresetSelectHint,
              prefixIcon: const Icon(Icons.bookmark_border, size: 18),
            ),
            items: presets
                .map(
                  (preset) => DropdownMenuItem(
                    value: preset.id,
                    child: Text(
                      preset.isBuiltIn
                          ? preset.name
                          : l10n.temgundrapPresetSavedTag(preset.name),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              final found = presets.where((p) => p.id == id).firstOrNull;
              if (found != null) onSelect(found);
            },
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          key: const Key('operation-preset-save'),
          tooltip: l10n.temgundrapPresetSaveAction,
          visualDensity: VisualDensity.compact,
          onPressed: onSaveCurrent,
          icon: const Icon(Icons.bookmark_add_outlined, size: 20),
        ),
        if (canDelete)
          IconButton(
            key: const Key('operation-preset-delete'),
            tooltip: l10n.temgundrapPresetDeleteAction,
            visualDensity: VisualDensity.compact,
            onPressed: onDeleteSelected,
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
      ],
    );
    if (embedded) return content;
    return Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: content));
  }
}

Future<String?> promptTemgundrapPresetName(
  BuildContext context, {
  String initialValue = '',
}) async {
  final controller = TextEditingController(text: initialValue);
  final l10n = context.l10n;
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.temgundrapPresetNamePromptTitle),
      content: TextField(
        key: const Key('preset-name-input'),
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l10n.temgundrapPresetNamePromptLabel,
        ),
        onSubmitted: (v) => Navigator.pop(dialogContext, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.temgundrapDescriptionTemplatesCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(l10n.temgundrapDescriptionTemplatesSave),
        ),
      ],
    ),
  );
  controller.dispose();
  if (result == null || result.trim().isEmpty) return null;
  return result.trim();
}

Future<({TemgundrapCatalogData catalog, String? selectedId})?>
    saveDraftAsTemgundrapPreset({
  required BuildContext context,
  required TemgundrapCatalogStore store,
  required TemgundrapOperationDraft draft,
}) async {
  final l10n = context.l10n;
  if (draft.operationArea.trim().isEmpty && draft.description.trim().isEmpty) {
    AppNotifications.warning(l10n.temgundrapPresetMissingFields);
    return null;
  }
  final name = await promptTemgundrapPresetName(
    context,
    initialValue: draft.operationArea.split('\n').first.trim(),
  );
  if (name == null || !context.mounted) return null;
  final preset = TemgundrapMissionPreset.fromOperation(
    id: 'preset_${DateTime.now().microsecondsSinceEpoch}',
    name: name,
    operation: TemgundrapOperation(
      id: 'tmp',
      issuingUnit: draft.issuingUnit.trim(),
      operationArea: draft.operationArea.trim(),
      commander: draft.commander ??
          const CommanderSnapshot(
            personnelId: null,
            name: '',
            rank: '',
            phone: '',
          ),
      strength: draft.strength,
      vehicles: [...draft.vehicles],
      startAt: draft.startAt,
      endAt: draft.endAt,
      purpose: draft.purpose.trim(),
      description: draft.description.trim(),
    ),
  );
  final updated = await store.savePreset(preset);
  final nameKey = TurkishStringNormalizer.toLowerTr(name);
  final selectedId = updated.customPresets
      .where((p) => TurkishStringNormalizer.toLowerTr(p.name) == nameKey)
      .firstOrNull
      ?.id;
  AppNotifications.success(l10n.temgundrapPresetSavedSuccess(name));
  return (catalog: updated, selectedId: selectedId);
}

Future<TemgundrapCatalogData?> deleteTemgundrapPresetIfCustom({
  required BuildContext context,
  required TemgundrapCatalogStore store,
  required TemgundrapCatalogData catalog,
  required String? selectedPresetId,
}) async {
  final l10n = context.l10n;
  final preset = catalog.allPresets
      .where((p) => p.id == selectedPresetId)
      .firstOrNull;
  if (preset == null || preset.isBuiltIn) {
    AppNotifications.info(l10n.temgundrapPresetBuiltInProtected);
    return null;
  }
  final updated = await store.deletePreset(preset.id);
  AppNotifications.success(l10n.temgundrapPresetDeletedSuccess(preset.name));
  return updated;
}

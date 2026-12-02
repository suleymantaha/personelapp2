import 'package:flutter/material.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/features/temgundrap/data/temgundrap_repository.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_description_templates.dart';

/// Null means the user cancelled. No match leaves the converter's fallback intact.
Future<Map<int, String>?> pickTemgundrapDescriptions(
  BuildContext context, {
  required List<GunlukFaaliyetTableData> activities,
  required List<FaaliyetPersonelAtamaTableData> assignments,
}) async {
  final templates = TemgundrapDescriptionTemplates(
    await TemgundrapRepository().getDescriptionTemplates(),
  );
  if (!context.mounted) return null;
  if (templates.entries.isEmpty) return {};

  final typesByActivity = <int, Set<String>>{};
  for (final assignment in assignments) {
    typesByActivity
        .putIfAbsent(assignment.faaliyetId, () => <String>{})
        .add(assignment.gorevVeyaIzin);
  }
  final result = <int, String>{};
  for (final activity in activities) {
    final options =
        templates.optionsFor(typesByActivity[activity.id] ?? const {});
    if (options.isEmpty) continue;
    if (options.length == 1) {
      result[activity.id] = options.single;
      continue;
    }
    if (!context.mounted) return null;
    final selected = await showDialog<int>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text('Matbu açıklama: ${activity.faaliyetAdi}'),
        children: [
          for (var i = 0; i < options.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, i),
              child: Text(options[i]),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialog, -1),
            child: const Text('Kart başlığını kullan'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Aktarımı iptal et'),
          ),
        ],
      ),
    );
    if (selected == null || !context.mounted) return null;
    if (selected >= 0) result[activity.id] = options[selected];
  }
  return result;
}

import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_models.dart';

class BulkPhoneMatchRowCard extends StatelessWidget {
  const BulkPhoneMatchRowCard({
    required this.row,
    required this.allPersonnel,
    required this.onToggleSelected,
    required this.onSelectPersonnel,
    super.key,
  });

  final BulkPhoneMatchRow row;
  final List<PersonelTableData> allPersonnel;
  final ValueChanged<bool> onToggleSelected;
  final ValueChanged<PersonelTableData?> onSelectPersonnel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (badgeLabel, badgeColor) = switch (row.status) {
      BulkPhoneRowStatus.matched => (
          l10n.personnelBulkPhoneStatusMatched,
          context.approvedColor,
        ),
      BulkPhoneRowStatus.alreadySame => (
          l10n.personnelBulkPhoneStatusSame,
          context.textSecondary,
        ),
      BulkPhoneRowStatus.conflict => (
          l10n.personnelBulkPhoneStatusConflict,
          context.warningColor,
        ),
      BulkPhoneRowStatus.ambiguous => (
          l10n.personnelBulkPhoneStatusAmbiguous,
          context.warningColor,
        ),
      BulkPhoneRowStatus.unmatched => (
          l10n.personnelBulkPhoneStatusUnmatched,
          context.rejectedColor,
        ),
      BulkPhoneRowStatus.invalidPhone => (
          l10n.personnelBulkPhoneStatusInvalid,
          context.rejectedColor,
        ),
    };

    final pickerOptions = row.candidates.isNotEmpty
        ? row.candidates
        : allPersonnel;
    final showPicker = row.hasValidPhone &&
        (row.status == BulkPhoneRowStatus.ambiguous ||
            row.status == BulkPhoneRowStatus.unmatched);
    final selectedId = row.matchedPersonnel != null &&
            pickerOptions.any((p) => p.id == row.matchedPersonnel!.id)
        ? row.matchedPersonnel!.id
        : null;
    final currentPhone = row.matchedPersonnel?.telefon?.trim() ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: row.selected,
                  onChanged: row.hasValidPhone && row.matchedPersonnel != null
                      ? (v) => onToggleSelected(v ?? false)
                      : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.matchedPersonnel == null
                            ? row.rawName
                            : '${row.matchedPersonnel!.rutbe} '
                                '${row.matchedPersonnel!.adSoyad}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (row.matchedPersonnel != null &&
                          row.matchedPersonnel!.adSoyad.toLowerCase() !=
                              row.rawName.toLowerCase())
                        Text(
                          row.rawName,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      Text(
                        row.hasValidPhone
                            ? row.formattedPhone
                            : row.rawPhone,
                        style: TextStyle(
                          fontSize: 13,
                          color: row.hasValidPhone
                              ? context.textPrimary
                              : context.rejectedColor,
                        ),
                      ),
                      if (currentPhone.isNotEmpty)
                        Text(
                          l10n.personnelBulkPhoneCurrentNumber(currentPhone),
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            if (showPicker && pickerOptions.isNotEmpty) ...[
              const SizedBox(height: 6),
              DropdownButtonFormField<int?>(
                menuMaxHeight: modernDropdownMenuMaxHeight(context),
                borderRadius: modernDropdownBorderRadius,
                dropdownColor: modernDropdownColor(context),
                initialValue: selectedId,
                isExpanded: true,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.personnelBulkPhoneSelectTarget,
                ),
                items: pickerOptions
                    .map(
                      (p) => DropdownMenuItem<int?>(
                        value: p.id,
                        child: Text(
                          '${p.rutbe} ${p.adSoyad} (${p.birlik})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (id) {
                  final match = id == null
                      ? null
                      : pickerOptions.where((p) => p.id == id).firstOrNull;
                  onSelectPersonnel(match);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

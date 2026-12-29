import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/visual_palette.dart';

class TransferTargetPicker extends StatelessWidget {
  const TransferTargetPicker({
    required this.sourceActivity,
    required this.activitiesAsync,
    required this.selectedTargetId,
    required this.createNewActivity,
    required this.newActivityNameController,
    required this.targetKeyPrefix,
    required this.createButtonKey,
    required this.newNameFieldKey,
    required this.onSelectTarget,
    required this.onStartCreateNew,
    required this.onNewNameChanged,
    super.key,
  });

  final GunlukFaaliyetTableData sourceActivity;
  final AsyncValue<List<GunlukFaaliyetTableData>> activitiesAsync;
  final int? selectedTargetId;
  final bool createNewActivity;
  final TextEditingController newActivityNameController;
  final String targetKeyPrefix;
  final Key createButtonKey;
  final Key newNameFieldKey;
  final ValueChanged<int?> onSelectTarget;
  final VoidCallback onStartCreateNew;
  final VoidCallback onNewNameChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.arrow_upward_rounded,
                  size: 14,
                  color: context.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.transferPersonnelSourceLabel(
                      sourceActivity.faaliyetAdi,
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.transferPersonnelSelectTarget,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: context.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          activitiesAsync.when(
            data: (activities) {
              final sameDay = activities
                  .where(
                    (a) =>
                        a.tarih == sourceActivity.tarih &&
                        a.id != sourceActivity.id,
                  )
                  .toList();

              final activityList = sameDay.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: context.pendingColor,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.l10n.transferActivitiesNoOtherActivities(
                                sourceActivity.tarih,
                              ),
                              style: TextStyle(
                                color: context.pendingColor,
                                fontStyle: FontStyle.italic,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 260),
                      child: SingleChildScrollView(
                        child: RadioGroup<int>(
                          groupValue: selectedTargetId,
                          onChanged: onSelectTarget,
                          child: Column(
                            children: sameDay.map((activity) {
                              final isSelected =
                                  selectedTargetId == activity.id;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? context.accentOrOlive
                                          .withValues(alpha: 0.10)
                                      : VisualPalette.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? context.accentOrOlive
                                        : context.colorScheme.outlineVariant
                                            .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: RadioListTile<int>(
                                    key: Key('$targetKeyPrefix-${activity.id}'),
                                    dense: true,
                                    value: activity.id,
                                    activeColor: context.accentOrOlive,
                                    title: Text(
                                      activity.faaliyetAdi,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  activityList,
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: createNewActivity
                        ? TextField(
                            key: newNameFieldKey,
                            controller: newActivityNameController,
                            autofocus: true,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              labelText:
                                  context.l10n.transferPersonnelNewActivityLabel,
                              prefixIcon: const Icon(Icons.add_card_rounded),
                            ),
                            onChanged: (_) => onNewNameChanged(),
                          )
                        : OutlinedButton.icon(
                            key: createButtonKey,
                            onPressed: onStartCreateNew,
                            icon: const Icon(Icons.add_card_rounded),
                            label: Text(
                              context.l10n.transferPersonnelCreateNewOption,
                            ),
                          ),
                  ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Text(
              context.l10n.commonErrorWithDetails(err.toString()),
              style: TextStyle(color: context.rejectedColor),
            ),
          ),
        ],
      ),
    );
  }
}

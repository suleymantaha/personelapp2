import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';

class TemgundrapFormHeaderCard extends StatelessWidget {
  const TemgundrapFormHeaderCard({
    required this.unitTitleController,
    required this.date,
    required this.onPickDate,
    required this.validator,
    super.key,
  });

  final TextEditingController unitTitleController;
  final DateTime date;
  final VoidCallback onPickDate;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final unitField = TextFormField(
            key: const Key('document-unit-title'),
            controller: unitTitleController,
            decoration: InputDecoration(
              labelText: context.l10n.temgundrapUnitTitle,
              hintText: context.l10n.temgundrapUnitHint,
              prefixIcon: const Icon(Icons.account_balance_outlined),
            ),
            validator: validator,
          );
          final dateField = InkWell(
            key: const Key('document-date'),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            onTap: onPickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: context.l10n.temgundrapDocumentDate,
                prefixIcon: const Icon(Icons.calendar_month_outlined),
                suffixIcon: const Icon(Icons.edit_calendar_outlined, size: 18),
              ),
              child: Text(dateText),
            ),
          );
          if (constraints.maxWidth >= 640) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: unitField),
                const SizedBox(width: AppSpacing.sm),
                Expanded(flex: 2, child: dateField),
              ],
            );
          }
          return Column(
            children: [
              unitField,
              const SizedBox(height: AppSpacing.sm),
              dateField,
            ],
          );
        },
      ),
    );
  }
}

class TemgundrapApproverSettingsCard extends StatelessWidget {
  const TemgundrapApproverSettingsCard({
    required this.nameController,
    required this.rankController,
    required this.dutyController,
    required this.isDraft,
    required this.onDraftChanged,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController rankController;
  final TextEditingController dutyController;
  final bool isDraft;
  final ValueChanged<bool> onDraftChanged;

  @override
  Widget build(BuildContext context) {
    final summary = '${rankController.text.trim()} ${nameController.text.trim()}'.trim();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ExpansionTile(
            key: const Key('approver-section-tile'),
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(
              context.l10n.temgundrapApprovalInfo,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
            ),
            subtitle: Text(
              summary.isEmpty ? context.l10n.temgundrapApproverExpandHint : summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final nameField = TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: context.l10n.temgundrapApproverName,
                      hintText: context.l10n.temgundrapApproverNameHint,
                    ),
                  );
                  final rankField = TextFormField(
                    controller: rankController,
                    decoration: InputDecoration(
                      labelText: context.l10n.personnelRank,
                      hintText: context.l10n.temgundrapApproverRankHint,
                    ),
                  );
                  final dutyField = TextFormField(
                    controller: dutyController,
                    decoration: InputDecoration(
                      labelText: context.l10n.temgundrapApproverDuty,
                      hintText: context.l10n.temgundrapApproverDutyHint,
                    ),
                  );
                  if (constraints.maxWidth >= 640) {
                    return Row(
                      children: [
                        Expanded(child: nameField),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: rankField),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: dutyField),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      nameField,
                      const SizedBox(height: AppSpacing.sm),
                      rankField,
                      const SizedBox(height: AppSpacing.sm),
                      dutyField,
                    ],
                  );
                },
              ),
            ],
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(context.l10n.temgundrapSaveAsDraft),
            value: isDraft,
            onChanged: onDraftChanged,
          ),
        ],
      ),
    );
  }
}

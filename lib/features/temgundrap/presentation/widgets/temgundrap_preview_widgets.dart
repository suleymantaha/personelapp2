import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

export 'temgundrap_preview_output_bar.dart';

class TemgundrapPreviewApproverCard extends StatelessWidget {
  const TemgundrapPreviewApproverCard({required this.document, super.key});
  final TemgundrapDocument document;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: 220,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.cardBorderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                context.l10n.temgundrapSigned,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              const SizedBox(height: 4),
              if (document.approverName.isNotEmpty)
                Text(
                  document.approverName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14),
                ),
              if (document.approverRank.isNotEmpty)
                Text(
                  document.approverRank,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.textSecondary, fontSize: 13),
                ),
              if (document.approverDuty.isNotEmpty)
                Text(
                  document.approverDuty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.textSecondary, fontSize: 13),
                ),
            ],
          ),
        ),
      );
}

class TemgundrapPreviewDocumentHeader extends StatelessWidget {
  const TemgundrapPreviewDocumentHeader({
    required this.document,
    required this.date,
    super.key,
  });

  final TemgundrapDocument document;
  final String date;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.accentSubtleBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  Icon(Icons.description_outlined, color: context.accentOrOlive),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.unitTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.temgundrapDateAndOperationCount(
                        date, document.operations.length),
                    style:
                        TextStyle(color: context.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(
                document.isDraft
                    ? context.l10n.temgundrapStatusDraft
                    : context.l10n.temgundrapStatusCompleted,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
}

class TemgundrapPreviewOperationCard extends StatelessWidget {
  const TemgundrapPreviewOperationCard({
    required this.index,
    required this.operation,
    super.key,
  });

  final int index;
  final TemgundrapOperation operation;

  @override
  Widget build(BuildContext context) => AppCard(
        key: Key('preview-operation-$index'),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: context.accentOrOlive.withValues(alpha: .12),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: context.accentOrOlive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    operation.operationArea,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.groups_2_outlined, size: 17),
                  label: Text('${operation.totalStrength}'),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow(context, Icons.account_balance_outlined,
                context.l10n.temgundrapIssuingUnit, operation.issuingUnit),
            _infoRow(context, Icons.shield_outlined,
                context.l10n.temgundrapCommanderLabel, operation.commander.displayText),
            _infoRow(context, Icons.route_outlined,
                context.l10n.temgundrapForceLabel, operation.forceDescription),
            _infoRow(
              context,
              Icons.schedule_outlined,
              context.l10n.temgundrapTimeLabel,
              '${TemgundrapFormatters.militaryDateTime(operation.startAt)}\n'
                  '${TemgundrapFormatters.militaryDateTime(operation.endAt)}',
            ),
            _infoRow(context, Icons.flag_outlined,
                context.l10n.temgundrapPurposeShortLabel, operation.purpose),
            if (operation.description.isNotEmpty)
              _infoRow(context, Icons.notes_outlined,
                  context.l10n.temgundrapDescription, operation.description),
          ],
        ),
      );

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: context.accentOrOlive),
            const SizedBox(width: 10),
            SizedBox(
              width: 92,
              child: Text(
                label,
                style: TextStyle(
                    color: context.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '-' : value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
}

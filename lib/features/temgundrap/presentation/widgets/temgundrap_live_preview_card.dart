import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapLivePreviewCard extends StatelessWidget {
  const TemgundrapLivePreviewCard({
    required this.operationArea,
    required this.purpose,
    required this.startAt,
    required this.endAt,
    required this.strength,
    required this.vehicles,
    super.key,
  });

  final String operationArea;
  final String purpose;
  final DateTime startAt;
  final DateTime endAt;
  final TemgundrapStrength strength;
  final List<TemgundrapVehicleAssignment> vehicles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start =
        '${startAt.hour.toString().padLeft(2, '0')}:${startAt.minute.toString().padLeft(2, '0')}';
    final end =
        '${endAt.hour.toString().padLeft(2, '0')}:${endAt.minute.toString().padLeft(2, '0')}';
    final overnight = DateUtils.dateOnly(endAt).isAfter(DateUtils.dateOnly(startAt));
    final areaText = operationArea.replaceAll('\n', ' ').trim();
    final purposeText = purpose.replaceAll('\n', ' ').trim();
    final vehicleText = vehicles
        .map((v) => v.plate.trim().isEmpty ? v.model : '${v.model} (${v.plate})')
        .join(', ');

    return Container(
      key: const Key('operation-live-preview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.preview_outlined, size: 15, color: context.accentOrOlive),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.temgundrapLivePreviewTitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.accentOrOlive,
                  ),
                ),
              ),
              Text(
                '$start–$end${overnight ? ' ${l10n.temgundrapOvernightShortTag}' : ''}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
          if (areaText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              areaText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
          if (purposeText.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              purposeText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: context.textSecondary),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            vehicleText.isEmpty
                ? l10n.temgundrapForceSummaryChip(strength.total)
                : '${l10n.temgundrapForceSummaryChip(strength.total)} • $vehicleText',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

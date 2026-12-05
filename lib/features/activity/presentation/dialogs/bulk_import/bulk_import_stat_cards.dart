import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';

class BulkImportStatCard extends StatelessWidget {
  const BulkImportStatCard({
    required this.number,
    required this.label,
    required this.icon,
    super.key,
  });

  final int number;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Column(
          children: [
            Text(
              '$number',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: context.accentOrOlive,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 13, color: context.textSecondary),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BulkImportCompactStatBar extends StatelessWidget {
  const BulkImportCompactStatBar({
    required this.cardCount,
    required this.personnelCount,
    required this.dayCount,
    super.key,
  });

  final int cardCount;
  final int personnelCount;
  final int dayCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatChip(icon: Icons.assignment_rounded, text: context.l10n.bulkImportStatCardCount(cardCount)),
          Container(height: 14, width: 1, color: context.cardBorderColor),
          _StatChip(icon: Icons.groups_rounded, text: context.l10n.bulkImportStatPersonnelCount(personnelCount)),
          Container(height: 14, width: 1, color: context.cardBorderColor),
          _StatChip(icon: Icons.calendar_month_rounded, text: context.l10n.bulkImportStatDayCount(dayCount)),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: context.accentOrOlive),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: context.accentOrOlive,
          ),
        ),
      ],
    );
  }
}


import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

class BentoQuickChip {
  const BentoQuickChip({
    required this.label,
    required this.onTap,
    this.highlighted = false,
    this.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlighted;
  final Key? key;
}

class DashboardBentoModuleCard extends StatelessWidget {
  const DashboardBentoModuleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
    this.badgeText,
    this.badgeColor,
    this.quickChips = const [],
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;
  final String? badgeText;
  final Color? badgeColor;
  final List<BentoQuickChip> quickChips;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final resolvedBadgeColor = badgeColor ?? accentColor;

    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: Container(
        decoration: BoxDecoration(
          color: dark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: dark ? 0.18 : 0.11),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, size: 18, color: accentColor),
                      ),
                      if (badgeText != null)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: resolvedBadgeColor.withValues(
                                alpha: dark ? 0.18 : 0.11,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badgeText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: resolvedBadgeColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.textSecondary,
                        ),
                      ),
                      if (quickChips.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (var i = 0; i < quickChips.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              Expanded(
                                child: _QuickChipButton(
                                  chip: quickChips[i],
                                  accentColor: accentColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickChipButton extends StatelessWidget {
  const _QuickChipButton({required this.chip, required this.accentColor});

  final BentoQuickChip chip;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final bg = chip.highlighted
        ? accentColor.withValues(alpha: dark ? 0.24 : 0.14)
        : (dark
            ? AppColors.surfaceContainerHighDark
            : AppColors.backgroundSecondaryLight);
    final fg = chip.highlighted ? accentColor : context.textSecondary;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: chip.key,
        borderRadius: BorderRadius.circular(8),
        onTap: chip.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          child: Text(
            chip.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

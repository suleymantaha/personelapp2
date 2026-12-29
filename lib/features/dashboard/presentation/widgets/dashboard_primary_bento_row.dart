import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import 'package:personelapp2/features/dashboard/presentation/widgets/dashboard_quick_import_tile.dart';

class DashboardPrimaryBentoRow extends StatelessWidget {
  const DashboardPrimaryBentoRow({
    required this.isAdmin,
    required this.activeCardCount,
    required this.onActivityFormTap,
    required this.onTextImportTap,
    required this.onImageImportTap,
    this.gap = 8,
    super.key,
  });

  final bool isAdmin;
  final int activeCardCount;
  final VoidCallback onActivityFormTap;
  final VoidCallback onTextImportTap;
  final VoidCallback onImageImportTap;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = context.isDarkMode;
    final primaryHero = _PrimaryActivityHeroCard(
      title: l10n.dashboardActivitySchedule,
      subtitle: l10n.dashboardDailyDutyEntry,
      badge: l10n.dashboardCardsCountBadge(activeCardCount),
      onTap: onActivityFormTap,
    );
    if (!isAdmin) return primaryHero;

    final textTile = DashboardQuickImportTile(
      key: const ValueKey('dashboard-action-bulk-text'),
      icon: Icons.paste_rounded,
      title: l10n.dashboardQuickTextTitle,
      subtitle: l10n.dashboardQuickTextSubtitle,
      semanticTitle: l10n.dashboardBulkImportText,
      color: DutyColorPalette.colorFor('GOREVLI', isDark: dark),
      onTap: onTextImportTap,
    );
    final ocrTile = DashboardQuickImportTile(
      key: const ValueKey('dashboard-action-bulk-ocr'),
      icon: Icons.image_search_rounded,
      title: l10n.dashboardQuickOcrTitle,
      subtitle: l10n.dashboardQuickOcrSubtitle,
      semanticTitle: l10n.dashboardBulkImportImage,
      color: DutyColorPalette.colorFor('GULUSKUR', isDark: dark),
      onTap: onImageImportTap,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 330 ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.35;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: primaryHero),
              const SizedBox(height: 8),
              Expanded(
                flex: 2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: textTile),
                    const SizedBox(width: 8),
                    Expanded(child: ocrTile),
                  ],
                ),
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: primaryHero),
            SizedBox(width: gap),
            Expanded(
              child: Column(children: [
                Expanded(child: textTile),
                SizedBox(height: gap - 1),
                Expanded(child: ocrTile),
              ]),
            ),
          ],
        );
      },
    );
  }
}

class _PrimaryActivityHeroCard extends StatelessWidget {
  const _PrimaryActivityHeroCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  static const List<Color> _heroGradientDark = [
    Color(0xFF312E81),
    Color(0xFF1E2448),
  ];
  static const List<Color> _heroGradientLight = [
    Color(0xFF4F46E5),
    Color(0xFF3730A3),
  ];

  final String title, subtitle, badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: dark ? _heroGradientDark : _heroGradientLight,
    );

    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: Container(
        key: const ValueKey('dashboard-action-activity-form'),
        constraints: const BoxConstraints(minHeight: 96),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryDark.withValues(alpha: dark ? 0.45 : 0.25),
          ),
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6.5),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.edit_calendar_rounded,
                          size: 18,
                          color: AppColors.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.white.withValues(alpha: 0.82),
                        ),
                      ),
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

import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';

class DashboardBottomDock extends StatelessWidget {
  const DashboardBottomDock({
    required this.personnelSubtitle,
    required this.onPersonnelTap,
    required this.onOutputCenterTap,
    this.gap = 8,
    super.key,
  });

  final String personnelSubtitle;
  final VoidCallback onPersonnelTap;
  final VoidCallback onOutputCenterTap;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = context.isDarkMode;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Row(
        children: [
          Expanded(
            child: _DockTile(
              key: const ValueKey('dashboard-action-personnel'),
              icon: Icons.people_alt_outlined,
              title: l10n.dashboardPersonnelAndSquad,
              subtitle: personnelSubtitle,
              color: DutyColorPalette.colorFor('HAZIR KITA', isDark: dark),
              onTap: onPersonnelTap,
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            child: _DockTile(
              key: const ValueKey('dashboard-action-output-center'),
              icon: Icons.file_download_outlined,
              title: l10n.dashboardOutputCenterTitle,
              subtitle: l10n.dashboardOutputCenterSubtitle,
              color: DutyColorPalette.colorFor('HEYBET', isDark: dark),
              onTap: onOutputCenterTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _DockTile extends StatelessWidget {
  const _DockTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: Container(
        decoration: BoxDecoration(
          color: dark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: dark ? 0.18 : 0.11),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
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

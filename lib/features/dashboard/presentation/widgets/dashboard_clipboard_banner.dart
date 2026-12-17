import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';

class DashboardClipboardBanner extends StatelessWidget {
  const DashboardClipboardBanner({
    required this.onTap,
    required this.onDismiss,
    super.key,
  });

  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final accent = context.accentOrOlive;
    final l10n = context.l10n;

    return Container(
      key: const ValueKey('dashboard-clipboard-banner'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: dark ? 0.22 : 0.12),
            accent.withValues(alpha: dark ? 0.10 : 0.05),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: dark ? 0.42 : 0.28)),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.content_paste_go_rounded, size: 18, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.dashboardClipboardDetected,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, size: 16, color: accent),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n.dashboardClipboardDismissTooltip,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: context.textSecondary,
                  ),
                  onPressed: onDismiss,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

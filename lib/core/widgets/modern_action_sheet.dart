import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/widgets/modern_action_menu.dart';

Future<T?> showModernActionSheet<T>(
  BuildContext context, {
  required String title,
  required IconData icon,
  required List<ModernActionOption<T>> options,
  String? subtitle,
}) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => ModernActionSheet<T>(
      title: title,
      subtitle: subtitle,
      icon: icon,
      options: options,
    ),
  );
}

class ModernActionSheet<T> extends StatelessWidget {
  const ModernActionSheet({
    required this.title,
    required this.icon,
    required this.options,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final List<ModernActionOption<T>> options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ModernActionIconBadge(icon: icon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ...options.map(
              (option) => ModernActionTile<T>(
                option: option,
                onTap: () => Navigator.pop(context, option.value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

ShapeBorder modernPopupShape(BuildContext context) => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.cardBorderColor),
    );

BorderRadius get modernDropdownBorderRadius => BorderRadius.circular(16);

double modernDropdownMenuMaxHeight(BuildContext context) {
  final availableHeight = MediaQuery.sizeOf(context).height * 0.52;
  return availableHeight.clamp(240.0, 420.0);
}

Color modernDropdownColor(BuildContext context) =>
    context.colorScheme.surfaceContainerHigh;

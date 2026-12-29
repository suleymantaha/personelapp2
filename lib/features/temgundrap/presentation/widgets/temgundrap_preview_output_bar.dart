import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';

class TemgundrapPreviewOutputBar extends StatelessWidget {
  const TemgundrapPreviewOutputBar({
    required this.onPrint,
    required this.onShare,
    required this.onExcel,
    this.pending = false,
    super.key,
  });

  final VoidCallback? onPrint;
  final VoidCallback? onShare;
  final VoidCallback? onExcel;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    Widget action({
      required Key key,
      required IconData icon,
      required String label,
      required VoidCallback? onPressed,
      bool tonal = false,
    }) {
      final style = FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
      final child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
      final cb = pending ? null : onPressed;
      return Expanded(
        child: SizedBox(
          height: 48,
          child: tonal
              ? FilledButton.tonal(
                  key: key,
                  onPressed: cb,
                  style: style,
                  child: child,
                )
              : FilledButton(
                  key: key,
                  onPressed: cb,
                  style: style,
                  child: child,
                ),
        ),
      );
    }

    return SafeArea(
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                action(
                  key: const Key('preview-excel'),
                  onPressed: onExcel,
                  icon: Icons.table_view_outlined,
                  label: context.l10n.watchExportExcel,
                  tonal: true,
                ),
                const SizedBox(width: 8),
                action(
                  key: const Key('preview-share'),
                  onPressed: onShare,
                  icon: Icons.picture_as_pdf_outlined,
                  label: context.l10n.temgundrapSharePdfAction,
                  tonal: true,
                ),
                const SizedBox(width: 8),
                action(
                  key: const Key('preview-print'),
                  onPressed: onPrint,
                  icon: Icons.print_outlined,
                  label: context.l10n.commonPrint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

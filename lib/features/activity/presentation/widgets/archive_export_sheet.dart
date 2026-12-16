import 'archive_export_time_options.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/features/activity/presentation/widgets/archive_ui_primitives.dart';

enum ArchiveExportType {
  excel,
  image,
  pdf,
  print,
  text,
  temgundrap,
}

class ArchiveExportResult {
  const ArchiveExportResult({
    required this.type,
    this.timeRange,
  });

  final ArchiveExportType type;
  final String? timeRange;
}

Future<ArchiveExportResult?> showArchiveExportSheet(
  BuildContext context, {
  required String subtitle,
  String? initialTimeRange,
  bool showTemgundrap = true,
}) {
  return showModalBottomSheet<ArchiveExportResult>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) => ArchiveExportSheet(
      subtitle: subtitle,
      initialTimeRange: initialTimeRange,
      showTemgundrap: showTemgundrap,
    ),
  );
}

class ArchiveExportSheet extends StatefulWidget {
  const ArchiveExportSheet({
    required this.subtitle,
    this.initialTimeRange,
    this.showTemgundrap = true,
    super.key,
  });

  final String subtitle;
  final String? initialTimeRange;
  final bool showTemgundrap;

  @override
  State<ArchiveExportSheet> createState() => _ArchiveExportSheetState();
}

class _ArchiveExportSheetState extends State<ArchiveExportSheet> {
  late final TextEditingController _timeController;

  @override
  void initState() {
    super.initState();
    _timeController =
        TextEditingController(text: widget.initialTimeRange ?? '');
  }

  @override
  void dispose() {
    _timeController.dispose();
    super.dispose();
  }

  void _select(ArchiveExportType type) {
    final raw = _timeController.text.trim();
    Navigator.pop(
      context,
      ArchiveExportResult(
        type: type,
        timeRange: raw.isEmpty ? null : raw,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NizamSheetHeader(
              title: l10n.archiveExportTakeOutputTitle,
              summaryPill: widget.subtitle,
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 10),
            ArchiveExportTimeOptions(controller: _timeController),
            const SizedBox(height: 12),
            Text(
              l10n.archiveExportFormatsHeader,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: cs.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _gridOption(
                    ArchiveExportType.excel,
                    Icons.table_chart_outlined,
                    l10n.archiveExportExcelTitle,
                    '.xlsx',
                    dark ? AppColors.approvedDark : AppColors.approvedGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _gridOption(
                    ArchiveExportType.pdf,
                    Icons.picture_as_pdf_outlined,
                    l10n.archiveExportPdfTitle,
                    l10n.archiveExportChooseLayoutShareDesc,
                    context.rejectedColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _gridOption(
                    ArchiveExportType.image,
                    Icons.image_outlined,
                    l10n.rosterImageAction,
                    l10n.archiveExportSinglePngDesc,
                    dark ? AppColors.tealDark : AppColors.cardTeal,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _gridOption(
                    ArchiveExportType.print,
                    Icons.print_outlined,
                    l10n.archiveExportPrintTitle,
                    l10n.archiveExportChooseLayoutPrintDesc,
                    cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.archiveExportOtherHeader,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: cs.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            _rowOption(
              ArchiveExportType.text,
              Icons.share_outlined,
              l10n.archiveExportTextTitle,
              l10n.archiveExportForMessagingDesc,
              cs.primary,
            ),
            if (widget.showTemgundrap)
              _rowOption(
                ArchiveExportType.temgundrap,
                Icons.assignment_outlined,
                l10n.activityArchiveExportToTemgundrap,
                l10n.archiveExportTemgundrapDraftDesc,
                context.pendingColor,
              ),
          ],
        ),
      ),
    );
  }

  Widget _gridOption(
    ArchiveExportType type,
    IconData icon,
    String title,
    String subtitle,
    Color tint,
  ) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: cs.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        key: Key('export-option-${type.name}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _select(type),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: dark ? 0.20 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: tint, size: 19),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowOption(
    ArchiveExportType type,
    IconData icon,
    String title,
    String subtitle,
    Color tint,
  ) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: Key('export-option-${type.name}'),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: dark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: tint, size: 19),
          ),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle),
          trailing:
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          onTap: () => _select(type),
        ),
      ),
    );
  }
}

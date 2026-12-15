import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/widgets/app_card.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/services/temgundrap_excel_exporter.dart';
import 'package:personelapp2/features/temgundrap/services/temgundrap_pdf_exporter.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';

class TemgundrapPreviewScreen extends StatefulWidget {
  const TemgundrapPreviewScreen({
    required this.document,
    this.onPrint,
    this.onShare,
    this.onExcel,
    super.key,
  });

  final TemgundrapDocument document;
  final Future<void> Function()? onPrint;
  final Future<void> Function()? onShare;
  final Future<void> Function()? onExcel;

  @override
  State<TemgundrapPreviewScreen> createState() =>
      _TemgundrapPreviewScreenState();
}

class _TemgundrapPreviewScreenState extends State<TemgundrapPreviewScreen> {
  bool _outputPending = false;
  TemgundrapDocument get document => widget.document;

  Rect? _shareOrigin(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null;
  }

  Future<void> _print(BuildContext context) =>
      widget.onPrint?.call() ??
      TemgundrapPdfExporter.printDocument(document, context.l10n);
  Future<void> _share(BuildContext context) =>
      widget.onShare?.call() ??
      TemgundrapPdfExporter.shareDocument(
          document, context.l10n, _shareOrigin(context));
  Future<void> _shareExcel(BuildContext context) =>
      widget.onExcel?.call() ??
      TemgundrapExcelExporter.share(
          document, context.l10n, _shareOrigin(context));

  Future<void> _output(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    if (_outputPending) return;
    setState(() => _outputPending = true);
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
            SizedBox(width: 12),
            Expanded(child: Text(context.l10n.temgundrapPreparingDocument)),
          ],
        ),
        duration: Duration(seconds: 4),
      ),
    );
    try {
      await action();
      if (mounted) messenger.hideCurrentSnackBar();
    } catch (error) {
      if (context.mounted) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text(context.l10n.temgundrapOutputPrepareError('$error'), style: TextStyle(color: context.colorScheme.onError)),
            backgroundColor: context.colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _outputPending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd MMMM yyyy', 'tr_TR').format(document.date);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.temgundrapPreviewTitle),
        actions: [
          IconButton(
            key: const Key('preview-print-icon'),
            tooltip: context.l10n.commonPrint,
            onPressed: () => _output(context, () => _print(context)),
            icon: const Icon(Icons.print_outlined),
          ),
          IconButton(
            key: const Key('preview-share-icon'),
            tooltip: context.l10n.temgundrapSharePdfAction,
            onPressed: () => _output(context, () => _share(context)),
            icon: const Icon(Icons.ios_share_outlined),
          ),
        ],
      ),
      bottomNavigationBar: _OutputBar(
        onPrint: () => _output(context, () => _print(context)),
        onShare: () => _output(context, () => _share(context)),
        onExcel: () => _output(context, () => _shareExcel(context)),
      ),
      body: TurkishFlagWatermarkBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 16,
                    20,
                    wide ? 32 : 16,
                    12,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: _DocumentHeader(document: document, date: date),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 16,
                    0,
                    wide ? 32 : 16,
                    28,
                  ),
                  sliver: wide
                      ? SliverList.separated(
                          itemCount: (document.operations.length + 1) ~/ 2,
                          itemBuilder: (context, row) => Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var column = 0; column < 2; column++) ...[
                                if (column == 1) const SizedBox(width: 16),
                                Expanded(
                                    child: row * 2 + column <
                                            document.operations.length
                                        ? _OperationCard(
                                            index: row * 2 + column,
                                            operation: document
                                                .operations[row * 2 + column])
                                        : const SizedBox.shrink()),
                              ],
                            ],
                          ),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                        )
                      : SliverList.separated(
                          itemCount: document.operations.length,
                          itemBuilder: (context, index) => _OperationCard(
                            index: index,
                            operation: document.operations[index],
                          ),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                        ),
                ),
                if (document.approverName.isNotEmpty ||
                    document.approverRank.isNotEmpty ||
                    document.approverDuty.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 32 : 16,
                      12,
                      wide ? 32 : 16,
                      32,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _ApproverCard(document: document),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ApproverCard extends StatelessWidget {
  const _ApproverCard({required this.document});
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

class _DocumentHeader extends StatelessWidget {
  const _DocumentHeader({required this.document, required this.date});
  final TemgundrapDocument document;
  final String date;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.accentOrOlive.withValues(alpha: .16),
              context.colorScheme.surfaceContainerLow,
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border:
              Border.all(color: context.accentOrOlive.withValues(alpha: .25)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: context.accentOrOlive,
              child:
                  Icon(Icons.description_outlined, color: context.onAccentOrOlive),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.unitTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.temgundrapDateAndOperationCount(
                      date,
                      document.operations.length,
                    ),
                    style: TextStyle(color: context.textSecondary),
                  ),
                ],
              ),
            ),
            Chip(
              label: Text(
                document.isDraft
                    ? context.l10n.temgundrapStatusDraft
                    : context.l10n.temgundrapStatusCompleted,
              ),
            ),
          ],
        ),
      );
}

class _OperationCard extends StatelessWidget {
  const _OperationCard({required this.index, required this.operation});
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
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.groups_2_outlined, size: 17),
                  label: Text('${operation.totalStrength}'),
                ),
              ],
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.account_balance_outlined,
              label: context.l10n.temgundrapIssuingUnit,
              value: operation.issuingUnit,
            ),
            _InfoRow(
              icon: Icons.shield_outlined,
              label: context.l10n.temgundrapCommanderLabel,
              value: operation.commander.displayText,
            ),
            _InfoRow(
              icon: Icons.route_outlined,
              label: context.l10n.temgundrapForceLabel,
              value: operation.forceDescription,
            ),
            _InfoRow(
              icon: Icons.schedule_outlined,
              label: context.l10n.temgundrapTimeLabel,
              value:
                  '${TemgundrapFormatters.militaryDateTime(operation.startAt)}\n${TemgundrapFormatters.militaryDateTime(operation.endAt)}',
            ),
            _InfoRow(
              icon: Icons.flag_outlined,
              label: context.l10n.temgundrapPurposeShortLabel,
              value: operation.purpose,
            ),
            if (operation.description.isNotEmpty)
              _InfoRow(
                icon: Icons.notes_outlined,
                label: context.l10n.temgundrapDescription,
                value: operation.description,
              ),
          ],
        ),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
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
                  color: context.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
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

class _OutputBar extends StatelessWidget {
  const _OutputBar({
    required this.onPrint,
    required this.onShare,
    required this.onExcel,
  });
  final VoidCallback onPrint;
  final VoidCallback onShare;
  final VoidCallback onExcel;
  @override
  Widget build(BuildContext context) {
    Widget action({
      required Key key,
      required IconData icon,
      required String label,
      required VoidCallback onPressed,
    }) =>
        Expanded(
          child: SizedBox(
            height: 68,
            child: FilledButton(
              key: key,
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            action(
              key: const Key('preview-excel'),
              onPressed: onExcel,
              icon: Icons.table_view_outlined,
              label: context.l10n.watchExportExcel,
            ),
            const SizedBox(width: 8),
            action(
              key: const Key('preview-share'),
              onPressed: onShare,
              icon: Icons.picture_as_pdf_outlined,
              label: context.l10n.temgundrapSharePdfAction,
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
    );
  }
}

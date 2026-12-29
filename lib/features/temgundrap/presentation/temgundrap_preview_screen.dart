import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:personelapp2/core/theme/app_theme.dart';
import 'package:personelapp2/core/theme/spacing.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';
import 'package:personelapp2/features/temgundrap/presentation/widgets/temgundrap_preview_widgets.dart';
import 'package:personelapp2/features/temgundrap/services/temgundrap_excel_exporter.dart';
import 'package:personelapp2/features/temgundrap/services/temgundrap_pdf_exporter.dart';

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
            const SizedBox(width: 12),
            Expanded(child: Text(context.l10n.temgundrapPreparingDocument)),
          ],
        ),
        duration: const Duration(seconds: 4),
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
            content: Text(
              context.l10n.temgundrapOutputPrepareError('$error'),
              style: TextStyle(color: context.colorScheme.onError),
            ),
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
    final date = DateFormat.localeExists('tr_TR')
        ? DateFormat('dd MMMM yyyy', 'tr_TR').format(document.date)
        : DateFormat('dd.MM.yyyy').format(document.date);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.temgundrapPreviewTitle),
        actions: [
          IconButton(
            key: const Key('preview-print-icon'),
            tooltip: context.l10n.commonPrint,
            onPressed: _outputPending
                ? null
                : () => _output(context, () => _print(context)),
            icon: const Icon(Icons.print_outlined),
          ),
          IconButton(
            key: const Key('preview-share-icon'),
            tooltip: context.l10n.temgundrapSharePdfAction,
            onPressed: _outputPending
                ? null
                : () => _output(context, () => _share(context)),
            icon: const Icon(Icons.ios_share_outlined),
          ),
        ],
      ),
      bottomNavigationBar: TemgundrapPreviewOutputBar(
        pending: _outputPending,
        onPrint: () => _output(context, () => _print(context)),
        onShare: () => _output(context, () => _share(context)),
        onExcel: () => _output(context, () => _shareExcel(context)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          final padH = wide ? AppSpacing.xl : AppSpacing.pagePadding;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        padH, AppSpacing.md, padH, AppSpacing.sm),
                    sliver: SliverToBoxAdapter(
                      child: TemgundrapPreviewDocumentHeader(
                        document: document,
                        date: date,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(padH, 0, padH, AppSpacing.lg),
                    sliver: wide
                        ? SliverList.separated(
                            itemCount: (document.operations.length + 1) ~/ 2,
                            itemBuilder: (context, row) => Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var column = 0; column < 2; column++) ...[
                                  if (column == 1)
                                    const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: row * 2 + column <
                                            document.operations.length
                                        ? TemgundrapPreviewOperationCard(
                                            index: row * 2 + column,
                                            operation: document
                                                .operations[row * 2 + column],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.sm),
                          )
                        : SliverList.separated(
                            itemCount: document.operations.length,
                            itemBuilder: (context, index) =>
                                TemgundrapPreviewOperationCard(
                              index: index,
                              operation: document.operations[index],
                            ),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 0),
                          ),
                  ),
                  if (document.approverName.isNotEmpty ||
                      document.approverRank.isNotEmpty ||
                      document.approverDuty.isNotEmpty)
                    SliverPadding(
                      padding:
                          EdgeInsets.fromLTRB(padH, 0, padH, AppSpacing.xl),
                      sliver: SliverToBoxAdapter(
                        child: TemgundrapPreviewApproverCard(document: document),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

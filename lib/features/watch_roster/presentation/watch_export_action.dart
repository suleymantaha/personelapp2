import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:share_plus/share_plus.dart';
import '../../activity/services/roster_share_file.dart';
import '../domain/watch_roster.dart';
import '../services/watch_excel.dart';
import '../services/watch_export_cleanup.dart';
import '../services/watch_export_data.dart';
import '../services/watch_pdf.dart';
import '../services/watch_png.dart';

enum _Format { xlsx, pdf, png }

const _exportFilePrefix = 'nobet_cizelgesi';

class WatchExportAction extends StatefulWidget {
  const WatchExportAction(
      {super.key, required this.month, required this.roster});
  final DateTime month;
  final WatchRoster? roster;

  @override
  State<WatchExportAction> createState() => _WatchExportActionState();
}

class _WatchExportActionState extends State<WatchExportAction> {
  bool busy = false;

  Future<void> _export(_Format format) async {
    final roster = widget.roster;
    if (busy || roster == null) return;
    final month = widget.month;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    setState(() => busy = true);
    try {
      await cleanOldWatchExports();
      if (!mounted) return;
      final data = WatchExportData.fromRoster(month, roster, context.l10n);
      final parts = switch (format) {
        _Format.xlsx => [generateWatchExcel(data)],
        _Format.pdf => [await generateWatchPdf(data)],
        _Format.png => await generateWatchPng(data),
      };
      final prefix =
          '${_exportFilePrefix}_${month.toIso8601String().substring(0, 7)}';
      final files = <XFile>[];
      for (var index = 0; index < parts.length; index++) {
        final suffix = parts.length == 1
            ? ''
            : '_${(index + 1).toString().padLeft(3, '0')}';
        files.add(await createRosterShareFile(
            '$prefix$suffix.${format.name}', parts[index]));
      }
      if (!mounted ||
          widget.month != month ||
          !identical(widget.roster, roster)) {
        return;
      }
      await SharePlus.instance.share(ShareParams(
          files: files, subject: data.title, sharePositionOrigin: origin));
    } catch (error) {
      debugPrint('Watch roster export failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.watchExportFailed)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<_Format>(
      enabled: !busy && widget.roster != null,
      tooltip: l10n.watchExportAction,
      icon: busy
          ? const SizedBox.square(
              dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.ios_share),
      onSelected: _export,
      itemBuilder: (_) => [
        PopupMenuItem(value: _Format.xlsx, child: Text(l10n.watchExportExcel)),
        PopupMenuItem(value: _Format.pdf, child: Text(l10n.watchExportPdf)),
        PopupMenuItem(value: _Format.png, child: Text(l10n.watchExportPng)),
      ],
    );
  }
}

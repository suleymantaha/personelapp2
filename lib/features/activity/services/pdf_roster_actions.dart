part of 'pdf_roster_exporter.dart';

Future<void> pdfShareRoster({
  required String faaliyetAdi,
  required String tarih,
  required List<MilitaryRosterRow> rows,
  PdfRosterStyle style = PdfRosterStyle.verticalBlock,
  bool includeSignatures = false,
  List<RosterSigner> signers = heybetRosterSigners,
  String? timeRange,
}) async {
  final pdf = await pdfGenerateRoster(
    faaliyetAdi: faaliyetAdi,
    tarih: tarih,
    rows: rows,
    style: style,
    includeSignatures: includeSignatures,
    signers: signers,
    timeRange: timeRange,
  );

  final fileName = formatExportFileName(
    title: faaliyetAdi,
    date: tarih,
    extension: 'pdf',
  );
  final file = await createRosterShareFile(fileName, await pdf.save());

  final l10n = lookupAppLocalizations(const Locale('tr'));
  await SharePlus.instance.share(
    ShareParams(
      files: [file],
      text: l10n.rosterPdfShareText(faaliyetAdi),
    ),
  );
}

Future<void> pdfPrintRoster({
  required String faaliyetAdi,
  required String tarih,
  required List<MilitaryRosterRow> rows,
  PdfRosterStyle style = PdfRosterStyle.verticalBlock,
  bool includeSignatures = false,
  List<RosterSigner> signers = heybetRosterSigners,
  String? timeRange,
}) async {
  final pdf = await pdfGenerateRoster(
    faaliyetAdi: faaliyetAdi,
    tarih: tarih,
    rows: rows,
    style: style,
    includeSignatures: includeSignatures,
    signers: signers,
    timeRange: timeRange,
  );
  await const RosterPrintGateway().printDocument(
    name: '$faaliyetAdi - $tarih',
    document: pdf,
  );
}

/// Displays a modal bottom sheet to select from 3 PDF styles and exports/shares the PDF
Future<void> pdfShowStylePickerAndShare(
  BuildContext context, {
  required String faaliyetAdi,
  required String tarih,
  required List<MilitaryRosterRow> rows,
  Future<List<MilitaryRosterRow>> Function()? loadRows,
  bool includeSignatures = false,
  List<RosterSigner> signers = heybetRosterSigners,
  bool printDirectly = false,
  String? timeRange,
}) async {
  final selectedStyle = await showModalBottomSheet<PdfRosterStyle>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      final l10n = ctx.l10n;
      final colors = Theme.of(ctx).colorScheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.pdfStylePickerTitle,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.pdfStylePickerSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.dashboard_customize,
                    color: colors.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                title: Text(
                  l10n.pdfStyle1Title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  l10n.pdfStyle1Subtitle,
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () => Navigator.pop(ctx, PdfRosterStyle.verticalBlock),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(Icons.table_rows,
                      color: colors.onSecondaryContainer, size: 20),
                ),
                title: Text(
                  l10n.pdfStyle2Title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  l10n.pdfStyle2Subtitle,
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () => Navigator.pop(ctx, PdfRosterStyle.smartPageChunk),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: colors.tertiaryContainer,
                  child: Icon(Icons.view_day,
                      color: colors.onTertiaryContainer, size: 20),
                ),
                title: Text(
                  l10n.pdfStyle3Title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  l10n.pdfStyle3Subtitle,
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () => Navigator.pop(ctx, PdfRosterStyle.headerBand),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (selectedStyle != null && context.mounted) {
    final currentRows = loadRows == null ? rows : await loadRows();
    if (currentRows.isEmpty) return;
    if (printDirectly) {
      await pdfPrintRoster(
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: currentRows,
        style: selectedStyle,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
      );
    } else {
      await pdfShareRoster(
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: currentRows,
        style: selectedStyle,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
      );
    }
  }
}

Future<void> pdfShowStylePickerAndPrint(
  BuildContext context, {
  required String faaliyetAdi,
  required String tarih,
  required List<MilitaryRosterRow> rows,
  Future<List<MilitaryRosterRow>> Function()? loadRows,
  bool includeSignatures = false,
  List<RosterSigner> signers = heybetRosterSigners,
  String? timeRange,
}) {
  return pdfShowStylePickerAndShare(
    context,
    faaliyetAdi: faaliyetAdi,
    tarih: tarih,
    rows: rows,
    printDirectly: true,
    loadRows: loadRows,
    includeSignatures: includeSignatures,
    signers: signers,
    timeRange: timeRange,
  );
}

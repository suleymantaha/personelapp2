import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/temgundrap/domain/services/temgundrap_schedule_shifter.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_formatters.dart';
import 'package:personelapp2/features/temgundrap/domain/temgundrap_models.dart';

class TemgundrapArchivePickResult {
  const TemgundrapArchivePickResult({
    required this.operations,
    required this.replaceExisting,
  });

  final List<TemgundrapOperation> operations;
  final bool replaceExisting;
}

class TemgundrapArchivePickerDialog extends StatefulWidget {
  const TemgundrapArchivePickerDialog({
    required this.documents,
    required this.targetDate,
    super.key,
  });

  final List<TemgundrapDocument> documents;
  final DateTime targetDate;

  @override
  State<TemgundrapArchivePickerDialog> createState() =>
      _TemgundrapArchivePickerDialogState();
}

class _TemgundrapArchivePickerDialogState
    extends State<TemgundrapArchivePickerDialog> {
  String _selectedMonthKey = '';
  TemgundrapDocument? _selectedDoc;
  final Set<int> _selectedOpIndices = <int>{};

  static String _monthKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  static String _dateLabel(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  List<String> get _monthKeys {
    final keys = widget.documents
        .where((d) => d.operations.isNotEmpty)
        .map((d) => _monthKey(d.date))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
    return keys;
  }

  List<TemgundrapDocument> get _filteredDocuments {
    final nonEmpty = widget.documents.where((d) => d.operations.isNotEmpty);
    if (_selectedMonthKey.isEmpty) return nonEmpty.toList();
    return nonEmpty.where((d) => _monthKey(d.date) == _selectedMonthKey).toList();
  }

  @override
  void initState() {
    super.initState();
    final filtered = _filteredDocuments;
    if (filtered.isNotEmpty) _selectedDoc = filtered.first;
  }

  void _selectMonth(String value) {
    setState(() {
      _selectedMonthKey = value;
      final filtered = _filteredDocuments;
      _selectedDoc = filtered.isEmpty ? null : filtered.first;
      _selectedOpIndices.clear();
    });
  }

  void _selectDoc(TemgundrapDocument doc) {
    setState(() {
      _selectedDoc = doc;
      _selectedOpIndices.clear();
    });
  }

  void _importFullDay() {
    final doc = _selectedDoc;
    if (doc == null || doc.operations.isEmpty) return;
    Navigator.pop(
      context,
      TemgundrapArchivePickResult(
        operations: TemgundrapScheduleShifter.shiftAllToDate(
          doc.operations,
          widget.targetDate,
        ),
        replaceExisting: true,
      ),
    );
  }

  void _addSelected() {
    final doc = _selectedDoc;
    if (doc == null || _selectedOpIndices.isEmpty) return;
    final indices = _selectedOpIndices.toList()..sort();
    final picked = [
      for (final idx in indices)
        if (idx >= 0 && idx < doc.operations.length) doc.operations[idx],
    ];
    if (picked.isEmpty) return;
    Navigator.pop(
      context,
      TemgundrapArchivePickResult(
        operations: TemgundrapScheduleShifter.shiftAllToDate(
          picked,
          widget.targetDate,
        ),
        replaceExisting: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = _filteredDocuments;
    final selectedDoc = _selectedDoc;
    final months = _monthKeys;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: Text(l10n.temgundrapArchivePickerTitle),
      content: SizedBox(
        width: (MediaQuery.sizeOf(context).width - 64).clamp(280.0, 720.0),
        height: (MediaQuery.sizeOf(context).height * 0.56).clamp(260.0, 440.0),
        child: filtered.isEmpty && months.isEmpty
            ? Center(child: Text(l10n.temgundrapArchivePickerEmpty))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: const Key('archive-month-filter'),
                    initialValue: _selectedMonthKey,
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.filter_alt_outlined),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.temgundrapArchiveMonthAll),
                      ),
                      ...months.map(
                        (m) => DropdownMenuItem(value: m, child: Text(m)),
                      ),
                    ],
                    onChanged: (v) => _selectMonth(v ?? ''),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final listView = ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final doc = filtered[idx];
                            final selected = doc.id == selectedDoc?.id;
                            return ListTile(
                              key: Key('archive-doc-$idx'),
                              selected: selected,
                              dense: true,
                              title: Text(_dateLabel(doc.date)),
                              subtitle: Text(
                                l10n.temgundrapArchiveOperationsCount(
                                  doc.operations.length,
                                ),
                              ),
                              onTap: () => _selectDoc(doc),
                            );
                          },
                        );

                        final opsView = selectedDoc == null
                            ? const SizedBox.shrink()
                            : ListView.builder(
                                itemCount: selectedDoc.operations.length,
                                itemBuilder: (_, idx) {
                                  final op = selectedDoc.operations[idx];
                                  final checked =
                                      _selectedOpIndices.contains(idx);
                                  return CheckboxListTile(
                                    key: Key('archive-op-$idx'),
                                    dense: true,
                                    value: checked,
                                    title: Text(
                                      op.operationArea,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      '${op.commander.name} • ${TemgundrapFormatters.militaryDateTime(op.startAt)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onChanged: (val) => setState(() {
                                      if (val == true) {
                                        _selectedOpIndices.add(idx);
                                      } else {
                                        _selectedOpIndices.remove(idx);
                                      }
                                    }),
                                  );
                                },
                              );

                        if (constraints.maxWidth < 500) {
                          return Column(
                            children: [
                              Expanded(flex: 2, child: Card(child: listView)),
                              const SizedBox(height: 8),
                              Expanded(flex: 3, child: Card(child: opsView)),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(flex: 2, child: Card(child: listView)),
                            const SizedBox(width: 8),
                            Expanded(flex: 3, child: Card(child: opsView)),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.temgundrapDescriptionTemplatesCancel),
        ),
        OutlinedButton(
          key: const Key('archive-import-full-day'),
          onPressed: selectedDoc == null ? null : _importFullDay,
          child: Text(l10n.temgundrapArchiveImportAllDay),
        ),
        FilledButton(
          key: const Key('archive-add-selected'),
          onPressed: _selectedOpIndices.isEmpty ? null : _addSelected,
          child: Text(
            l10n.temgundrapArchiveAddSelected(_selectedOpIndices.length),
          ),
        ),
      ],
    );
  }
}

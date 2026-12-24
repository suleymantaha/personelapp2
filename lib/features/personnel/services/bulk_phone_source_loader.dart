import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_models.dart';
import 'package:personelapp2/features/personnel/domain/bulk_phone_assign_service.dart';

abstract interface class BulkPhoneSourceLoader {
  /// Opens a file picker (.xlsx, .csv, .txt) and returns parsed entries.
  /// Returns `null` when the user cancels the picker.
  Future<List<BulkPhoneSourceEntry>?> pickFromFile();

  /// Reads contacts from device address book.
  /// Returns `null` when contacts permission is denied.
  Future<List<BulkPhoneSourceEntry>?> loadFromContacts();
}

class DeviceBulkPhoneSourceLoader implements BulkPhoneSourceLoader {
  const DeviceBulkPhoneSourceLoader();

  static const XTypeGroup _spreadsheetGroup = XTypeGroup(
    label: 'Excel / CSV / TXT',
    extensions: ['xlsx', 'csv', 'txt'],
  );

  @override
  Future<List<BulkPhoneSourceEntry>?> pickFromFile() async {
    final file = await openFile(acceptedTypeGroups: const [_spreadsheetGroup]);
    if (file == null) return null;

    final lowerName = file.name.toLowerCase();
    final bytes = await file.readAsBytes();
    if (lowerName.endsWith('.xlsx')) {
      return parseXlsxBytes(bytes);
    }
    final content = utf8.decode(bytes, allowMalformed: true);
    return BulkPhoneAssignService.parseText(content);
  }

  @override
  Future<List<BulkPhoneSourceEntry>?> loadFromContacts() async {
    if (kIsWeb) return null;
    final granted = await FlutterContacts.requestPermission(readonly: true);
    if (!granted) return null;

    final contacts = await FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: false,
    );
    final entries = <BulkPhoneSourceEntry>[];
    for (final contact in contacts) {
      final name = contact.displayName.trim();
      if (name.isEmpty || contact.phones.isEmpty) continue;
      for (final phone in contact.phones) {
        final number = phone.number.trim();
        if (number.isEmpty) continue;
        entries.add(BulkPhoneSourceEntry(rawName: name, rawPhone: number));
      }
    }
    return entries;
  }

  /// Exposed for unit testing Excel parsing without a file dialog.
  static List<BulkPhoneSourceEntry> parseXlsxBytes(Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    final tableRows = <List<String>>[];
    for (final sheetName in excel.tables.keys) {
      final sheet = excel.tables[sheetName];
      if (sheet == null || sheet.rows.isEmpty) continue;
      for (final row in sheet.rows) {
        final cells = row
            .map((cell) => cell?.value?.toString().trim() ?? '')
            .toList(growable: false);
        if (cells.any((c) => c.isNotEmpty)) {
          tableRows.add(cells);
        }
      }
      if (tableRows.isNotEmpty) break;
    }
    return BulkPhoneAssignService.parseTableRows(tableRows);
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';

void main() {
  for (final heading in [
    'NÖB. SB.',
    'NÖBETÇİ SUBAY',
    'NÖBETÇİ SUBAY İsim Listesi'
  ]) {
    test('$heading assigns the person to the officer duty', () async {
      final draft = await BulkActivityImportDraft.fromRawText(
        '01.12.2026\n$heading\nRecai KAYA',
        matchBlocks: (blocks) async => [
          for (final block in blocks)
            block.copyWith(personnelList: [
              block.personnelList.single.copyWith(matchedPersonnelId: 1),
            ]),
        ],
      );
      expect(draft.blocks.single.personnelList.single.rawName, 'Recai KAYA');
      final request = draft.toPreparation().requests.single;
      expect(request.tarih, '2026-12-01');
      expect(request.faaliyetAdi, 'Nöbet');
      expect(request.personnelAssignments.single.duty, 'NÖB. SB.');
    });
  }
}

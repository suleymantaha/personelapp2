import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/activity/domain/bulk_activity_import_preparer.dart';

void main() {
  test('guard headers on one date go to one card with distinct row duties',
      () async {
    const duties = [
      'TTZA NÖB.',
      'GARAJ NÖB.',
      'KULE NÖB.',
      'MEBS NÖB.',
      'KAZANCI'
    ];
    final raw = [
      '04.12.2026',
      for (final duty in duties) '$duty İsim Listesi\n1-) J.Uzm.Çvş. Ali ÖRNEK'
    ].join('\n');
    var id = 0;
    final draft = await BulkActivityImportDraft.fromRawText(raw,
        matchBlocks: (blocks) async => [
              for (final b in blocks)
                b.copyWith(personnelList: [
                  b.personnelList.single.copyWith(matchedPersonnelId: ++id)
                ]),
            ]);
    final card = draft.toPreparation().requests.single;
    expect(card.faaliyetAdi, 'Nöbet');
    expect(card.tarih, '2026-12-04');
    expect(card.personnelAssignments.map((a) => a.duty), duties);
    expect(card.personnelAssignments.map((a) => a.note), duties);
    final conflicting = draft.blocks.map((b) => b.copyWith(personnelList: [
          b.personnelList.single.copyWith(matchedPersonnelId: 1)
        ]));
    expect(
        BulkActivityImportPreparer.prepare(conflicting)
            .duplicates
            .single
            .assignments,
        duties);
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/services/app_backup_codec.dart';

void main() {
  test('standalone nizam.html backup codec produces Dart-valid v2 .nizam with canonical SHA-256', () async {
    final result = await Process.run(
      'node',
      [
        '-e',
        '''
        const fs = require('fs');
        global.window = {};
        global.document = { documentElement: { setAttribute() {} } };
        eval(fs.readFileSync('web_standalone/src/i18n.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/sha256.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/domain_rules.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/domain_roster.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/backup_codec.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/store.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/store_activities.js', 'utf8'));
        eval(fs.readFileSync('web_standalone/src/store_prefs.js', 'utf8'));
        window.NizamStore.load();
        const p = window.NizamStore.addPersonnel({
          adSoyad: 'Şükrü Çelik',
          rutbe: 'J.Asb.Üçvş.',
          timId: 3,
          birlik: '1-B Timi',
          telefon: '05321112233',
        });
        window.NizamStore.createActivityWithAssignments({
          faaliyetAdi: 'Görev İzleme Örneği',
          tarih: '2026-12-24',
          items: [{ personelId: p.id, gorevVeyaIzin: 'GÖREVLİ', aciklama: 'Türkçe not: ğüşöçıİĞÜŞÖÇ' }],
        });
        const json = window.NizamBackupCodec.exportJson(window.NizamStore.get());
        process.stdout.write(json);
        '''
      ],
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );

    expect(result.exitCode, 0, reason: '${result.stderr}');
    final exportedJson = result.stdout as String;

    // Validate with the real Flutter/Dart AppBackupCodec (SHA-256 + schema + refs + sequences).
    const codec = AppBackupCodec();
    final parsed = codec.parseAndValidate(exportedJson);
    expect(parsed.personnel, hasLength(1));
    expect(parsed.personnel.single.adSoyad, 'Şükrü Çelik');
    expect(parsed.activities, hasLength(1));
    expect(parsed.activities.single.faaliyetAdi, 'Görev İzleme Örneği');
    expect(parsed.assignments, hasLength(1));
    expect(parsed.assignments.single.aciklama, 'Türkçe not: ğüşöçıİĞÜŞÖÇ');

    // Verify canonical checksum matches Dart's computeCanonicalChecksum bit-for-bit.
    final decoded = jsonDecode(exportedJson) as Map<String, dynamic>;
    final payload = Map<String, Object?>.from(decoded['payload'] as Map);
    expect(decoded['checksum'], AppBackupCodec.computeCanonicalChecksum(payload));
  });
}

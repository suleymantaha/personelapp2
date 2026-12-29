import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';

void main() {
  test('Yarbay is normalized to J.Yb.', () {
    expect(normalizeRank('J.Yrb.'), equals('J.Yb.'));
    expect(normalizeRank('Yrb'), equals('J.Yb.'));
    expect(normalizeRank('Per.Yb.'), equals('J.Yb.'));
    expect(normalizeRank('Yarbay'), equals('J.Yb.'));
  });

  test('Uzm. does not misclassify as Uzm.J. and ASCII variants normalize', () {
    expect(normalizeRank('Uzm.'), equals('J.Uzm.Çvş.'));
    expect(normalizeRank('UZM'), equals('J.Uzm.Çvş.'));
    expect(normalizeRank('Uzm.J.'), equals('Uzm.J.'));
    expect(normalizeRank('uzm j'), equals('Uzm.J.'));
    expect(normalizeRank('Utgm'), equals('J.Ütğm.'));
    expect(normalizeRank('Tgm'), equals('J.Tğm.'));
    expect(normalizeRank('Astgm'), equals('J.Astğm.'));
    expect(normalizeRank('Asb.Kd.Bcvs'), equals('J.Asb.Kd.Bçvş.'));
    expect(normalizeRank('Asb.Bcvs'), equals('J.Asb.Bçvş.'));
    expect(normalizeRank('Asb.Kd.Ucvs'), equals('J.Asb.Kd.Üçvş.'));
    expect(normalizeRank('Asb.Ucvs'), equals('J.Asb.Üçvş.'));
    expect(normalizeRank('Asb.Kd.Cvs'), equals('J.Asb.Kd.Çvş.'));
    expect(normalizeRank('Asb.Cvs'), equals('J.Asb.Çvş.'));
    expect(normalizeRank('Per.Asb.Çvş.'), equals('J.Asb.Çvş.'));
    expect(normalizeRank('Bcvs'), equals('J.Asb.Bçvş.'));
    expect(normalizeRank('Uz.Cvs'), equals('J.Uzm.Çvş.'));
  });

  group('getRankWeight tests', () {
    test('Officer ranks should be senior to NCOs and Enlisted', () {
      expect(getRankWeight('ALBAY'), lessThan(getRankWeight('YÜZBAŞI')));
      expect(getRankWeight('YÜZBAŞI'), lessThan(getRankWeight('TEĞMEN')));
      expect(getRankWeight('TEĞMEN'), lessThan(getRankWeight('ASB.KD.BÇVŞ')));
    });

    test('NCO ranks should be senior to Specialist Sergeants', () {
      expect(getRankWeight('ASB.KD.BÇVŞ'), lessThan(getRankWeight('ASB.ÇVŞ')));
      expect(getRankWeight('ASB.ÇVŞ'), lessThan(getRankWeight('UZM.ÇVŞ')));
    });

    test(
      'Specialist Sergeants and Uzman Jandarma should be senior to Private Enlisted',
      () {
        expect(getRankWeight('ASB.ÇVŞ'), lessThan(getRankWeight('Uzm.J.')));
        expect(getRankWeight('Uzm.J.'), lessThan(getRankWeight('UZM.ÇVŞ')));
        expect(getRankWeight('UZM.ÇVŞ'), lessThan(getRankWeight('SÖZ.ER')));
        expect(getRankWeight('SÖZ.ER'), lessThan(getRankWeight('ER')));
      },
    );

    test('Unknown ranks should return weight 300', () {
      expect(getRankWeight('SİVİL MEMUR'), equals(300));
    });
  });
}

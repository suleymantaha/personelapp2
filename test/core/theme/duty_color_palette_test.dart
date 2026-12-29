import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';

void main() {
  test('DutyColorPalette handles NFD combining dot U+0307 consistently', () {
    expect(
      DutyColorPalette.colorFor('I\u0307ZI\u0307NLI\u0307', isDark: false),
      equals(DutyColorPalette.colorFor('İZİNLİ', isDark: false)),
    );
    expect(
      DutyColorPalette.colorFor('METI\u0307', isDark: true),
      equals(DutyColorPalette.colorFor('METİ', isDark: true)),
    );
  });
}

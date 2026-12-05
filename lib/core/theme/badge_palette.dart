import 'dart:ui';

class BadgePalette {
  const BadgePalette(this.lightBackground, this.darkBackground, this.lightText, this.darkText);
  final Color lightBackground, darkBackground, lightText, darkText;
  static const green = BadgePalette(Color(0xFFE6F6EC), Color(0xFF173A30), Color(0xFF1B6A44), Color(0xFF89DBB1));
  static const blue = BadgePalette(Color(0xFFE3F2FD), Color(0xFF173047), Color(0xFF1565C0), Color(0xFF81C9FA));
  static const red = BadgePalette(Color(0xFFFFEBEE), Color(0xFF3E1C1C), Color(0xFFC62828), Color(0xFFEF9A9A));
  static const sky = BadgePalette(Color(0xFFE3F2FD), Color(0xFF15283B), Color(0xFF1565C0), Color(0xFF90CAF9));
  static const orange = BadgePalette(Color(0xFFFFF3E0), Color(0xFF3E2723), Color(0xFFE65100), Color(0xFFFFB74D));
  static const neutral = BadgePalette(Color(0xFFECEFF1), Color(0xFF263238), Color(0xFF37474F), Color(0xFFECEFF1));
  static const duty = BadgePalette(Color(0xFFE8F5E9), Color(0xFF1B3820), Color(0xFF2E7D32), Color(0xFFA5D6A7));
  static const amber = BadgePalette(Color(0xFFFFF8E1), Color(0xFF3E3215), Color(0xFFE65100), Color(0xFFFFD54F));
  static const purple = BadgePalette(Color(0xFFEDE7F6), Color(0xFF2C1A3E), Color(0xFF6A1B9A), Color(0xFFCE93D8));
}

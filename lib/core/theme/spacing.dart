/// Uygulama genelinde tutarlı boşluk skalası (4pt grid tabanlı).
class AppSpacing {
  AppSpacing._();

  // Temel skala
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  // Bileşen-özel sabitler
  static const double cardPadding = 16.0;
  static const double cardRadius = 14.0;
  static const double cardGap = 10.0;
  static const double iconTextGap = 8.0;

  // Sayfa ve erişilebilirlik ölçüleri
  static const double compactPagePadding = 12.0;
  static const double pagePadding = 16.0;
  static const double widePagePadding = 24.0;
  static const double readableContentWidth = 860.0;
}

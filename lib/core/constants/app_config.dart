class AppConfig {
  AppConfig._();

  // Processing
  static const Duration processingTimeout = Duration(minutes: 3);
  static const int maxImageSizeMB = 20;
  static const int maxPdfSizeMB = 50;
  static const int maxPdfPages = 100;

  // UI
  static const double cardBorderRadius = 16.0;
  static const double pagePadding = 20.0;
  static const double widgetBorderRadius = 12.0;
}

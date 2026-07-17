class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Lingua';
  static const String appTagline = 'Offline Text Translation';
  static const String appSubtitle = 'Nepali, Sinhala & Marathi \u2192 English';

  // Languages
  static const String nepali = 'nepali';
  static const String sinhala = 'srilanka';
  static const String marathi = 'marathi';
  static const String english = 'english';

  // Onboarding
  static const String onboardingTitle1 = 'Capture Text';
  static const String onboardingDesc1 = 'Take a photo of printed Nepali, Sinhala or Marathi text, or upload a scanned PDF document.';
  static const String onboardingTitle2 = 'AI Translation';
  static const String onboardingDesc2 = 'On-device AI models extract and translate text — entirely offline, no internet needed.';
  static const String onboardingTitle3 = 'Save & Export';
  static const String onboardingDesc3 = 'Keep a history of all translations. Copy, share, or export results anytime.';
  static const String getStarted = 'Get Started';

  // Home
  static const String cameraScan = 'Camera Scan';
  static const String cameraScanDesc = 'Take a photo of printed text';
  static const String uploadImage = 'Upload Image';
  static const String uploadImageDesc = 'JPG, PNG, WEBP from gallery';
  static const String uploadPdf = 'Upload PDF';
  static const String uploadPdfDesc = 'Multi-page scanned documents';
  static const String recentHistory = 'Recent Translations';
  static const String viewAll = 'View All';

  // Processing
  static const String uploading = 'Processing Document';
  static const String enhancing = 'Enhancing Image';
  static const String extracting = 'Extracting Text';
  static const String translating = 'Translating to English';
  static const String processingPdf = 'Processing PDF';
  static const String processingPdfDesc = 'On-device AI is translating pages...';
  static const String multiPageProcessing = 'Processing multi-page document...';
  static const String saving = 'Saving Result';
  static const String complete = 'Translation Complete';
  static const String failed = 'Processing Failed';

  // Result
  static const String originalText = 'Original Text';
  static const String translatedText = 'Translated Text';
  static const String copied = 'Copied to clipboard';
  static const String shareSubject = 'LinguaBridge Translation';
  static const String saved = 'Saved';

  // History
  static const String history = 'History';
  static const String noHistory = 'No translations yet';
  static const String noHistoryDesc = 'Your translation history will appear here';
  static const String deleteConfirm = 'Delete this translation?';
  static const String localStorageInfo = 'History is stored securely on this device and is not synced across devices.';

  // Settings
  static const String settings = 'Settings';
  static const String defaultLanguage = 'Default Language';
  static const String about = 'About';

  // Errors
  static const String connectionError = 'Processing failed';
  static const String connectionErrorDesc = 'Something went wrong during on-device processing.';
  static const String retry = 'Retry';
  static const String genericError = 'Something went wrong';
}

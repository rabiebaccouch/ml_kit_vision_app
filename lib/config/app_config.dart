class AppConfig {
  static const String appName = 'ML Kit Vision';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Text Recognition and Selfie Segmentation powered by ML Kit';
  
  // Supported Locales
  static const List<String> supportedLanguages = ['en', 'fr', 'ar'];
  static const Map<String, String> languageNames = {
    'en': 'English',
    'fr': 'Français',
    'ar': 'العربية',
  };
  
  // Default settings
  static const bool defaultDarkMode = false;
  static const String defaultLocale = 'en';
  static const bool defaultSoundEnabled = true;
  static const bool defaultVibrationEnabled = true;
  static const bool defaultNotificationsEnabled = true;
  
  // ML Kit Configuration
  static const int textRecognitionMaxResults = 100;
  static const double selfieSegmentationConfidenceThreshold = 0.5;
  
  // Image constraints
  static const int maxImageWidth = 1920;
  static const int maxImageHeight = 1920;
  static const int maxImageSizeMB = 50;
  
  // Storage keys
  static const String prefixHistoryKey = 'ml_kit_history_';
  static const String darkModeKey = 'darkMode';
  static const String localeKey = 'locale';
  static const String soundEnabledKey = 'soundEnabled';
  static const String vibrationEnabledKey = 'vibrationEnabled';
  static const String notificationsEnabledKey = 'notificationsEnabled';
  
  // Sound assets
  static const String successSoundAsset = 'assets/sounds/success.mp3';
  static const String errorSoundAsset = 'assets/sounds/error.mp3';
  static const String cameraSoundAsset = 'assets/sounds/camera_click.mp3';
}

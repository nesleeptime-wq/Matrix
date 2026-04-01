abstract final class AppConstants {
  static const String appName = 'Nexus';
  static const String appTagline = 'Премиальный Matrix мессенджер';
  static const String defaultHomeserver = 'https://matrix.org';

  static const Duration syncTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration typingTimeout = Duration(seconds: 4);
  static const Duration debounceSearch = Duration(milliseconds: 400);

  static const int maxMessageLength = 10000;
  static const int maxFileSize = 50 * 1024 * 1024; // 50 MB
  static const int messagePageSize = 50;
  static const int roomListPageSize = 30;
  static const int avatarCacheSize = 200;
  static const int thumbnailSize = 256;

  static const String clientName = 'Nexus Matrix Client';
  static const String storeKey = 'nexus_store';
  static const String themeKey = 'nexus_theme';
  static const String localeKey = 'nexus_locale';
  static const String onboardingKey = 'nexus_onboarding_done';
}

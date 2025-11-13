import 'dart:io';

/// AdMob Helper
///
/// Contains ad unit IDs for different ad types and platforms.
/// Using test ad IDs for development.
class AdHelper {
  // App Open Ad IDs
  static String get appOpenAdUnitId {
    if (Platform.isAndroid) {
      // Test Ad ID for Android
      return 'ca-app-pub-3940256099942544/9257395921';
    } else if (Platform.isIOS) {
      // Test Ad ID for iOS
      return 'ca-app-pub-3940256099942544/5575463023';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Banner Ad IDs (for future use)
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Interstitial Ad IDs (for future use)
  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Rewarded Ad IDs (for future use)
  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  /// TODO: Replace with your actual AdMob App IDs when ready for production
  /// Android: Get from https://apps.admob.com/
  /// iOS: Get from https://apps.admob.com/
  ///
  /// Production Ad Unit IDs:
  /// static String get appOpenAdUnitId {
  ///   if (Platform.isAndroid) {
  ///     return 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';
  ///   } else if (Platform.isIOS) {
  ///     return 'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';
  ///   }
  /// }
}

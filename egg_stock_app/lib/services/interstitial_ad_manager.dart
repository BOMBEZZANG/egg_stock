import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ad_helper.dart';

/// Manages interstitial ads for detail page navigation
///
/// Shows interstitial ads every 5th time a user opens a detail page
/// (i.e., on the 5th, 10th, 15th click, etc.)
class InterstitialAdManager {
  static final InterstitialAdManager _instance =
      InterstitialAdManager._internal();

  factory InterstitialAdManager() => _instance;

  InterstitialAdManager._internal();

  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;
  static const String _clickCountKey = 'detail_page_click_count';
  static const int _adFrequency = 5; // Show ad every 5 clicks

  /// Initialize and load an interstitial ad
  void loadAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;

          // Set up full screen content callback
          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              print('Interstitial ad showed full screen content');
            },
            onAdDismissedFullScreenContent: (ad) {
              print('Interstitial ad dismissed');
              ad.dispose();
              _isAdLoaded = false;
              // Preload next ad
              loadAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              print('Interstitial ad failed to show: $error');
              ad.dispose();
              _isAdLoaded = false;
              // Preload next ad
              loadAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          print('Interstitial ad failed to load: $error');
          _isAdLoaded = false;
          // Retry loading after a delay
          Future.delayed(const Duration(seconds: 60), () {
            loadAd();
          });
        },
      ),
    );
  }

  /// Check if we should show an ad and increment counter
  ///
  /// Returns true if an ad should be shown (every 5th click)
  Future<bool> shouldShowAd() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_clickCountKey) ?? 0;
    final newCount = currentCount + 1;

    // Save the new count
    await prefs.setInt(_clickCountKey, newCount);

    // Show ad every 5th click (5, 10, 15, 20, etc.)
    return newCount % _adFrequency == 0;
  }

  /// Show the interstitial ad if loaded
  ///
  /// Returns true if ad was shown, false otherwise
  Future<bool> showAdIfAvailable() async {
    if (_isAdLoaded && _interstitialAd != null) {
      await _interstitialAd!.show();
      return true;
    } else {
      print('Interstitial ad not ready yet');
      // Try to load an ad for next time
      if (!_isAdLoaded) {
        loadAd();
      }
      return false;
    }
  }

  /// Handle detail page navigation with ad logic
  ///
  /// Shows ad every 5th click, then executes the navigation callback
  Future<void> handleDetailPageClick(Function() onNavigate) async {
    final shouldShow = await shouldShowAd();

    if (shouldShow) {
      // Show ad first, then navigate
      final adShown = await showAdIfAvailable();
      if (adShown) {
        // Wait a bit for ad to show before navigating
        await Future.delayed(const Duration(milliseconds: 500));
      }
      onNavigate();
    } else {
      // Navigate directly without ad
      onNavigate();
    }
  }

  /// Dispose of the current ad
  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isAdLoaded = false;
  }

  /// Reset the click counter (useful for testing)
  Future<void> resetClickCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clickCountKey);
  }

  /// Get current click count (useful for debugging)
  Future<int> getCurrentClickCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_clickCountKey) ?? 0;
  }
}

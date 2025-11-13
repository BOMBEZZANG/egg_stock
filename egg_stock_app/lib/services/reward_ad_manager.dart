import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_helper.dart';

/// Manages rewarded ads for filter application
///
/// Shows rewarded ads when user wants to apply filters.
/// If ad is not available, the filter is still applied without watching.
class RewardAdManager {
  static final RewardAdManager _instance = RewardAdManager._internal();

  factory RewardAdManager() => _instance;

  RewardAdManager._internal();

  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;
  bool _rewardEarned = false;
  Function()? _onRewardCallback;

  /// Initialize and load a rewarded ad
  void loadAd() {
    RewardedAd.load(
      adUnitId: AdHelper.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isAdLoaded = true;
          print('Rewarded ad loaded successfully');
        },
        onAdFailedToLoad: (error) {
          print('Rewarded ad failed to load: $error');
          _isAdLoaded = false;
          // Retry loading after a delay
          Future.delayed(const Duration(seconds: 60), () {
            loadAd();
          });
        },
      ),
    );
  }

  /// Show the rewarded ad and execute callback on reward earned
  ///
  /// Returns true if ad was shown, false if ad is not available
  /// If ad is not available, the onReward callback is still executed
  Future<bool> showAdWithReward({
    required Function() onReward,
    required Function() onAdNotAvailable,
  }) async {
    if (_isAdLoaded && _rewardedAd != null) {
      // Reset reward state
      _rewardEarned = false;
      _onRewardCallback = onReward;

      // Set up full screen content callbacks
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          print('Rewarded ad showed full screen content');
        },
        onAdDismissedFullScreenContent: (ad) {
          print('Rewarded ad dismissed. Reward earned: $_rewardEarned');
          ad.dispose();
          _isAdLoaded = false;

          // Execute callback if reward was earned
          if (_rewardEarned && _onRewardCallback != null) {
            _onRewardCallback!();
          }

          // Clean up
          _onRewardCallback = null;
          _rewardEarned = false;

          // Preload next ad
          loadAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          print('Rewarded ad failed to show: $error');
          ad.dispose();
          _isAdLoaded = false;

          // Clean up
          _onRewardCallback = null;
          _rewardEarned = false;

          // Preload next ad
          loadAd();
        },
      );

      // Show the ad
      await _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          print('User earned reward: ${reward.amount} ${reward.type}');
          _rewardEarned = true;
        },
      );

      return true;
    } else {
      print('Rewarded ad not available, applying filter without ad');
      // Ad not available, execute the "not available" callback
      onAdNotAvailable();

      // Try to load an ad for next time
      if (!_isAdLoaded) {
        loadAd();
      }

      return false;
    }
  }

  /// Check if ad is currently loaded and ready to show
  bool isAdReady() {
    return _isAdLoaded && _rewardedAd != null;
  }

  /// Dispose of the current ad
  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isAdLoaded = false;
  }
}

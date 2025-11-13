import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../services/ad_helper.dart';
import '../../utils/constants.dart';
import '../home/home_screen.dart';

/// Splash Screen with App Open Ad
///
/// Shows splash logo, loading message, then displays an app open ad
/// before navigating to the home screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  AppOpenAd? _appOpenAd;
  bool _isAdLoaded = false;
  bool _isAdShown = false;

  @override
  void initState() {
    super.initState();
    _loadAppOpenAd();
  }

  /// Load App Open Ad
  void _loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: AdHelper.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          setState(() {
            _isAdLoaded = true;
          });
          _showAdAndNavigate();
        },
        onAdFailedToLoad: (error) {
          print('AppOpenAd failed to load: $error');
          // If ad fails to load, navigate directly to home
          _navigateToHome();
        },
      ),
    );
  }

  /// Show ad and then navigate to home
  void _showAdAndNavigate() {
    if (_appOpenAd != null && !_isAdShown) {
      _isAdShown = true;

      _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          print('AppOpenAd showed full screen content');
        },
        onAdDismissedFullScreenContent: (ad) {
          print('AppOpenAd dismissed');
          ad.dispose();
          _navigateToHome();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          print('AppOpenAd failed to show: $error');
          ad.dispose();
          _navigateToHome();
        },
      );

      _appOpenAd!.show();
    }
  }

  /// Navigate to home screen
  void _navigateToHome() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _appOpenAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/splash_logo.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
            SizedBox(height: AppConstants.paddingXLarge),

            // App Name
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 28,
                fontWeight: AppConstants.fontWeightBold,
                color: AppConstants.rsScoreGood,
              ),
            ),
            SizedBox(height: AppConstants.paddingSmall),

            // Subtitle
            const Text(
              'RS Screener',
              style: TextStyle(
                fontSize: 16,
                color: AppConstants.textSecondary,
              ),
            ),
            SizedBox(height: AppConstants.paddingXLarge * 2),

            // Loading Indicator
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConstants.rsScoreGood,
                ),
              ),
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Loading Message
            const Text(
              '데이터를 로딩 중 입니다.\n잠시만 기다려 주세요',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

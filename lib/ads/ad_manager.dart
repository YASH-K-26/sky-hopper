import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../utils/constants.dart';



class AdManager {

  static BannerAd? bannerAd;

  static InterstitialAd? interstitialAd;

  static RewardedAd? rewardedAd;

  static bool _isInitialized = false;

  static int _gameCount = 0;



  static Future<void> initialize() async {

    try {

      await MobileAds.instance.initialize();

      _isInitialized = true;

      _loadBannerAd();

      _loadInterstitialAd();

      _loadRewardedAd();

    } catch (e) {

      // Ads failed to initialize, app continues without ads

      _isInitialized = false;

    }

  }



  static void _loadBannerAd() {

    if (!_isInitialized) return;



    bannerAd = BannerAd(

      adUnitId: GameConstants.bannerAdUnitId,

      size: AdSize.banner,

      request: const AdRequest(),

      listener: BannerAdListener(

        onAdLoaded: (ad) {

          bannerAd = ad as BannerAd;

        },

        onAdFailedToLoad: (ad, error) {

          ad.dispose();

          bannerAd = null;

          // Retry after delay

          Future.delayed(const Duration(seconds: 30), _loadBannerAd);

        },

      ),

    );

    bannerAd!.load();

  }



  static void _loadInterstitialAd() {

    if (!_isInitialized) return;



    InterstitialAd.load(

      adUnitId: GameConstants.interstitialAdUnitId,

      request: const AdRequest(),

      adLoadCallback: InterstitialAdLoadCallback(

        onAdLoaded: (ad) {

          interstitialAd = ad;

          ad.fullScreenContentCallback = FullScreenContentCallback(

            onAdDismissedFullScreenContent: (ad) {

              ad.dispose();

              _loadInterstitialAd();

            },

            onAdFailedToShowFullScreenContent: (ad, error) {

              ad.dispose();

              _loadInterstitialAd();

            },

          );

        },

        onAdFailedToLoad: (error) {

          interstitialAd = null;

          Future.delayed(const Duration(seconds: 30), _loadInterstitialAd);

        },

      ),

    );

  }



  static void _loadRewardedAd() {

    if (!_isInitialized) return;



    RewardedAd.load(

      adUnitId: GameConstants.rewardedAdUnitId,

      request: const AdRequest(),

      rewardedAdLoadCallback: RewardedAdLoadCallback(

        onAdLoaded: (ad) {

          rewardedAd = ad;

          ad.fullScreenContentCallback = FullScreenContentCallback(

            onAdDismissedFullScreenContent: (ad) {

              ad.dispose();

              _loadRewardedAd();

            },

            onAdFailedToShowFullScreenContent: (ad, error) {

              ad.dispose();

              _loadRewardedAd();

            },

          );

        },

        onAdFailedToLoad: (error) {

          rewardedAd = null;

          Future.delayed(const Duration(seconds: 30), _loadRewardedAd);

        },

      ),

    );

  }



  static void onGameOver() {

    _gameCount++;

    // Show interstitial every 3 games

    if (_gameCount % 3 == 0) {

      showInterstitialAd();

    }

  }



  static void showInterstitialAd() {

    if (interstitialAd != null) {

      interstitialAd!.show();

      interstitialAd = null;

    }

  }



  static void showRewardedAd({required Function(int) onReward}) {

    if (rewardedAd != null) {

      rewardedAd!.show(

        onUserEarnedReward: (ad, reward) {

          onReward(reward.amount.toInt());

        },

      );

      rewardedAd = null;

    }

  }



  static bool get hasRewardedAd => rewardedAd != null;

  static bool get hasBannerAd => bannerAd != null;



  static void dispose() {

    bannerAd?.dispose();

    interstitialAd?.dispose();

    rewardedAd?.dispose();

  }

}
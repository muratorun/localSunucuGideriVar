import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/environment_config.dart';

class AdsService {
  AdsService._();

  static final AdsService instance = AdsService._();

  Future<
    void
  >
  initialize() async {
    await MobileAds.instance.initialize();
  }

  BannerAd createBannerAd({
    required AdSize size,
  }) {
    return BannerAd(
      adUnitId: EnvironmentConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: const BannerAdListener(),
    )..load();
  }

  Future<
    InterstitialAd?
  >
  loadInterstitial() async {
    InterstitialAd? ad;
    await InterstitialAd.load(
      adUnitId: EnvironmentConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded:
            (
              loadedAd,
            ) => ad = loadedAd,
        onAdFailedToLoad:
            (
              _,
            ) => ad = null,
      ),
    );
    return ad;
  }

  Future<
    RewardedAd?
  >
  loadRewarded() async {
    RewardedAd? ad;
    await RewardedAd.load(
      adUnitId: EnvironmentConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded:
            (
              loadedAd,
            ) => ad = loadedAd,
        onAdFailedToLoad:
            (
              _,
            ) => ad = null,
      ),
    );
    return ad;
  }
}

import 'dart:io';

import 'package:flutter/foundation.dart';

class EnvironmentConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const admobAppIdAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const admobAppIdIos = 'ca-app-pub-3940256099942544~1458002511';

  static const _bannerAdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const _bannerAdIos = 'ca-app-pub-3940256099942544/2934735716';
  static const _interstitialAdAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const _interstitialAdIos = 'ca-app-pub-3940256099942544/4411468910';
  static const _rewardedAdAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const _rewardedAdIos = 'ca-app-pub-3940256099942544/1712485313';

  static String get bannerAdUnitId {
    if (kIsWeb) {
      return _bannerAdAndroid;
    }
    if (Platform.isIOS) {
      return _bannerAdIos;
    }
    return _bannerAdAndroid;
  }

  static String get interstitialAdUnitId {
    if (kIsWeb) {
      return _interstitialAdAndroid;
    }
    if (Platform.isIOS) {
      return _interstitialAdIos;
    }
    return _interstitialAdAndroid;
  }

  static String get rewardedAdUnitId {
    if (kIsWeb) {
      return _rewardedAdAndroid;
    }
    if (Platform.isIOS) {
      return _rewardedAdIos;
    }
    return _rewardedAdAndroid;
  }
}

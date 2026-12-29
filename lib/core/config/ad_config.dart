import 'package:flutter/foundation.dart';

/// Configurazione centralizzata degli Ad Unit ID di Google AdMob.
class AdConfig {
  AdConfig._();

  // ID ufficiali di test Google AdMob
  static const String _androidTestBannerId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _iosTestBannerId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _androidTestInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _iosTestInterstitialId =
      'ca-app-pub-3940256099942544/4411468910';

  // In release, passa i veri ID tramite --dart-define:
  // --dart-define=ADMOB_ANDROID_BANNER_ID=ca-app-pub-...
  // --dart-define=ADMOB_IOS_BANNER_ID=ca-app-pub-...
  // --dart-define=ADMOB_ANDROID_INTERSTITIAL_ID=ca-app-pub-...
  // --dart-define=ADMOB_IOS_INTERSTITIAL_ID=ca-app-pub-...
  static const String _androidReleaseBannerId = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_ID',
    defaultValue: _androidTestBannerId,
  );
  static const String _iosReleaseBannerId = String.fromEnvironment(
    'ADMOB_IOS_BANNER_ID',
    defaultValue: _iosTestBannerId,
  );
  static const String _androidReleaseInterstitialId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
    defaultValue: _androidTestInterstitialId,
  );
  static const String _iosReleaseInterstitialId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
    defaultValue: _iosTestInterstitialId,
  );

  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String? get bannerAdUnitId {
    if (!isSupportedPlatform) return null;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return kDebugMode ? _iosTestBannerId : _iosReleaseBannerId;
    }
    return kDebugMode ? _androidTestBannerId : _androidReleaseBannerId;
  }

  static String? get interstitialAdUnitId {
    if (!isSupportedPlatform) return null;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return kDebugMode ? _iosTestInterstitialId : _iosReleaseInterstitialId;
    }
    return kDebugMode
        ? _androidTestInterstitialId
        : _androidReleaseInterstitialId;
  }
}

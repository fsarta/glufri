import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Configurazione centralizzata degli identificatori pubblicitari (AdMob).
///
/// In debug (o quando non viene fornito alcun ID via `--dart-define`) vengono
/// usati gli ID di test ufficiali di Google, così da non violare le policy
/// AdMob durante lo sviluppo. In release si passano gli ID reali:
///
/// ```
/// flutter build appbundle \
///   --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-XXXX/YYYY \
///   --dart-define=ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-XXXX/ZZZZ \
///   --dart-define=ADMOB_BANNER_IOS=ca-app-pub-XXXX/AAAA \
///   --dart-define=ADMOB_INTERSTITIAL_IOS=ca-app-pub-XXXX/BBBB
/// ```
class AdConfig {
  AdConfig._();

  // --- ID di test ufficiali Google (sicuri da usare in sviluppo) ---
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';

  // --- ID reali forniti a build time (vuoti di default) ---
  static const String _bannerAndroid =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String _bannerIos =
      String.fromEnvironment('ADMOB_BANNER_IOS');
  static const String _interstitialAndroid =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID');
  static const String _interstitialIos =
      String.fromEnvironment('ADMOB_INTERSTITIAL_IOS');

  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  /// Ad unit id per il banner, in base a piattaforma e ambiente.
  static String get bannerAdUnitId {
    if (_isAndroid) {
      return _bannerAndroid.isNotEmpty ? _bannerAndroid : _testBannerAndroid;
    }
    return _bannerIos.isNotEmpty ? _bannerIos : _testBannerIos;
  }

  /// Ad unit id per l'interstitial, in base a piattaforma e ambiente.
  static String get interstitialAdUnitId {
    if (_isAndroid) {
      return _interstitialAndroid.isNotEmpty
          ? _interstitialAndroid
          : _testInterstitialAndroid;
    }
    return _interstitialIos.isNotEmpty
        ? _interstitialIos
        : _testInterstitialIos;
  }
}

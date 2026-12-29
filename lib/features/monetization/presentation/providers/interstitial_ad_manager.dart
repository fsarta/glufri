// lib/features/monetization/presentation/providers/interstitial_ad_manager.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/ad_config.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class InterstitialAdManager {
  InterstitialAd? _interstitialAd;
  int _saveCounter = 0;
  final int _adFrequency = 3;
  bool _isLoading = false;

  /// Carica un nuovo annuncio in memoria.
  void loadAd() {
    final adUnitId = AdConfig.interstitialAdUnitId;
    if (adUnitId == null || _interstitialAd != null || _isLoading) {
      return;
    }

    _isLoading = true;
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _interstitialAd = ad;
          debugPrint('[Ads] Interstitial caricato.');
        },
        onAdFailedToLoad: (LoadAdError error) {
          _isLoading = false;
          _interstitialAd = null;
          debugPrint('[Ads] InterstitialAd failed to load: $error');
        },
      ),
    );
  }

  /// Mostra l'annuncio se è pronto e se la frequenza è raggiunta.
  void showAdIfAvailable({VoidCallback? onAdDismissed}) {
    if (!AdConfig.isSupportedPlatform) {
      onAdDismissed?.call();
      return;
    }

    _saveCounter++;

    if (_interstitialAd != null && _saveCounter % _adFrequency == 0) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          loadAd();
          onAdDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          loadAd();
          onAdDismissed?.call();
        },
      );
      _interstitialAd!.show();
    } else {
      if (_interstitialAd == null) {
        loadAd();
      }
      onAdDismissed?.call();
    }
  }

  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
}

final interstitialAdManagerProvider = Provider<InterstitialAdManager>((ref) {
  final manager = InterstitialAdManager();
  ref.onDispose(manager.dispose);
  return manager;
});

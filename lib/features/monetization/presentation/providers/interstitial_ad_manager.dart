// lib/features/monetization/presentation/providers/interstitial_ad_manager.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/ad_config.dart';
import 'package:glufri/features/monetization/domain/freemium_limits.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InterstitialAdManager {
  static const _saveCountKey = 'ad_interstitial_save_count';

  InterstitialAd? _interstitialAd;
  int _saveCounter = 0;
  bool _counterLoaded = false;
  DateTime? _lastShownAt;
  bool _isLoading = false;

  Future<void> _ensureCounterLoaded() async {
    if (_counterLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _saveCounter = prefs.getInt(_saveCountKey) ?? 0;
    } catch (_) {
      // Ignora errori di lettura SharedPreferences.
    }
    _counterLoaded = true;
  }

  Future<void> _persistCounter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_saveCountKey, _saveCounter);
    } catch (_) {
      // Ignora errori di scrittura SharedPreferences.
    }
  }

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

  /// Mostra l'annuncio se pronto, ogni 3 spese salvate (mai sul 1°/2° salvataggio)
  /// e rispettando il cooldown minimo di 90 secondi.
  Future<void> showAdIfAvailable({VoidCallback? onAdDismissed}) async {
    if (!AdConfig.isSupportedPlatform) {
      onAdDismissed?.call();
      return;
    }

    await _ensureCounterLoaded();
    _saveCounter++;
    await _persistCounter();

    final now = DateTime.now();
    final canShow = shouldShowInterstitial(
      saveCount: _saveCounter,
      lastShownAt: _lastShownAt,
      now: now,
    );

    if (_interstitialAd != null && canShow) {
      _lastShownAt = now;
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

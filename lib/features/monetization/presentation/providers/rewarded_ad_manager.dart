import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/ad_config.dart';
import 'package:glufri/features/monetization/domain/freemium_limits.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestisce il caricamento e la visualizzazione degli annunci con premio (Rewarded).
class RewardedAdManager {
  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  bool get isAdReady => _rewardedAd != null;

  void loadAd() {
    final adUnitId = AdConfig.rewardedAdUnitId;
    if (adUnitId == null || _rewardedAd != null || _isLoading) {
      return;
    }

    _isLoading = true;
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _rewardedAd = ad;
          debugPrint('[Ads] RewardedAd caricato.');
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          _rewardedAd = null;
          debugPrint('[Ads] RewardedAd failed to load: $error');
        },
      ),
    );
  }

  /// Mostra l'annuncio se disponibile e restituisce `true` solo se l'utente
  /// completa la visione ottenendo il premio.
  Future<bool> showAdIfAvailable() async {
    if (!AdConfig.isSupportedPlatform) return false;

    final ad = _rewardedAd;
    if (ad == null) {
      loadAd();
      return false;
    }

    final completer = Completer<bool>();
    bool earnedReward = false;
    _rewardedAd = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        loadAd();
        if (!completer.isCompleted) {
          completer.complete(earnedReward);
        }
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        failedAd.dispose();
        loadAd();
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
    );

    try {
      await ad.show(
        onUserEarnedReward: (adWithoutView, reward) {
          earnedReward = true;
        },
      );
    } catch (_) {
      ad.dispose();
      loadAd();
      if (!completer.isCompleted) {
        completer.complete(false);
      }
    }

    return completer.future;
  }

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}

final rewardedAdManagerProvider = Provider<RewardedAdManager>((ref) {
  final manager = RewardedAdManager();
  ref.onDispose(manager.dispose);
  return manager;
});

/// Stato degli sblocchi temporanei ottenuti guardando un video Rewarded.
class TemporaryUnlockState {
  final DateTime? priceHistoryUntil;

  const TemporaryUnlockState({this.priceHistoryUntil});

  bool isPriceHistoryActiveAt(DateTime now) {
    final until = priceHistoryUntil;
    if (until == null) return false;
    return now.isBefore(until);
  }

  Duration? remainingPriceHistoryAt(DateTime now) {
    final until = priceHistoryUntil;
    if (until == null || !now.isBefore(until)) return null;
    return until.difference(now);
  }
}

class TemporaryUnlockNotifier extends StateNotifier<TemporaryUnlockState> {
  static const _priceHistoryUntilKey = 'temp_unlock_price_history_until_ms';

  TemporaryUnlockNotifier() : super(const TemporaryUnlockState()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = prefs.getInt(_priceHistoryUntilKey);
      if (ms != null && mounted) {
        state = TemporaryUnlockState(
          priceHistoryUntil: DateTime.fromMillisecondsSinceEpoch(ms),
        );
      }
    } catch (_) {
      // Ignora errori di lettura SharedPreferences.
    }
  }

  Future<void> grantPriceHistory24h({DateTime? now}) async {
    final until = (now ?? DateTime.now()).add(kRewardedPriceHistoryDuration);
    state = TemporaryUnlockState(priceHistoryUntil: until);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_priceHistoryUntilKey, until.millisecondsSinceEpoch);
    } catch (_) {
      // Ignora errori di scrittura SharedPreferences.
    }
  }
}

final temporaryUnlockProvider =
    StateNotifierProvider<TemporaryUnlockNotifier, TemporaryUnlockState>((ref) {
      return TemporaryUnlockNotifier();
    });

/// Vero se l'utente è Pro oppure ha sbloccato Cronologia Prezzi / Dettagli OFF
/// tramite video Rewarded nelle ultime 24 ore.
final canUsePriceHistoryProvider = Provider<bool>((ref) {
  if (ref.watch(isProUserProvider)) return true;
  final unlock = ref.watch(temporaryUnlockProvider);
  return unlock.isPriceHistoryActiveAt(DateTime.now());
});

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/ad_config.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Gestisce il consenso GDPR tramite Google User Messaging Platform (UMP)
/// e l'inizializzazione sicura di Google Mobile Ads.
class ConsentService {
  static bool _adsInitialized = false;

  /// Richiede l'aggiornamento del consenso UMP, mostra il modulo se richiesto
  /// (es. utenti SEE/UK) e inizializza MobileAds solo quando consentito.
  Future<void> gatherConsentAndInitializeAds() async {
    if (!AdConfig.isSupportedPlatform) return;

    try {
      await _updateConsentInfoWithTimeout();
    } catch (e) {
      debugPrint('[Consent] Aggiornamento consenso UMP saltato/fallito: $e');
    }

    await _initializeMobileAdsIfAllowed();
  }

  Future<void> _updateConsentInfoWithTimeout() async {
    final completer = Completer<void>();

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
            if (formError != null) {
              debugPrint(
                '[Consent] Errore modulo consenso: ${formError.message}',
              );
            }
            if (!completer.isCompleted) completer.complete();
          });
        } catch (e) {
          if (!completer.isCompleted) completer.completeError(e);
        }
      },
      (FormError error) {
        debugPrint('[Consent] Errore info consenso: ${error.message}');
        if (!completer.isCompleted) completer.complete();
      },
    );

    await completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {
        debugPrint('[Consent] Timeout aggiornamento consenso UMP (offline?).');
      },
    );
  }

  Future<void> _initializeMobileAdsIfAllowed() async {
    if (_adsInitialized || !AdConfig.isSupportedPlatform) return;
    try {
      final canRequest = await ConsentInformation.instance.canRequestAds();
      if (!canRequest) {
        debugPrint('[Consent] Consenso non ancora acquisito per gli annunci.');
        return;
      }
      await MobileAds.instance.initialize();
      _adsInitialized = true;
    } catch (e) {
      debugPrint('[Consent] Errore inizializzazione MobileAds: $e');
    }
  }

  /// Verifica se mostrare la voce "Preferenze privacy annunci" (richiesta in SEE/UK).
  Future<bool> isPrivacyOptionsRequired() async {
    if (!AdConfig.isSupportedPlatform) return false;
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (e) {
      debugPrint('[Consent] Errore controllo privacy options: $e');
      return false;
    }
  }

  /// Apre il modulo Google UMP per modificare le scelte sulla privacy degli annunci.
  /// Restituisce `null` se completato correttamente, oppure un codice/messaggio d'errore.
  Future<String?> showPrivacyOptionsForm() async {
    if (!AdConfig.isSupportedPlatform) return 'unsupported';

    var required = await isPrivacyOptionsRequired();
    if (!required) {
      try {
        await _updateConsentInfoWithTimeout();
        required = await isPrivacyOptionsRequired();
      } catch (e) {
        return e.toString();
      }
    }

    if (!required) return 'not_required';

    final completer = Completer<String?>();
    try {
      await ConsentForm.showPrivacyOptionsForm((formError) {
        if (!completer.isCompleted) {
          completer.complete(formError?.message);
        }
      });
    } catch (e) {
      if (!completer.isCompleted) completer.complete(e.toString());
    }

    final result = await completer.future;
    if (result == null) {
      await _initializeMobileAdsIfAllowed();
    }
    return result;
  }
}

final consentServiceProvider = Provider<ConsentService>((ref) {
  return ConsentService();
});

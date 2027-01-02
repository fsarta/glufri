/// Regole e soglie centralizzate del modello ibrido Free + Rewarded + Pro.
const int kFreeMaxShoppingLists = 1;
const int kFreeMaxFavorites = 15;
const Duration kRewardedPriceHistoryDuration = Duration(hours: 24);
const int kDefaultInterstitialFrequency = 3;
const Duration kDefaultInterstitialCooldown = Duration(seconds: 90);

/// Verifica se l'utente può creare un'altra lista della spesa.
bool canCreateMoreLists({required bool isPro, required int currentCount}) {
  if (isPro) return true;
  return currentCount < kFreeMaxShoppingLists;
}

/// Verifica se l'utente può salvare un altro prodotto nei preferiti.
bool canAddMoreFavorites({required bool isPro, required int currentCount}) {
  if (isPro) return true;
  return currentCount < kFreeMaxFavorites;
}

/// Verifica se mostrare un interstitial dopo il salvataggio della spesa:
/// mai sulle prime spese del nuovo utente, massimo 1 ogni [frequency] salvataggi
/// e rispettando un cooldown minimo di [minCooldown].
bool shouldShowInterstitial({
  required int saveCount,
  int frequency = kDefaultInterstitialFrequency,
  required DateTime? lastShownAt,
  required DateTime now,
  Duration minCooldown = kDefaultInterstitialCooldown,
}) {
  if (saveCount <= 0 || frequency <= 0) return false;
  if (saveCount % frequency != 0) return false;
  if (lastShownAt != null && now.difference(lastShownAt) < minCooldown) {
    return false;
  }
  return true;
}

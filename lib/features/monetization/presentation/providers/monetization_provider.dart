import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/utils/debug_overrides.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kYearlySubscriptionId = 'glufri_pro_yearly';
const String kLifetimeProductId = 'glufri_pro_lifetime';
const Set<String> _kAllProProductIds = {
  kYearlySubscriptionId,
  kLifetimeProductId,
};
const String _proCacheKey = 'cached_is_pro';

enum ProPlanType { yearly, lifetime }

class MonetizationState {
  final bool isPro;
  final bool isProStatusLoading;
  final bool isPurchasing;
  final String? errorMessage;
  final ProductDetails? yearlyProduct;
  final ProductDetails? lifetimeProduct;

  const MonetizationState({
    this.isPro = false,
    this.isProStatusLoading = true,
    this.isPurchasing = false,
    this.errorMessage,
    this.yearlyProduct,
    this.lifetimeProduct,
  });

  MonetizationState copyWith({
    bool? isPro,
    bool? isProStatusLoading,
    bool? isPurchasing,
    String? errorMessage,
    bool clearError = false,
    ProductDetails? yearlyProduct,
    ProductDetails? lifetimeProduct,
  }) {
    return MonetizationState(
      isPro: isPro ?? this.isPro,
      isProStatusLoading: isProStatusLoading ?? this.isProStatusLoading,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      yearlyProduct: yearlyProduct ?? this.yearlyProduct,
      lifetimeProduct: lifetimeProduct ?? this.lifetimeProduct,
    );
  }
}

class MonetizationNotifier extends StateNotifier<MonetizationState> {
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  MonetizationNotifier() : super(const MonetizationState()) {
    _init();
  }

  Future<void> _init() async {
    await _loadCachedProStatus();
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      state = state.copyWith(isProStatusLoading: false);
      return;
    }

    try {
      _subscription = _inAppPurchase.purchaseStream.listen(
        (purchaseDetailsList) {
          _listenToPurchaseUpdated(purchaseDetailsList);
        },
        onDone: () {
          _subscription?.cancel();
        },
        onError: (Object error) {
          debugPrint('[Monetization] Errore purchaseStream: $error');
          state = state.copyWith(
            isPurchasing: false,
            isProStatusLoading: false,
            errorMessage: error.toString(),
          );
        },
      );
      await loadStoreProducts();
    } catch (e) {
      debugPrint('[Monetization] Errore inizializzazione IAP: $e');
    }

    if (mounted) {
      state = state.copyWith(isProStatusLoading: false);
    }
  }

  Future<void> loadStoreProducts() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      final available = await _inAppPurchase.isAvailable();
      if (!available) return;
      final response = await _inAppPurchase.queryProductDetails(
        _kAllProProductIds,
      );
      ProductDetails? yearly;
      ProductDetails? lifetime;
      for (final p in response.productDetails) {
        if (p.id == kYearlySubscriptionId) yearly = p;
        if (p.id == kLifetimeProductId) lifetime = p;
      }
      if (mounted) {
        state = state.copyWith(yearlyProduct: yearly, lifetimeProduct: lifetime);
      }
    } catch (e) {
      debugPrint('[Monetization] Impossibile caricare prodotti store: $e');
    }
  }

  Future<void> _loadCachedProStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getBool(_proCacheKey) ?? false;
      state = state.copyWith(isPro: cached);
    } catch (_) {
      // Ignora errori di lettura cache.
    }
  }

  Future<void> _persistProStatus(bool isPro) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_proCacheKey, isPro);
    } catch (_) {
      // Ignora errori di scrittura cache.
    }
  }

  Future<void> _listenToPurchaseUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    bool isProUser = state.isPro;
    bool isPurchasing = state.isPurchasing;
    String? errorMessage;

    for (final purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case PurchaseStatus.pending:
          isPurchasing = true;
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (_kAllProProductIds.contains(purchaseDetails.productID)) {
            isProUser = true;
            await _persistProStatus(true);
          }
          isPurchasing = false;
          break;
        case PurchaseStatus.error:
          errorMessage = purchaseDetails.error?.message ?? 'Purchase error';
          isPurchasing = false;
          break;
        case PurchaseStatus.canceled:
          isPurchasing = false;
          break;
      }

      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
    }

    if (mounted) {
      state = state.copyWith(
        isPro: isProUser,
        isProStatusLoading: false,
        isPurchasing: isPurchasing,
        errorMessage: errorMessage,
        clearError: errorMessage == null,
      );
    }
  }

  Future<void> purchasePlan(ProPlanType plan) async {
    final targetId = plan == ProPlanType.lifetime
        ? kLifetimeProductId
        : kYearlySubscriptionId;
    state = state.copyWith(isPurchasing: true, clearError: true);
    try {
      final available = await _inAppPurchase.isAvailable();
      if (!available) {
        state = state.copyWith(
          isPurchasing: false,
          errorMessage: 'Store unavailable',
        );
        return;
      }

      ProductDetails? productDetails = plan == ProPlanType.lifetime
          ? state.lifetimeProduct
          : state.yearlyProduct;

      if (productDetails == null) {
        final ProductDetailsResponse response = await _inAppPurchase
            .queryProductDetails({targetId});
        if (response.error != null ||
            response.notFoundIDs.isNotEmpty ||
            response.productDetails.isEmpty) {
          state = state.copyWith(
            isPurchasing: false,
            errorMessage: response.error?.message ?? 'Product not found',
          );
          return;
        }
        productDetails = response.productDetails.first;
      }

      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: productDetails,
      );
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      state = state.copyWith(isPurchasing: false, errorMessage: e.toString());
    }
  }

  /// Alias retrocompatibile verso il piano annuale.
  Future<void> purchasePro() => purchasePlan(ProPlanType.yearly);

  Future<void> restorePurchases() async {
    state = state.copyWith(isPurchasing: true, clearError: true);
    try {
      final available = await _inAppPurchase.isAvailable();
      if (!available) {
        state = state.copyWith(
          isPurchasing: false,
          errorMessage: 'Store unavailable',
        );
        return;
      }
      await _inAppPurchase.restorePurchases();
      state = state.copyWith(isPurchasing: false);
    } catch (e) {
      state = state.copyWith(isPurchasing: false, errorMessage: e.toString());
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final monetizationProvider =
    StateNotifierProvider<MonetizationNotifier, MonetizationState>((ref) {
      return MonetizationNotifier();
    });

final isProUserProvider = Provider<bool>((ref) {
  final isDebugOverrideActive = ref.watch(debugProVersionOverrideProvider);

  if (kDebugMode && isDebugOverrideActive) {
    return true;
  }

  return ref.watch(monetizationProvider).isPro;
});

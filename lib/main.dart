// lib/main.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:glufri/core/services/consent_service.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'firebase_options.dart';

Future<void> _initializeGoogleSignInIfNeeded() async {
  const String webOrServerClientId =
      '640788715599-ets61k004urmk0mo1f69rh8hq8s8ribk.apps.googleusercontent.com';

  try {
    if (kIsWeb) {
      await GoogleSignIn.instance.initialize(
        clientId: webOrServerClientId,
        serverClientId: webOrServerClientId,
      );
    } else {
      await GoogleSignIn.instance.initialize(
        serverClientId: webOrServerClientId,
      );
    }
  } catch (e, st) {
    debugPrint('Warning: GoogleSignIn.initialize failed: $e\n$st');
  }
}

Future<void> _initializeMobileAdsIfSupported() async {
  try {
    await ConsentService().gatherConsentAndInitializeAds();
  } catch (e) {
    debugPrint('Warning: Consent/MobileAds initialization failed: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    Hive.initFlutter(),
    _initializeMobileAdsIfSupported(),
    _initializeGoogleSignInIfNeeded(),
    initializeDateFormatting(),
  ]);

  Hive.registerAdapter(PurchaseModelAdapter());
  Hive.registerAdapter(PurchaseItemModelAdapter());
  Hive.registerAdapter(BudgetModelAdapter());
  Hive.registerAdapter(FavoriteProductModelAdapter());
  Hive.registerAdapter(ShoppingListItemModelAdapter());
  Hive.registerAdapter(ShoppingListModelAdapter());
  Hive.registerAdapter(StoreModelAdapter());

  // Apri le box dell'utente ospite; le box degli utenti loggati sono aperte dinamicamente.
  const String localUserId = 'local';
  await Hive.openBox<PurchaseModel>('purchases_$localUserId');
  await Hive.openBox<ShoppingListModel>('shopping_lists_$localUserId');
  await Hive.openBox<ShoppingListItemModel>('shopping_list_items_$localUserId');
  await Hive.openBox<BudgetModel>('budgets_$localUserId');
  await Hive.openBox<FavoriteProductModel>('favorites_$localUserId');
  await Hive.openBox<StoreModel>('stores_$localUserId');

  final prefs = await SharedPreferences.getInstance();
  final bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

  Intl.defaultLocale = WidgetsBinding.instance.platformDispatcher.locale
      .toLanguageTag();

  runApp(ProviderScope(child: GlufriApp(hasSeenOnboarding: hasSeenOnboarding)));
}

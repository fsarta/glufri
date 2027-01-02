import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @add.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get add;

  /// No description provided for @appName.
  ///
  /// In it, this message translates to:
  /// **'Glufri'**
  String get appName;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @continueAction.
  ///
  /// In it, this message translates to:
  /// **'CONTINUA'**
  String get continueAction;

  /// No description provided for @create.
  ///
  /// In it, this message translates to:
  /// **'Crea'**
  String get create;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @duplicate.
  ///
  /// In it, this message translates to:
  /// **'Duplica'**
  String get duplicate;

  /// No description provided for @edit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get edit;

  /// No description provided for @loading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento...'**
  String get loading;

  /// No description provided for @or.
  ///
  /// In it, this message translates to:
  /// **'oppure'**
  String get or;

  /// No description provided for @price.
  ///
  /// In it, this message translates to:
  /// **'Prezzo'**
  String get price;

  /// No description provided for @productName.
  ///
  /// In it, this message translates to:
  /// **'Nome Prodotto'**
  String get productName;

  /// No description provided for @quantity.
  ///
  /// In it, this message translates to:
  /// **'Quantità'**
  String get quantity;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @skip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get start;

  /// No description provided for @store.
  ///
  /// In it, this message translates to:
  /// **'Negozio'**
  String get store;

  /// No description provided for @total.
  ///
  /// In it, this message translates to:
  /// **'Totale'**
  String get total;

  /// No description provided for @unit.
  ///
  /// In it, this message translates to:
  /// **'Unità'**
  String get unit;

  /// No description provided for @undoAction.
  ///
  /// In it, this message translates to:
  /// **'ANNULLA'**
  String get undoAction;

  /// No description provided for @update.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna'**
  String get update;

  /// No description provided for @favoriteProducts.
  ///
  /// In it, this message translates to:
  /// **'Prodotti Preferiti'**
  String get favoriteProducts;

  /// No description provided for @forgotPasswordScreenTitle.
  ///
  /// In it, this message translates to:
  /// **'Recupera Password'**
  String get forgotPasswordScreenTitle;

  /// No description provided for @monthlyBudget.
  ///
  /// In it, this message translates to:
  /// **'Budget Mensile'**
  String get monthlyBudget;

  /// No description provided for @purchaseHistory.
  ///
  /// In it, this message translates to:
  /// **'Cronologia Acquisti'**
  String get purchaseHistory;

  /// No description provided for @scanBarcodeTitle.
  ///
  /// In it, this message translates to:
  /// **'Scansiona EAN-13'**
  String get scanBarcodeTitle;

  /// No description provided for @settings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settings;

  /// No description provided for @shoppingLists.
  ///
  /// In it, this message translates to:
  /// **'Liste della Spesa'**
  String get shoppingLists;

  /// No description provided for @shoppingListsScreenTitle.
  ///
  /// In it, this message translates to:
  /// **'Liste della Spesa'**
  String get shoppingListsScreenTitle;

  /// No description provided for @onboardingScanBody.
  ///
  /// In it, this message translates to:
  /// **'Usa la fotocamera per scansionare il codice a barre dei prodotti e aggiungerli al tuo carrello.'**
  String get onboardingScanBody;

  /// No description provided for @onboardingScanTitle.
  ///
  /// In it, this message translates to:
  /// **'Scansiona e Aggiungi'**
  String get onboardingScanTitle;

  /// No description provided for @onboardingTrackBody.
  ///
  /// In it, this message translates to:
  /// **'Salva i tuoi acquisti e consulta la cronologia per analizzare le tue spese.'**
  String get onboardingTrackBody;

  /// No description provided for @onboardingTrackTitle.
  ///
  /// In it, this message translates to:
  /// **'Tieni Tutto Sotto Controllo'**
  String get onboardingTrackTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In it, this message translates to:
  /// **'La tua app per tracciare gli acquisti senza glutine in modo semplice e veloce.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto in Glufri!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @account.
  ///
  /// In it, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In it, this message translates to:
  /// **'Hai già un account? Accedi'**
  String get alreadyHaveAccount;

  /// No description provided for @alreadyHaveAccountPrompt.
  ///
  /// In it, this message translates to:
  /// **'Hai già un account?'**
  String get alreadyHaveAccountPrompt;

  /// No description provided for @backToLogin.
  ///
  /// In it, this message translates to:
  /// **'Torna al Login'**
  String get backToLogin;

  /// No description provided for @confirmPassword.
  ///
  /// In it, this message translates to:
  /// **'Conferma Password'**
  String get confirmPassword;

  /// No description provided for @email.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @forgotPassword.
  ///
  /// In it, this message translates to:
  /// **'Password dimenticata?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordInstruction.
  ///
  /// In it, this message translates to:
  /// **'Inserisci l\'email associata al tuo account. Ti invieremo un link per reimpostare la tua password.'**
  String get forgotPasswordInstruction;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun problema! Inserisci la tua email e ti aiuteremo.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In it, this message translates to:
  /// **'Password Dimenticata?'**
  String get forgotPasswordTitle;

  /// No description provided for @googleLoginFailed.
  ///
  /// In it, this message translates to:
  /// **'Login con Google fallito. Riprova.'**
  String get googleLoginFailed;

  /// No description provided for @invalidEmailError.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un\'email valida.'**
  String get invalidEmailError;

  /// No description provided for @loggedInAs.
  ///
  /// In it, this message translates to:
  /// **'Loggato come {email}'**
  String loggedInAs(String email);

  /// No description provided for @login.
  ///
  /// In it, this message translates to:
  /// **'Accedi'**
  String get login;

  /// No description provided for @loginAction.
  ///
  /// In it, this message translates to:
  /// **'ACCEDI'**
  String get loginAction;

  /// No description provided for @loginError.
  ///
  /// In it, this message translates to:
  /// **'Email o password errati. Riprova.'**
  String get loginError;

  /// No description provided for @loginToSaveData.
  ///
  /// In it, this message translates to:
  /// **'Accedi per salvare i tuoi dati'**
  String get loginToSaveData;

  /// No description provided for @loginSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Accedi al tuo account per continuare.'**
  String get loginSubtitle;

  /// No description provided for @loginSuccess.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto/a!'**
  String get loginSuccess;

  /// No description provided for @loginWelcome.
  ///
  /// In it, this message translates to:
  /// **'Bentornato!'**
  String get loginWelcome;

  /// No description provided for @loginWithGoogle.
  ///
  /// In it, this message translates to:
  /// **'Accedi con Google'**
  String get loginWithGoogle;

  /// No description provided for @logoutSuccess.
  ///
  /// In it, this message translates to:
  /// **'Logout effettuato con successo.'**
  String get logoutSuccess;

  /// No description provided for @noAccount.
  ///
  /// In it, this message translates to:
  /// **'Non hai un account? Registrati'**
  String get noAccount;

  /// No description provided for @noAccountPrompt.
  ///
  /// In it, this message translates to:
  /// **'Non hai un account?'**
  String get noAccountPrompt;

  /// No description provided for @password.
  ///
  /// In it, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordLengthError.
  ///
  /// In it, this message translates to:
  /// **'La password deve essere di almeno 6 caratteri.'**
  String get passwordLengthError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In it, this message translates to:
  /// **'Le password non coincidono.'**
  String get passwordsDoNotMatchError;

  /// No description provided for @resetEmailError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante l\'invio dell\'email. L\'indirizzo potrebbe non essere valido.'**
  String get resetEmailError;

  /// No description provided for @resetEmailSuccess.
  ///
  /// In it, this message translates to:
  /// **'Email di recupero inviata con successo! Controlla la tua casella di posta.'**
  String get resetEmailSuccess;

  /// No description provided for @sendResetEmail.
  ///
  /// In it, this message translates to:
  /// **'INVIA EMAIL DI RECUPERO'**
  String get sendResetEmail;

  /// No description provided for @signup.
  ///
  /// In it, this message translates to:
  /// **'Registrati'**
  String get signup;

  /// No description provided for @signupAction.
  ///
  /// In it, this message translates to:
  /// **'REGISTRATI'**
  String get signupAction;

  /// No description provided for @signupError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante la registrazione. Riprova. (es. l\'email potrebbe essere già in uso)'**
  String get signupError;

  /// No description provided for @signupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Crea un account per salvare i tuoi dati'**
  String get signupSubtitle;

  /// No description provided for @signupTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea il tuo account'**
  String get signupTitle;

  /// No description provided for @user.
  ///
  /// In it, this message translates to:
  /// **'Utente'**
  String get user;

  /// No description provided for @userGuest.
  ///
  /// In it, this message translates to:
  /// **'Utente Ospite'**
  String get userGuest;

  /// No description provided for @addItem.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi Prodotto'**
  String get addItem;

  /// No description provided for @addProductToStart.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un prodotto per iniziare.'**
  String get addProductToStart;

  /// No description provided for @andMoreProducts.
  ///
  /// In it, this message translates to:
  /// **'... e altri {count} prodotti.'**
  String andMoreProducts(int count);

  /// No description provided for @atStore.
  ///
  /// In it, this message translates to:
  /// **'presso'**
  String get atStore;

  /// No description provided for @barcodeOptional.
  ///
  /// In it, this message translates to:
  /// **'Codice a Barre (Opzionale)'**
  String get barcodeOptional;

  /// No description provided for @editProduct.
  ///
  /// In it, this message translates to:
  /// **'Modifica Prodotto'**
  String get editProduct;

  /// No description provided for @editPurchase.
  ///
  /// In it, this message translates to:
  /// **'Modifica Acquisto'**
  String get editPurchase;

  /// No description provided for @exportCsvPro.
  ///
  /// In it, this message translates to:
  /// **'Esporta CSV (Pro)'**
  String get exportCsvPro;

  /// No description provided for @exportPdfAnnualReport.
  ///
  /// In it, this message translates to:
  /// **'Esporta Report Annuale'**
  String get exportPdfAnnualReport;

  /// No description provided for @exportPdfCompleteReport.
  ///
  /// In it, this message translates to:
  /// **'Report Completo'**
  String get exportPdfCompleteReport;

  /// No description provided for @exportPdfMonthlyReport.
  ///
  /// In it, this message translates to:
  /// **'Esporta Report Mensile'**
  String get exportPdfMonthlyReport;

  /// No description provided for @exportPdfReportTooltip.
  ///
  /// In it, this message translates to:
  /// **'Esporta Report'**
  String get exportPdfReportTooltip;

  /// No description provided for @filterByDateTooltip.
  ///
  /// In it, this message translates to:
  /// **'Filtra per data'**
  String get filterByDateTooltip;

  /// No description provided for @foundProducts.
  ///
  /// In it, this message translates to:
  /// **'Prodotti trovati:'**
  String get foundProducts;

  /// No description provided for @genericPurchase.
  ///
  /// In it, this message translates to:
  /// **'Acquisto generico'**
  String get genericPurchase;

  /// No description provided for @glutenFree.
  ///
  /// In it, this message translates to:
  /// **'Senza Glutine'**
  String get glutenFree;

  /// No description provided for @glutenFreeProduct.
  ///
  /// In it, this message translates to:
  /// **'Prodotto Senza Glutine'**
  String get glutenFreeProduct;

  /// No description provided for @lastPrice.
  ///
  /// In it, this message translates to:
  /// **'Ultimo prezzo:'**
  String get lastPrice;

  /// No description provided for @mainProducts.
  ///
  /// In it, this message translates to:
  /// **'Prodotti principali:'**
  String get mainProducts;

  /// No description provided for @mustBeGreaterThanZero.
  ///
  /// In it, this message translates to:
  /// **'Deve essere > 0'**
  String get mustBeGreaterThanZero;

  /// No description provided for @newPurchase.
  ///
  /// In it, this message translates to:
  /// **'Nuovo Acquisto'**
  String get newPurchase;

  /// No description provided for @noProductsFoundFor.
  ///
  /// In it, this message translates to:
  /// **'Nessun prodotto trovato per \"{query}\"'**
  String noProductsFoundFor(String query);

  /// No description provided for @noPurchases.
  ///
  /// In it, this message translates to:
  /// **'Nessun acquisto registrato.\nPremi \"+\" per iniziare!'**
  String get noPurchases;

  /// No description provided for @noStoreSpecified.
  ///
  /// In it, this message translates to:
  /// **'Nessun negozio specificato'**
  String get noStoreSpecified;

  /// No description provided for @other.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get other;

  /// No description provided for @pdfReportTitleAnnual.
  ///
  /// In it, this message translates to:
  /// **'Report Spese - {year}'**
  String pdfReportTitleAnnual(String year);

  /// No description provided for @pdfReportTitleComplete.
  ///
  /// In it, this message translates to:
  /// **'Report Spese Completo'**
  String get pdfReportTitleComplete;

  /// No description provided for @pdfReportTitleMonthly.
  ///
  /// In it, this message translates to:
  /// **'Report Spese - {date}'**
  String pdfReportTitleMonthly(String date);

  /// No description provided for @priceRange.
  ///
  /// In it, this message translates to:
  /// **'Prezzi: da {min}€ a {max}€'**
  String priceRange(Object max, Object min);

  /// No description provided for @productHistoryTitle.
  ///
  /// In it, this message translates to:
  /// **'Prodotto già acquistato!'**
  String get productHistoryTitle;

  /// No description provided for @productNameCannotBeEmpty.
  ///
  /// In it, this message translates to:
  /// **'Il nome non può essere vuoto'**
  String get productNameCannotBeEmpty;

  /// No description provided for @productNotFoundOrNetworkError.
  ///
  /// In it, this message translates to:
  /// **'Prodotto non trovato o errore di rete.'**
  String get productNotFoundOrNetworkError;

  /// Numero di prodotti in un acquisto
  ///
  /// In it, this message translates to:
  /// **'{count,plural, =0{Nessun prodotto} =1{1 prodotto} other{{count} prodotti}}'**
  String productsCount(int count);

  /// No description provided for @purchaseDetail.
  ///
  /// In it, this message translates to:
  /// **'Dettaglio Acquisto'**
  String get purchaseDetail;

  /// No description provided for @purchaseExport.
  ///
  /// In it, this message translates to:
  /// **'Esportazione Acquisto Glufri - {store}'**
  String purchaseExport(String store);

  /// No description provided for @purchaseMarkedForDeletion.
  ///
  /// In it, this message translates to:
  /// **'Acquisto eliminato.'**
  String get purchaseMarkedForDeletion;

  /// No description provided for @purchaseSavedSuccess.
  ///
  /// In it, this message translates to:
  /// **'Acquisto salvato con successo!'**
  String get purchaseSavedSuccess;

  /// No description provided for @purchasedXTimes.
  ///
  /// In it, this message translates to:
  /// **'{count,plural, =0{Mai acquistato} =1{Acquistato 1 volta} other{Acquistato {count} volte}}'**
  String purchasedXTimes(int count);

  /// No description provided for @removeDateFilterTooltip.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi filtro data'**
  String get removeDateFilterTooltip;

  /// No description provided for @savePurchase.
  ///
  /// In it, this message translates to:
  /// **'Salva Acquisto'**
  String get savePurchase;

  /// No description provided for @scanBarcode.
  ///
  /// In it, this message translates to:
  /// **'Scansiona Codice'**
  String get scanBarcode;

  /// No description provided for @searchPlaceholder.
  ///
  /// In it, this message translates to:
  /// **'Cerca per negozio o prodotto...'**
  String get searchPlaceholder;

  /// No description provided for @selectMonthOfYear.
  ///
  /// In it, this message translates to:
  /// **'Seleziona un Mese del {year}'**
  String selectMonthOfYear(String year);

  /// No description provided for @shareSummary.
  ///
  /// In it, this message translates to:
  /// **'Condividi Riepilogo'**
  String get shareSummary;

  /// No description provided for @shareText.
  ///
  /// In it, this message translates to:
  /// **'Ecco il mio ultimo acquisto senza glutine tracciato con l\'app Glufri! 🛒'**
  String get shareText;

  /// No description provided for @storeHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Supermercato Rossi'**
  String get storeHint;

  /// No description provided for @times.
  ///
  /// In it, this message translates to:
  /// **'volte'**
  String get times;

  /// No description provided for @totalGlutenFree.
  ///
  /// In it, this message translates to:
  /// **'Totale Senza Glutine'**
  String get totalGlutenFree;

  /// No description provided for @totalOther.
  ///
  /// In it, this message translates to:
  /// **'Totale Altro'**
  String get totalOther;

  /// No description provided for @totalOverall.
  ///
  /// In it, this message translates to:
  /// **'Totale Complessivo'**
  String get totalOverall;

  /// No description provided for @trackedWith.
  ///
  /// In it, this message translates to:
  /// **'Tracciato con Glufri App'**
  String get trackedWith;

  /// No description provided for @weightVolumePieces.
  ///
  /// In it, this message translates to:
  /// **'Peso / Volume / Pezzi'**
  String get weightVolumePieces;

  /// No description provided for @addFromFavorites.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi da Preferiti'**
  String get addFromFavorites;

  /// No description provided for @addItemToShoppingList.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi Prodotto'**
  String get addItemToShoppingList;

  /// No description provided for @addItemTooltip.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi item'**
  String get addItemTooltip;

  /// No description provided for @addManual.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi manualmente'**
  String get addManual;

  /// No description provided for @checkedItems.
  ///
  /// In it, this message translates to:
  /// **'{checked}/{total} completati'**
  String checkedItems(String checked, String total);

  /// No description provided for @createNewListTooltip.
  ///
  /// In it, this message translates to:
  /// **'Nuova Lista'**
  String get createNewListTooltip;

  /// No description provided for @createListDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea Nuova Lista'**
  String get createListDialogTitle;

  /// No description provided for @deleteListConfirmationBody.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare la lista \'{listName}\'?'**
  String deleteListConfirmationBody(String listName);

  /// No description provided for @deleteListConfirmationTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma Eliminazione'**
  String get deleteListConfirmationTitle;

  /// No description provided for @emptyShoppingList.
  ///
  /// In it, this message translates to:
  /// **'Nessuna lista della spesa.\nPremi \'+\' per crearne una.'**
  String get emptyShoppingList;

  /// No description provided for @itemAddedToList.
  ///
  /// In it, this message translates to:
  /// **'\'{itemName}\' aggiunto alla lista.'**
  String itemAddedToList(String itemName);

  /// No description provided for @listName.
  ///
  /// In it, this message translates to:
  /// **'Nome della lista'**
  String get listName;

  /// No description provided for @listNameEmptyError.
  ///
  /// In it, this message translates to:
  /// **'Il nome non può essere vuoto.'**
  String get listNameEmptyError;

  /// No description provided for @noItemsInShoppingList.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi o de-seleziona almeno un item per iniziare.'**
  String get noItemsInShoppingList;

  /// No description provided for @startPurchaseFromList.
  ///
  /// In it, this message translates to:
  /// **'Inizia Acquisto dalla Lista'**
  String get startPurchaseFromList;

  /// No description provided for @addEditFavoriteDialogAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi Preferito'**
  String get addEditFavoriteDialogAdd;

  /// No description provided for @addEditFavoriteDialogEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica Preferito'**
  String get addEditFavoriteDialogEdit;

  /// No description provided for @addFavoriteProduct.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi Preferito'**
  String get addFavoriteProduct;

  /// No description provided for @addFromFavoritesTooltip.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi da Preferiti'**
  String get addFromFavoritesTooltip;

  /// No description provided for @addToFavorites.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi ai prodotti preferiti'**
  String get addToFavorites;

  /// No description provided for @defaultPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo di Default (Opzionale)'**
  String get defaultPrice;

  /// No description provided for @deleteFavoriteConfirmationBody.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare \'{productName}\' dai preferiti?'**
  String deleteFavoriteConfirmationBody(String productName);

  /// No description provided for @favoriteProductRemoved.
  ///
  /// In it, this message translates to:
  /// **'\'{productName}\' rimosso dai preferiti.'**
  String favoriteProductRemoved(Object productName);

  /// No description provided for @noFavoriteProducts.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora prodotti preferiti.\nSalvali da un acquisto per trovarli qui.'**
  String get noFavoriteProducts;

  /// No description provided for @noFavoritesAvailable.
  ///
  /// In it, this message translates to:
  /// **'Non hai prodotti preferiti.'**
  String get noFavoritesAvailable;

  /// No description provided for @selectFavorite.
  ///
  /// In it, this message translates to:
  /// **'Seleziona un Preferito'**
  String get selectFavorite;

  /// No description provided for @settingsFavProducts.
  ///
  /// In it, this message translates to:
  /// **'Prodotti Preferiti'**
  String get settingsFavProducts;

  /// No description provided for @budgetSaved.
  ///
  /// In it, this message translates to:
  /// **'Budget salvato!'**
  String get budgetSaved;

  /// No description provided for @budgetSetGlutenFree.
  ///
  /// In it, this message translates to:
  /// **'Budget Senza Glutine'**
  String get budgetSetGlutenFree;

  /// No description provided for @budgetSetTotal.
  ///
  /// In it, this message translates to:
  /// **'Budget Totale'**
  String get budgetSetTotal;

  /// No description provided for @budgetTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget di {monthYear}'**
  String budgetTitle(String monthYear);

  /// No description provided for @budgetTrend.
  ///
  /// In it, this message translates to:
  /// **'Andamento Spesa'**
  String get budgetTrend;

  /// No description provided for @remainingBudget.
  ///
  /// In it, this message translates to:
  /// **'Residuo Budget'**
  String get remainingBudget;

  /// No description provided for @saveBudget.
  ///
  /// In it, this message translates to:
  /// **'Salva Budget'**
  String get saveBudget;

  /// No description provided for @setBudget.
  ///
  /// In it, this message translates to:
  /// **'Imposta Budget'**
  String get setBudget;

  /// No description provided for @dark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get dark;

  /// No description provided for @language.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get language;

  /// No description provided for @light.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get light;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In it, this message translates to:
  /// **'Informativa sul trattamento dei dati personali (GDPR – Reg. UE 2016/679)\n\n1. Titolare del trattamento\nTitolare: {controller}\nContatto privacy: {email}\n\n2. Archiviazione locale sul dispositivo\nAcquisti, budget, prodotti preferiti e liste della spesa vengono salvati localmente sul tuo dispositivo tramite Hive. Senza un account cloud, questi dati restano solo sul dispositivo.\n\n3. Backup cloud opzionale (Firebase)\nSe scegli di accedere con email o Google Sign-In, i tuoi dati vengono trasmessi e archiviati su Google Firebase (Authentication e Cloud Firestore), associati esclusivamente al tuo ID utente.\nBase giuridica: esecuzione del servizio richiesto (Art. 6(1)(b) GDPR).\n\n4. Pubblicità e consenso GDPR (Google AdMob)\nPer gli utenti del piano gratuito l\'app mostra annunci banner e interstitial forniti da Google AdMob. Nell\'UE/SEE/UK gli annunci personalizzati vengono richiesti solo previo consenso tramite Google UMP.\nBase giuridica: consenso dell\'utente (Art. 6(1)(a) GDPR) o legittimo interesse per annunci non personalizzati.\nPuoi modificare o revocare le tue scelte in qualsiasi momento da Impostazioni → Preferenze privacy annunci.\n\n5. Acquisti in-app (Google Play / App Store)\nEventuali abbonamenti Glufri Pro sono gestiti direttamente dagli store ufficiali (Google Play / App Store). L\'app non raccoglie né conserva i dati della tua carta di pagamento.\n\n6. Ricerca prodotti (Open Food Facts)\nQuando scansioni un codice a barre, viene inviato solo il codice a barre all\'API pubblica di Open Food Facts per recuperare le informazioni del prodotto.\n\n7. Email di supporto\nSe scegli di contattare il supporto tramite email, puoi decidere se allegare dati tecnici di debug (versione app, sistema operativo, ID utente opzionale, stato Pro). I dati vengono usati solo per gestire la tua richiesta.\n\n8. Conservazione e diritti dell\'interessato (Art. 15–22 GDPR)\nI dati nel cloud vengono conservati finché mantieni attivo l\'account. Puoi:\n• Accedere ai tuoi dati ed esportarli in formato CSV/PDF (portabilità).\n• Rettificare acquisti, liste, budget e preferiti direttamente nell\'app.\n• Eliminare definitivamente l\'account e tutti i dati cloud da Impostazioni → Elimina Account.\n• Revocare il consenso pubblicitario da Impostazioni → Preferenze privacy annunci.\n• Presentare reclamo all\'Autorità Garante competente per la protezione dei dati personali.\n\nPer richieste privacy: {email}\n\n9. Posizione GPS opzionale (OpenStreetMap)\nSolo se concedi il permesso o tocchi il pulsante GPS, l\'app legge la tua posizione per suggerirti i supermercati vicini interrogando OpenStreetMap Overpass API. Le coordinate non vengono salvate sul cloud a meno che tu non scelga volontariamente di salvarle in un supermercato.'**
  String privacyPolicyBody(String controller, String email);

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In it, this message translates to:
  /// **'Informativa Privacy'**
  String get privacyPolicyTitle;

  /// No description provided for @settingsAccountAndBackup.
  ///
  /// In it, this message translates to:
  /// **'Account e Backup (Pro)'**
  String get settingsAccountAndBackup;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLoginForBackup.
  ///
  /// In it, this message translates to:
  /// **'Accedi con Google per abilitare il backup'**
  String get settingsLoginForBackup;

  /// No description provided for @settingsLoginFailed.
  ///
  /// In it, this message translates to:
  /// **'Login fallito. Riprova.'**
  String get settingsLoginFailed;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In it, this message translates to:
  /// **'Informativa Privacy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @system.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @theme.
  ///
  /// In it, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @proRequiredForHistory.
  ///
  /// In it, this message translates to:
  /// **'Passa a Pro per vedere la cronologia prezzi!'**
  String get proRequiredForHistory;

  /// No description provided for @unlockPro.
  ///
  /// In it, this message translates to:
  /// **'SCOPRI'**
  String get unlockPro;

  /// No description provided for @upsellAction.
  ///
  /// In it, this message translates to:
  /// **'Abbonati Ora (Prezzo Annuo)'**
  String get upsellAction;

  /// No description provided for @upsellFeature1.
  ///
  /// In it, this message translates to:
  /// **'Backup e Sync Multi-dispositivo'**
  String get upsellFeature1;

  /// No description provided for @upsellFeature2.
  ///
  /// In it, this message translates to:
  /// **'Esportazioni illimitate in CSV'**
  String get upsellFeature2;

  /// No description provided for @upsellFeature3.
  ///
  /// In it, this message translates to:
  /// **'Esperienza senza pubblicità'**
  String get upsellFeature3;

  /// No description provided for @upsellFeature4.
  ///
  /// In it, this message translates to:
  /// **'Supporto Prioritario'**
  String get upsellFeature4;

  /// No description provided for @upsellHeadline.
  ///
  /// In it, this message translates to:
  /// **'Sblocca il Pieno Potenziale!'**
  String get upsellHeadline;

  /// No description provided for @upsellRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina Acquisti'**
  String get upsellRestore;

  /// No description provided for @upsellTitle.
  ///
  /// In it, this message translates to:
  /// **'Passa a Glufri Pro'**
  String get upsellTitle;

  /// No description provided for @backupError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il backup.'**
  String get backupError;

  /// No description provided for @backupInProgress.
  ///
  /// In it, this message translates to:
  /// **'Backup in corso...'**
  String get backupInProgress;

  /// No description provided for @backupSuccess.
  ///
  /// In it, this message translates to:
  /// **'Backup completato con successo!'**
  String get backupSuccess;

  /// No description provided for @migrationDeleted.
  ///
  /// In it, this message translates to:
  /// **'Dati locali eliminati con successo.'**
  String get migrationDeleted;

  /// No description provided for @migrationDialogActionDelete.
  ///
  /// In it, this message translates to:
  /// **'ELIMINA'**
  String get migrationDialogActionDelete;

  /// No description provided for @migrationDialogActionIgnore.
  ///
  /// In it, this message translates to:
  /// **'NO, LASCIA'**
  String get migrationDialogActionIgnore;

  /// No description provided for @migrationDialogActionMerge.
  ///
  /// In it, this message translates to:
  /// **'SÌ, UNISCI'**
  String get migrationDialogActionMerge;

  /// No description provided for @migrationDialogBody.
  ///
  /// In it, this message translates to:
  /// **'Hai {count} acquisti salvati su questo dispositivo. Cosa vuoi fare?'**
  String migrationDialogBody(int count);

  /// No description provided for @migrationDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Acquisti Locali Rilevati'**
  String get migrationDialogTitle;

  /// No description provided for @migrationSuccess.
  ///
  /// In it, this message translates to:
  /// **'Acquisti locali uniti al tuo account!'**
  String get migrationSuccess;

  /// No description provided for @restoreConfirmationBody.
  ///
  /// In it, this message translates to:
  /// **'Questo sovrascriverà tutti i dati locali con quelli salvati nel cloud. Continuare?'**
  String get restoreConfirmationBody;

  /// No description provided for @restoreConfirmationTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma Ripristino'**
  String get restoreConfirmationTitle;

  /// No description provided for @restoreError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il ripristino.'**
  String get restoreError;

  /// No description provided for @restoreInProgress.
  ///
  /// In it, this message translates to:
  /// **'Ripristino in corso...'**
  String get restoreInProgress;

  /// No description provided for @restoreSuccess.
  ///
  /// In it, this message translates to:
  /// **'Dati ripristinati con successo!'**
  String get restoreSuccess;

  /// No description provided for @settingsAuthError.
  ///
  /// In it, this message translates to:
  /// **'Errore di autenticazione'**
  String get settingsAuthError;

  /// No description provided for @settingsBackupNow.
  ///
  /// In it, this message translates to:
  /// **'Esegui Backup'**
  String get settingsBackupNow;

  /// No description provided for @settingsLogout.
  ///
  /// In it, this message translates to:
  /// **'Logout'**
  String get settingsLogout;

  /// No description provided for @settingsRestoreFromCloud.
  ///
  /// In it, this message translates to:
  /// **'Ripristina da Cloud'**
  String get settingsRestoreFromCloud;

  /// No description provided for @deleteConfirmationMessage.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare questo acquisto? L\'azione è irreversibile.'**
  String get deleteConfirmationMessage;

  /// No description provided for @deleteConfirmationTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma Eliminazione'**
  String get deleteConfirmationTitle;

  /// No description provided for @exportError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante l\'esportazione.'**
  String get exportError;

  /// No description provided for @genericError.
  ///
  /// In it, this message translates to:
  /// **'Si è verificato un errore:\n{error}'**
  String genericError(Object error);

  /// No description provided for @invalidValue.
  ///
  /// In it, this message translates to:
  /// **'Valore non valido'**
  String get invalidValue;

  /// No description provided for @listNotFound.
  ///
  /// In it, this message translates to:
  /// **'Lista non trovata o eliminata.'**
  String get listNotFound;

  /// No description provided for @optionalDetails.
  ///
  /// In it, this message translates to:
  /// **'Dettagli opzionali'**
  String get optionalDetails;

  /// No description provided for @pdfCreationError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante la creazione del PDF.'**
  String get pdfCreationError;

  /// No description provided for @purchaseDeletedSuccess.
  ///
  /// In it, this message translates to:
  /// **'Acquisto eliminato con successo.'**
  String get purchaseDeletedSuccess;

  /// No description provided for @requiredField.
  ///
  /// In it, this message translates to:
  /// **'Campo obbligatorio'**
  String get requiredField;

  /// No description provided for @shareError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante la condivisione.'**
  String get shareError;

  /// No description provided for @shoppingListError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricamento delle liste.'**
  String get shoppingListError;

  /// No description provided for @syncError.
  ///
  /// In it, this message translates to:
  /// **'Errore di sincronizzazione.'**
  String get syncError;

  /// No description provided for @upsellSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Prendi il controllo totale della tua spesa senza glutine.'**
  String get upsellSubtitle;

  /// No description provided for @proFeatureTitleBackup.
  ///
  /// In it, this message translates to:
  /// **'Backup & Sync Multi-dispositivo'**
  String get proFeatureTitleBackup;

  /// No description provided for @proFeatureBodyBackup.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati sono preziosi. Salva ogni acquisto in modo sicuro nel cloud. Cambia telefono o usa un tablet? Ritrova tutti i tuoi dati, liste e preferiti sincronizzati istantaneamente. Massima sicurezza, zero pensieri.'**
  String get proFeatureBodyBackup;

  /// No description provided for @proFeatureTitleLists.
  ///
  /// In it, this message translates to:
  /// **'Liste della Spesa Intelligenti'**
  String get proFeatureTitleLists;

  /// No description provided for @proFeatureBodyLists.
  ///
  /// In it, this message translates to:
  /// **'La pianificazione è tutto. Crea liste della spesa illimitate, aggiungi prodotti dai tuoi preferiti con un tocco e, una volta al supermercato, trasforma la lista in un nuovo acquisto con un solo pulsante. Mai più foglietti di carta o app separate.'**
  String get proFeatureBodyLists;

  /// No description provided for @proFeatureTitleFavorites.
  ///
  /// In it, this message translates to:
  /// **'Prodotti Preferiti Illimitati'**
  String get proFeatureTitleFavorites;

  /// No description provided for @proFeatureBodyFavorites.
  ///
  /// In it, this message translates to:
  /// **'Risparmia tempo ad ogni spesa. Salva i prodotti che acquisti più spesso come preferiti, imposta un prezzo di default e aggiungili alle tue liste o ai tuoi acquisti futuri in un lampo. Il tuo supermercato personale, sempre in tasca.'**
  String get proFeatureBodyFavorites;

  /// No description provided for @proFeatureTitleBudget.
  ///
  /// In it, this message translates to:
  /// **'Controllo del Budget Mensile'**
  String get proFeatureTitleBudget;

  /// No description provided for @proFeatureBodyBudget.
  ///
  /// In it, this message translates to:
  /// **'Quanto spendi realmente per il senza glutine? Imposta budget mensili totali e specifici per il gluten-free. Tieni traccia delle tue uscite in tempo reale e guarda il tuo budget rimanente mentre aggiungi prodotti al carrello. Niente più sorprese a fine mese.'**
  String get proFeatureBodyBudget;

  /// No description provided for @proFeatureTitleDetails.
  ///
  /// In it, this message translates to:
  /// **'Dettagli Prodotto Approfonditi (con OFF)'**
  String get proFeatureTitleDetails;

  /// No description provided for @proFeatureBodyDetails.
  ///
  /// In it, this message translates to:
  /// **'Fai scelte più consapevoli. Scansiona un codice a barre e scopri subito ingredienti, allergeni, il Nutri-Score e il grado di processazione (NOVA). Glufri diventa il tuo assistente per una spesa non solo senza glutine, ma anche più sana.'**
  String get proFeatureBodyDetails;

  /// No description provided for @proFeatureTitleHistory.
  ///
  /// In it, this message translates to:
  /// **'Cronologia Prezzi'**
  String get proFeatureTitleHistory;

  /// No description provided for @proFeatureBodyHistory.
  ///
  /// In it, this message translates to:
  /// **'Stai pagando il prezzo giusto? Quando scansioni un prodotto che hai già acquistato, Glufri Pro ti mostra istantaneamente l\'ultimo prezzo pagato e ti avverte se stai spendendo di più. Fai la spesa come un professionista.'**
  String get proFeatureBodyHistory;

  /// No description provided for @proFeatureTitleExport.
  ///
  /// In it, this message translates to:
  /// **'Esportazioni Illimitate (PDF & CSV)'**
  String get proFeatureTitleExport;

  /// No description provided for @proFeatureBodyExport.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati, le tue regole. Genera report mensili o annuali in PDF, perfetti per analisi personali o per detrazioni fiscali. Esporta i singoli acquisti in formato CSV per un\'analisi approfondita con fogli di calcolo. Pieno controllo sui tuoi dati di spesa.'**
  String get proFeatureBodyExport;

  /// No description provided for @proFeatureTitleNoAds.
  ///
  /// In it, this message translates to:
  /// **'Esperienza Senza Interruzioni'**
  String get proFeatureTitleNoAds;

  /// No description provided for @proFeatureBodyNoAds.
  ///
  /// In it, this message translates to:
  /// **'Concentrati solo sulla tua spesa. La versione Pro rimuove ogni pubblicità, offrendoti un\'esperienza più pulita, veloce e senza distrazioni.'**
  String get proFeatureBodyNoAds;

  /// No description provided for @comparisonTitle.
  ///
  /// In it, this message translates to:
  /// **'Confronta i Piani'**
  String get comparisonTitle;

  /// No description provided for @featureHeader.
  ///
  /// In it, this message translates to:
  /// **'Funzionalità'**
  String get featureHeader;

  /// No description provided for @freeHeader.
  ///
  /// In it, this message translates to:
  /// **'Free'**
  String get freeHeader;

  /// No description provided for @proHeader.
  ///
  /// In it, this message translates to:
  /// **'PRO'**
  String get proHeader;

  /// No description provided for @settingsLanguageItalian.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get settingsLanguageItalian;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In it, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @navLists.
  ///
  /// In it, this message translates to:
  /// **'Liste'**
  String get navLists;

  /// No description provided for @navBudget.
  ///
  /// In it, this message translates to:
  /// **'Budget'**
  String get navBudget;

  /// No description provided for @navFavorites.
  ///
  /// In it, this message translates to:
  /// **'Preferiti'**
  String get navFavorites;

  /// No description provided for @deleteAccount.
  ///
  /// In it, this message translates to:
  /// **'Elimina Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmationTitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina Account'**
  String get deleteAccountConfirmationTitle;

  /// No description provided for @deleteAccountConfirmationBody.
  ///
  /// In it, this message translates to:
  /// **'Questa azione eliminerà definitivamente il tuo account e tutti i dati salvati nel cloud. Continuare?'**
  String get deleteAccountConfirmationBody;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In it, this message translates to:
  /// **'Account eliminato con successo.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountReauthRequired.
  ///
  /// In it, this message translates to:
  /// **'Per sicurezza, effettua nuovamente il login prima di eliminare l\'account.'**
  String get deleteAccountReauthRequired;

  /// No description provided for @deleteAccountError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante l\'eliminazione dell\'account.'**
  String get deleteAccountError;

  /// No description provided for @budgetScreenTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget di {month}'**
  String budgetScreenTitle(Object month);

  /// No description provided for @spendingTrend.
  ///
  /// In it, this message translates to:
  /// **'Andamento Spesa'**
  String get spendingTrend;

  /// No description provided for @budgetGlutenFree.
  ///
  /// In it, this message translates to:
  /// **'Budget Senza Glutine'**
  String get budgetGlutenFree;

  /// No description provided for @budgetTotal.
  ///
  /// In it, this message translates to:
  /// **'Budget Totale'**
  String get budgetTotal;

  /// No description provided for @budgetResidue.
  ///
  /// In it, this message translates to:
  /// **'Residuo Budget'**
  String get budgetResidue;

  /// No description provided for @budgetInvalidAmount.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo valido (>= 0).'**
  String get budgetInvalidAmount;

  /// No description provided for @addFavorite.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi Preferito'**
  String get addFavorite;

  /// No description provided for @editFavorite.
  ///
  /// In it, this message translates to:
  /// **'Modifica Preferito'**
  String get editFavorite;

  /// No description provided for @favoriteRemoved.
  ///
  /// In it, this message translates to:
  /// **'\'{name}\' rimosso dai preferiti.'**
  String favoriteRemoved(Object name);

  /// No description provided for @favoriteDefaultPriceOptional.
  ///
  /// In it, this message translates to:
  /// **'Prezzo di Default (Opzionale)'**
  String get favoriteDefaultPriceOptional;

  /// No description provided for @noFavoritesYet.
  ///
  /// In it, this message translates to:
  /// **'Non hai prodotti preferiti.'**
  String get noFavoritesYet;

  /// No description provided for @favoriteAddedToList.
  ///
  /// In it, this message translates to:
  /// **'\'{name}\' aggiunto alla lista.'**
  String favoriteAddedToList(Object name);

  /// No description provided for @duplicateFavoriteWarning.
  ///
  /// In it, this message translates to:
  /// **'Questo prodotto è già nei preferiti.'**
  String get duplicateFavoriteWarning;

  /// No description provided for @shoppingListsTitle.
  ///
  /// In it, this message translates to:
  /// **'Liste della Spesa'**
  String get shoppingListsTitle;

  /// No description provided for @noShoppingLists.
  ///
  /// In it, this message translates to:
  /// **'Nessuna lista della spesa.\nPremi \'+\' per crearne una.'**
  String get noShoppingLists;

  /// No description provided for @completedCount.
  ///
  /// In it, this message translates to:
  /// **'{checked} / {total} completati'**
  String completedCount(Object checked, Object total);

  /// No description provided for @deleteListConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare la lista \'{name}\'?'**
  String deleteListConfirmation(Object name);

  /// No description provided for @newList.
  ///
  /// In it, this message translates to:
  /// **'Nuova Lista'**
  String get newList;

  /// No description provided for @createNewList.
  ///
  /// In it, this message translates to:
  /// **'Crea Nuova Lista'**
  String get createNewList;

  /// No description provided for @renameList.
  ///
  /// In it, this message translates to:
  /// **'Rinomina Lista'**
  String get renameList;

  /// No description provided for @listNameEmpty.
  ///
  /// In it, this message translates to:
  /// **'Il nome non può essere vuoto.'**
  String get listNameEmpty;

  /// No description provided for @addOrUncheckItemToStart.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi o de-seleziona almeno un prodotto per iniziare.'**
  String get addOrUncheckItemToStart;

  /// No description provided for @addManually.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi manualmente'**
  String get addManually;

  /// No description provided for @editItem.
  ///
  /// In it, this message translates to:
  /// **'Modifica Prodotto'**
  String get editItem;

  /// No description provided for @shoppingListsLoadError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricamento delle liste.'**
  String get shoppingListsLoadError;

  /// No description provided for @purchaseDate.
  ///
  /// In it, this message translates to:
  /// **'Data acquisto'**
  String get purchaseDate;

  /// No description provided for @unsavedCartTitle.
  ///
  /// In it, this message translates to:
  /// **'Uscire senza salvare?'**
  String get unsavedCartTitle;

  /// No description provided for @unsavedCartMessage.
  ///
  /// In it, this message translates to:
  /// **'Hai prodotti nel carrello. Se esci ora, andranno persi.'**
  String get unsavedCartMessage;

  /// No description provided for @discard.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get discard;

  /// No description provided for @exportReport.
  ///
  /// In it, this message translates to:
  /// **'Esporta Report'**
  String get exportReport;

  /// No description provided for @exportMonthlyReport.
  ///
  /// In it, this message translates to:
  /// **'Esporta Report Mensile'**
  String get exportMonthlyReport;

  /// No description provided for @exportAnnualReport.
  ///
  /// In it, this message translates to:
  /// **'Esporta Report Annuale'**
  String get exportAnnualReport;

  /// No description provided for @exportFullReport.
  ///
  /// In it, this message translates to:
  /// **'Report Completo'**
  String get exportFullReport;

  /// No description provided for @fullReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Report Spese Completo'**
  String get fullReportTitle;

  /// No description provided for @reportTitleWithPeriod.
  ///
  /// In it, this message translates to:
  /// **'Report Spese - {period}'**
  String reportTitleWithPeriod(Object period);

  /// No description provided for @pdfExportError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante la creazione del PDF.'**
  String get pdfExportError;

  /// No description provided for @noPurchasesToExport.
  ///
  /// In it, this message translates to:
  /// **'Nessun acquisto da esportare per il periodo selezionato.'**
  String get noPurchasesToExport;

  /// No description provided for @filterByDate.
  ///
  /// In it, this message translates to:
  /// **'Filtra per data'**
  String get filterByDate;

  /// No description provided for @clearDateFilter.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi filtro data'**
  String get clearDateFilter;

  /// No description provided for @onlyGlutenFreeFilter.
  ///
  /// In it, this message translates to:
  /// **'Solo Senza Glutine'**
  String get onlyGlutenFreeFilter;

  /// No description provided for @proPriceHistoryTeaser.
  ///
  /// In it, this message translates to:
  /// **'Passa a Pro per vedere la cronologia prezzi!'**
  String get proPriceHistoryTeaser;

  /// No description provided for @discover.
  ///
  /// In it, this message translates to:
  /// **'SCOPRI'**
  String get discover;

  /// No description provided for @glutenWarningDetected.
  ///
  /// In it, this message translates to:
  /// **'Attenzione: questo prodotto potrebbe contenere glutine secondo Open Food Facts.'**
  String get glutenWarningDetected;

  /// No description provided for @addPhoto.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi foto'**
  String get addPhoto;

  /// No description provided for @camera.
  ///
  /// In it, this message translates to:
  /// **'Fotocamera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In it, this message translates to:
  /// **'Galleria'**
  String get gallery;

  /// No description provided for @removePhoto.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi foto'**
  String get removePhoto;

  /// No description provided for @scannerPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Permesso fotocamera negato o non disponibile.'**
  String get scannerPermissionDenied;

  /// No description provided for @toggleFlash.
  ///
  /// In it, this message translates to:
  /// **'Torcia'**
  String get toggleFlash;

  /// No description provided for @switchCamera.
  ///
  /// In it, this message translates to:
  /// **'Cambia fotocamera'**
  String get switchCamera;

  /// No description provided for @storeMatches.
  ///
  /// In it, this message translates to:
  /// **'Negozi trovati'**
  String get storeMatches;

  /// No description provided for @purchaseNotFound.
  ///
  /// In it, this message translates to:
  /// **'Acquisto non trovato o eliminato.'**
  String get purchaseNotFound;

  /// No description provided for @restoreNoPurchasesFound.
  ///
  /// In it, this message translates to:
  /// **'Nessun acquisto precedente trovato da ripristinare.'**
  String get restoreNoPurchasesFound;

  /// No description provided for @purchaseFailed.
  ///
  /// In it, this message translates to:
  /// **'Acquisto non riuscito. Riprova.'**
  String get purchaseFailed;

  /// No description provided for @purchaseSuccess.
  ///
  /// In it, this message translates to:
  /// **'Abbonamento Glufri Pro attivato!'**
  String get purchaseSuccess;

  /// No description provided for @pdfPageOf.
  ///
  /// In it, this message translates to:
  /// **'Pagina {page} di {total}'**
  String pdfPageOf(Object page, Object total);

  /// No description provided for @pdfSummaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo Generale'**
  String get pdfSummaryTitle;

  /// No description provided for @pdfTotalSpent.
  ///
  /// In it, this message translates to:
  /// **'Spesa Totale:'**
  String get pdfTotalSpent;

  /// No description provided for @pdfGlutenFreeSpent.
  ///
  /// In it, this message translates to:
  /// **'Spesa Senza Glutine:'**
  String get pdfGlutenFreeSpent;

  /// No description provided for @pdfOtherSpent.
  ///
  /// In it, this message translates to:
  /// **'Spesa Altro:'**
  String get pdfOtherSpent;

  /// No description provided for @pdfPurchaseTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale Acquisto: {amount}'**
  String pdfPurchaseTotal(Object amount);

  /// No description provided for @pdfColProduct.
  ///
  /// In it, this message translates to:
  /// **'Prodotto'**
  String get pdfColProduct;

  /// No description provided for @pdfColQty.
  ///
  /// In it, this message translates to:
  /// **'Q.tà'**
  String get pdfColQty;

  /// No description provided for @pdfColUnitPrice.
  ///
  /// In it, this message translates to:
  /// **'P. Unitario'**
  String get pdfColUnitPrice;

  /// No description provided for @pdfColSubtotal.
  ///
  /// In it, this message translates to:
  /// **'Subtotale'**
  String get pdfColSubtotal;

  /// No description provided for @offlineAuthRequired.
  ///
  /// In it, this message translates to:
  /// **'Questa operazione richiede una connessione Internet.'**
  String get offlineAuthRequired;

  /// No description provided for @offlineFeatureUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Funzionalità non disponibile offline.'**
  String get offlineFeatureUnavailable;

  /// No description provided for @productDetails.
  ///
  /// In it, this message translates to:
  /// **'Dettagli prodotto'**
  String get productDetails;

  /// No description provided for @helpAndSupport.
  ///
  /// In it, this message translates to:
  /// **'Aiuto e Supporto'**
  String get helpAndSupport;

  /// No description provided for @noResultsFound.
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato trovato.'**
  String get noResultsFound;

  /// No description provided for @budgetRemainingAmount.
  ///
  /// In it, this message translates to:
  /// **'Rimangono {amount} €'**
  String budgetRemainingAmount(String amount);

  /// No description provided for @budgetExceededAmount.
  ///
  /// In it, this message translates to:
  /// **'Sforato di {amount} €'**
  String budgetExceededAmount(String amount);

  /// No description provided for @budgetApproachingWarning.
  ///
  /// In it, this message translates to:
  /// **'Attenzione: hai quasi raggiunto il limite del budget mensile.'**
  String get budgetApproachingWarning;

  /// No description provided for @budgetExceededWarning.
  ///
  /// In it, this message translates to:
  /// **'Attenzione: hai superato il budget mensile!'**
  String get budgetExceededWarning;

  /// No description provided for @budgetNotSetHint.
  ///
  /// In it, this message translates to:
  /// **'Imposta un limite mensile qui sotto per monitorare le tue spese in tempo reale.'**
  String get budgetNotSetHint;

  /// No description provided for @budgetCopyPreviousMonth.
  ///
  /// In it, this message translates to:
  /// **'Copia dal mese scorso'**
  String get budgetCopyPreviousMonth;

  /// No description provided for @budgetCleared.
  ///
  /// In it, this message translates to:
  /// **'Budget azzerato.'**
  String get budgetCleared;

  /// No description provided for @budgetClearAction.
  ///
  /// In it, this message translates to:
  /// **'Azzera'**
  String get budgetClearAction;

  /// No description provided for @budgetCurrentMonthAction.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get budgetCurrentMonthAction;

  /// No description provided for @budgetPurchasesCount.
  ///
  /// In it, this message translates to:
  /// **'{count} acquisti nel mese'**
  String budgetPurchasesCount(int count);

  /// No description provided for @budgetExceededOnSave.
  ///
  /// In it, this message translates to:
  /// **'Acquisto salvato! Attenzione: budget mensile superato di {amount} €.'**
  String budgetExceededOnSave(String amount);

  /// No description provided for @faqSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca una domanda...'**
  String get faqSearchHint;

  /// No description provided for @faqLoadError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricare le FAQ.'**
  String get faqLoadError;

  /// No description provided for @faqNoResults.
  ///
  /// In it, this message translates to:
  /// **'Nessuna risposta trovata.'**
  String get faqNoResults;

  /// No description provided for @faqNotFoundPrompt.
  ///
  /// In it, this message translates to:
  /// **'Non hai trovato la risposta?'**
  String get faqNotFoundPrompt;

  /// No description provided for @contactSupport.
  ///
  /// In it, this message translates to:
  /// **'Contatta il supporto'**
  String get contactSupport;

  /// No description provided for @reportIssueTitle.
  ///
  /// In it, this message translates to:
  /// **'Contatta il Supporto'**
  String get reportIssueTitle;

  /// No description provided for @reportIssueCategoryPrompt.
  ///
  /// In it, this message translates to:
  /// **'Scegli una categoria per aiutarci a capire meglio il problema.'**
  String get reportIssueCategoryPrompt;

  /// No description provided for @reportCategoryTechnical.
  ///
  /// In it, this message translates to:
  /// **'Problema tecnico'**
  String get reportCategoryTechnical;

  /// No description provided for @reportCategoryFeature.
  ///
  /// In it, this message translates to:
  /// **'Domanda su una funzionalità'**
  String get reportCategoryFeature;

  /// No description provided for @reportCategorySuggestion.
  ///
  /// In it, this message translates to:
  /// **'Suggerimento'**
  String get reportCategorySuggestion;

  /// No description provided for @reportCategoryOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get reportCategoryOther;

  /// No description provided for @reportIssueDescriptionPrompt.
  ///
  /// In it, this message translates to:
  /// **'Descrivi il tuo problema o suggerimento nel dettaglio.'**
  String get reportIssueDescriptionPrompt;

  /// No description provided for @reportIssueDescriptionHint.
  ///
  /// In it, this message translates to:
  /// **'Più dettagli fornisci, meglio potremo aiutarti...'**
  String get reportIssueDescriptionHint;

  /// No description provided for @reportIssueAttachDebug.
  ///
  /// In it, this message translates to:
  /// **'Allega informazioni di debug'**
  String get reportIssueAttachDebug;

  /// No description provided for @reportIssueAttachDebugSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Aiuta a risolvere il problema più velocemente.'**
  String get reportIssueAttachDebugSubtitle;

  /// No description provided for @reportIssueSendButton.
  ///
  /// In it, this message translates to:
  /// **'Invia segnalazione via email'**
  String get reportIssueSendButton;

  /// No description provided for @reportIssueEmailError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire l\'app di posta. Contattaci a {email}'**
  String reportIssueEmailError(String email);

  /// No description provided for @reportIssueEmailBodyIntro.
  ///
  /// In it, this message translates to:
  /// **'Descrivi qui il tuo problema o suggerimento:'**
  String get reportIssueEmailBodyIntro;

  /// No description provided for @reportIssueEmailSubject.
  ///
  /// In it, this message translates to:
  /// **'Supporto Glufri: [{category}]'**
  String reportIssueEmailSubject(String category);

  /// No description provided for @reportIssueDebugNotice.
  ///
  /// In it, this message translates to:
  /// **'Non modificare le informazioni tecniche sottostanti.'**
  String get reportIssueDebugNotice;

  /// No description provided for @settingsInfoSection.
  ///
  /// In it, this message translates to:
  /// **'Informazioni e Privacy'**
  String get settingsInfoSection;

  /// No description provided for @settingsPrivacyPreferences.
  ///
  /// In it, this message translates to:
  /// **'Preferenze privacy annunci'**
  String get settingsPrivacyPreferences;

  /// No description provided for @settingsPrivacyPreferencesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Gestisci il consenso GDPR per Google AdMob.'**
  String get settingsPrivacyPreferencesSubtitle;

  /// No description provided for @privacyPreferencesUpdated.
  ///
  /// In it, this message translates to:
  /// **'Preferenze privacy aggiornate.'**
  String get privacyPreferencesUpdated;

  /// No description provided for @privacyPreferencesUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Le preferenze privacy annunci non sono richieste o non sono disponibili al momento.'**
  String get privacyPreferencesUnavailable;

  /// No description provided for @aboutAppTitle.
  ///
  /// In it, this message translates to:
  /// **'Info su Glufri'**
  String get aboutAppTitle;

  /// No description provided for @aboutAppDescription.
  ///
  /// In it, this message translates to:
  /// **'Traccia facilmente i tuoi acquisti senza glutine, budget mensili, liste della spesa e prodotti preferiti.'**
  String get aboutAppDescription;

  /// No description provided for @appVersionLabel.
  ///
  /// In it, this message translates to:
  /// **'Versione {version}'**
  String appVersionLabel(String version);

  /// No description provided for @openSourceLicenses.
  ///
  /// In it, this message translates to:
  /// **'Licenze open-source'**
  String get openSourceLicenses;

  /// No description provided for @openFoodFactsAttributionTitle.
  ///
  /// In it, this message translates to:
  /// **'Attribuzione Open Food Facts'**
  String get openFoodFactsAttributionTitle;

  /// No description provided for @openFoodFactsAttributionBody.
  ///
  /// In it, this message translates to:
  /// **'I dati sui prodotti alimentari provengono dal database aperto Open Food Facts (licenza ODbL).'**
  String get openFoodFactsAttributionBody;

  /// No description provided for @openFoodFactsVisit.
  ///
  /// In it, this message translates to:
  /// **'Visita Open Food Facts'**
  String get openFoodFactsVisit;

  /// No description provided for @productProcessingNova.
  ///
  /// In it, this message translates to:
  /// **'Processazione (NOVA)'**
  String get productProcessingNova;

  /// No description provided for @productIngredients.
  ///
  /// In it, this message translates to:
  /// **'Ingredienti'**
  String get productIngredients;

  /// No description provided for @productAllergens.
  ///
  /// In it, this message translates to:
  /// **'Allergeni'**
  String get productAllergens;

  /// No description provided for @notAvailableShort.
  ///
  /// In it, this message translates to:
  /// **'N/D'**
  String get notAvailableShort;

  /// No description provided for @novaGroup1.
  ///
  /// In it, this message translates to:
  /// **'Non processato'**
  String get novaGroup1;

  /// No description provided for @novaGroup2.
  ///
  /// In it, this message translates to:
  /// **'Poco processato'**
  String get novaGroup2;

  /// No description provided for @novaGroup3.
  ///
  /// In it, this message translates to:
  /// **'Processato'**
  String get novaGroup3;

  /// No description provided for @novaGroup4.
  ///
  /// In it, this message translates to:
  /// **'Ultra-processato'**
  String get novaGroup4;

  /// No description provided for @savedStoresTitle.
  ///
  /// In it, this message translates to:
  /// **'Supermercati salvati'**
  String get savedStoresTitle;

  /// No description provided for @addStore.
  ///
  /// In it, this message translates to:
  /// **'Nuovo supermercato'**
  String get addStore;

  /// No description provided for @editStore.
  ///
  /// In it, this message translates to:
  /// **'Modifica supermercato'**
  String get editStore;

  /// No description provided for @noSavedStores.
  ///
  /// In it, this message translates to:
  /// **'Nessun supermercato salvato.\nAggiungi un punto vendita per richiamarlo velocemente con tutti i suoi dati.'**
  String get noSavedStores;

  /// No description provided for @storeSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca supermercato o città...'**
  String get storeSearchHint;

  /// No description provided for @storeSaved.
  ///
  /// In it, this message translates to:
  /// **'Supermercato salvato.'**
  String get storeSaved;

  /// No description provided for @storeDeleted.
  ///
  /// In it, this message translates to:
  /// **'\'{name}\' rimosso dai supermercati.'**
  String storeDeleted(String name);

  /// No description provided for @storeDuplicateWarning.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un supermercato con questo nome.'**
  String get storeDuplicateWarning;

  /// No description provided for @storeNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome insegna / supermercato'**
  String get storeNameLabel;

  /// No description provided for @storeBusinessName.
  ///
  /// In it, this message translates to:
  /// **'Ragione sociale (opzionale)'**
  String get storeBusinessName;

  /// No description provided for @storeVatNumber.
  ///
  /// In it, this message translates to:
  /// **'Partita IVA (opzionale)'**
  String get storeVatNumber;

  /// No description provided for @storeAddress.
  ///
  /// In it, this message translates to:
  /// **'Indirizzo / Via (opzionale)'**
  String get storeAddress;

  /// No description provided for @storeCity.
  ///
  /// In it, this message translates to:
  /// **'Città'**
  String get storeCity;

  /// No description provided for @storePostalCode.
  ///
  /// In it, this message translates to:
  /// **'CAP'**
  String get storePostalCode;

  /// No description provided for @storeProvince.
  ///
  /// In it, this message translates to:
  /// **'Provincia'**
  String get storeProvince;

  /// No description provided for @storeCountry.
  ///
  /// In it, this message translates to:
  /// **'Nazione'**
  String get storeCountry;

  /// No description provided for @storePhone.
  ///
  /// In it, this message translates to:
  /// **'Telefono (opzionale)'**
  String get storePhone;

  /// No description provided for @storeNotes.
  ///
  /// In it, this message translates to:
  /// **'Note (opzionale)'**
  String get storeNotes;

  /// No description provided for @storeCoordinates.
  ///
  /// In it, this message translates to:
  /// **'Coordinate GPS (opzionale)'**
  String get storeCoordinates;

  /// No description provided for @storeUseCurrentLocation.
  ///
  /// In it, this message translates to:
  /// **'Usa posizione attuale'**
  String get storeUseCurrentLocation;

  /// No description provided for @storeLocationCaptured.
  ///
  /// In it, this message translates to:
  /// **'Posizione acquisita.'**
  String get storeLocationCaptured;

  /// No description provided for @storeNearbyTitle.
  ///
  /// In it, this message translates to:
  /// **'Vicino a te:'**
  String get storeNearbyTitle;

  /// No description provided for @storeNearbyLoading.
  ///
  /// In it, this message translates to:
  /// **'Ricerca supermercati vicini...'**
  String get storeNearbyLoading;

  /// No description provided for @storeNearbyNoneFound.
  ///
  /// In it, this message translates to:
  /// **'Nessun supermercato trovato nelle vicinanze.'**
  String get storeNearbyNoneFound;

  /// No description provided for @storeNearbyButtonTooltip.
  ///
  /// In it, this message translates to:
  /// **'Suggerisci supermercati vicini (GPS)'**
  String get storeNearbyButtonTooltip;

  /// No description provided for @storeLocationPermissionDenied.
  ///
  /// In it, this message translates to:
  /// **'Permesso posizione negato. Puoi comunque inserire il supermercato manualmente.'**
  String get storeLocationPermissionDenied;

  /// No description provided for @storeLocationServiceDisabled.
  ///
  /// In it, this message translates to:
  /// **'Attiva il GPS per cercare i supermercati vicini.'**
  String get storeLocationServiceDisabled;

  /// No description provided for @storeSaveOptionalTooltip.
  ///
  /// In it, this message translates to:
  /// **'Salva o modifica scheda supermercato'**
  String get storeSaveOptionalTooltip;

  /// No description provided for @storeDistanceMeters.
  ///
  /// In it, this message translates to:
  /// **'{meters} m'**
  String storeDistanceMeters(int meters);

  /// No description provided for @storeSavedBadge.
  ///
  /// In it, this message translates to:
  /// **'Salvato'**
  String get storeSavedBadge;

  /// No description provided for @storeFromHistoryBadge.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get storeFromHistoryBadge;

  /// No description provided for @receiptTitle.
  ///
  /// In it, this message translates to:
  /// **'Scontrino'**
  String get receiptTitle;

  /// No description provided for @receiptAddPhoto.
  ///
  /// In it, this message translates to:
  /// **'Allega foto scontrino'**
  String get receiptAddPhoto;

  /// No description provided for @receiptAttached.
  ///
  /// In it, this message translates to:
  /// **'Scontrino allegato'**
  String get receiptAttached;

  /// No description provided for @receiptReplacePhoto.
  ///
  /// In it, this message translates to:
  /// **'Sostituisci scontrino'**
  String get receiptReplacePhoto;

  /// No description provided for @receiptRemovePhoto.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi scontrino'**
  String get receiptRemovePhoto;

  /// No description provided for @receiptViewFullScreen.
  ///
  /// In it, this message translates to:
  /// **'Visualizza scontrino'**
  String get receiptViewFullScreen;

  /// No description provided for @storeFilterHistoryTooltip.
  ///
  /// In it, this message translates to:
  /// **'Mostra spese in questo supermercato'**
  String get storeFilterHistoryTooltip;

  /// No description provided for @storeStatsSummary.
  ///
  /// In it, this message translates to:
  /// **'{count} spese · {total} €'**
  String storeStatsSummary(int count, String total);

  /// No description provided for @storeSaveDetailsButton.
  ///
  /// In it, this message translates to:
  /// **'Salva scheda supermercato'**
  String get storeSaveDetailsButton;

  /// No description provided for @storeEditDetailsTooltip.
  ///
  /// In it, this message translates to:
  /// **'Modifica scheda supermercato'**
  String get storeEditDetailsTooltip;

  /// No description provided for @celiacVoucherTitle.
  ///
  /// In it, this message translates to:
  /// **'Modalità Buono Celiachia (ASL/SSN)'**
  String get celiacVoucherTitle;

  /// No description provided for @celiacVoucherSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Imposta rapidamente il tetto mensile erogabile per il senza glutine (D.M. 10 agosto 2018).'**
  String get celiacVoucherSubtitle;

  /// No description provided for @celiacVoucherShort.
  ///
  /// In it, this message translates to:
  /// **'Buono Celiachia'**
  String get celiacVoucherShort;

  /// No description provided for @celiacVoucherActiveLabel.
  ///
  /// In it, this message translates to:
  /// **'Buono Celiachia (Senza Glutine)'**
  String get celiacVoucherActiveLabel;

  /// No description provided for @celiacVoucherPresetApplied.
  ///
  /// In it, this message translates to:
  /// **'Buono Celiachia impostato a {amount} €'**
  String celiacVoucherPresetApplied(String amount);

  /// No description provided for @celiacVoucherAge6m5y.
  ///
  /// In it, this message translates to:
  /// **'6m–5a'**
  String get celiacVoucherAge6m5y;

  /// No description provided for @celiacVoucherAge6_9.
  ///
  /// In it, this message translates to:
  /// **'6–9a'**
  String get celiacVoucherAge6_9;

  /// No description provided for @celiacVoucherAge10_13M.
  ///
  /// In it, this message translates to:
  /// **'10–13a M'**
  String get celiacVoucherAge10_13M;

  /// No description provided for @celiacVoucherAge10_13F.
  ///
  /// In it, this message translates to:
  /// **'10–13a F'**
  String get celiacVoucherAge10_13F;

  /// No description provided for @celiacVoucherAge14_17M.
  ///
  /// In it, this message translates to:
  /// **'14–17a M'**
  String get celiacVoucherAge14_17M;

  /// No description provided for @celiacVoucherAge14_17F.
  ///
  /// In it, this message translates to:
  /// **'14–17a F'**
  String get celiacVoucherAge14_17F;

  /// No description provided for @celiacVoucherAge18_59M.
  ///
  /// In it, this message translates to:
  /// **'18–59a M'**
  String get celiacVoucherAge18_59M;

  /// No description provided for @celiacVoucherAge18_59F.
  ///
  /// In it, this message translates to:
  /// **'18–59a F'**
  String get celiacVoucherAge18_59F;

  /// No description provided for @celiacVoucherAge60M.
  ///
  /// In it, this message translates to:
  /// **'60+ M'**
  String get celiacVoucherAge60M;

  /// No description provided for @celiacVoucherAge60F.
  ///
  /// In it, this message translates to:
  /// **'60+ F'**
  String get celiacVoucherAge60F;

  /// No description provided for @statisticsTitle.
  ///
  /// In it, this message translates to:
  /// **'Statistiche'**
  String get statisticsTitle;

  /// No description provided for @statisticsRange6Months.
  ///
  /// In it, this message translates to:
  /// **'6 mesi'**
  String get statisticsRange6Months;

  /// No description provided for @statisticsRange12Months.
  ///
  /// In it, this message translates to:
  /// **'12 mesi'**
  String get statisticsRange12Months;

  /// No description provided for @statisticsTotalPeriod.
  ///
  /// In it, this message translates to:
  /// **'Totale periodo'**
  String get statisticsTotalPeriod;

  /// No description provided for @statisticsAverageTicket.
  ///
  /// In it, this message translates to:
  /// **'Media a spesa'**
  String get statisticsAverageTicket;

  /// No description provided for @statisticsAverageMonthly.
  ///
  /// In it, this message translates to:
  /// **'Media mensile'**
  String get statisticsAverageMonthly;

  /// No description provided for @statisticsMonthlyTrend.
  ///
  /// In it, this message translates to:
  /// **'Andamento mensile'**
  String get statisticsMonthlyTrend;

  /// No description provided for @statisticsMonthlyHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca una barra per vedere il dettaglio del mese.'**
  String get statisticsMonthlyHint;

  /// No description provided for @statisticsBreakdownTitle.
  ///
  /// In it, this message translates to:
  /// **'Senza Glutine vs Altro'**
  String get statisticsBreakdownTitle;

  /// No description provided for @statisticsTopStoresTitle.
  ///
  /// In it, this message translates to:
  /// **'Classifica supermercati'**
  String get statisticsTopStoresTitle;

  /// No description provided for @statisticsNoData.
  ///
  /// In it, this message translates to:
  /// **'Nessun acquisto nel periodo selezionato.'**
  String get statisticsNoData;

  /// No description provided for @statisticsPurchasesShort.
  ///
  /// In it, this message translates to:
  /// **'{count} spese'**
  String statisticsPurchasesShort(int count);

  /// No description provided for @statisticsGfShare.
  ///
  /// In it, this message translates to:
  /// **'{percent}% SG'**
  String statisticsGfShare(String percent);

  /// No description provided for @statisticsAverageShort.
  ///
  /// In it, this message translates to:
  /// **'Media {amount} €'**
  String statisticsAverageShort(String amount);

  /// No description provided for @statisticsUnnamedStore.
  ///
  /// In it, this message translates to:
  /// **'Supermercato non specificato'**
  String get statisticsUnnamedStore;

  /// No description provided for @statisticsOpenTooltip.
  ///
  /// In it, this message translates to:
  /// **'Apri statistiche'**
  String get statisticsOpenTooltip;

  /// No description provided for @receiptCropTitle.
  ///
  /// In it, this message translates to:
  /// **'Ritaglia scontrino'**
  String get receiptCropTitle;

  /// No description provided for @receiptCropHint.
  ///
  /// In it, this message translates to:
  /// **'Trascina i 4 angoli per allineare lo scontrino.'**
  String get receiptCropHint;

  /// No description provided for @receiptApplyCrop.
  ///
  /// In it, this message translates to:
  /// **'Applica ritaglio'**
  String get receiptApplyCrop;

  /// No description provided for @receiptAdjustCorners.
  ///
  /// In it, this message translates to:
  /// **'Modifica angoli'**
  String get receiptAdjustCorners;

  /// No description provided for @receiptSaveCropped.
  ///
  /// In it, this message translates to:
  /// **'Salva scontrino'**
  String get receiptSaveCropped;

  /// No description provided for @receiptRotateTooltip.
  ///
  /// In it, this message translates to:
  /// **'Ruota 90°'**
  String get receiptRotateTooltip;

  /// No description provided for @receiptAutoDetectTooltip.
  ///
  /// In it, this message translates to:
  /// **'Rileva angoli automaticamente'**
  String get receiptAutoDetectTooltip;

  /// No description provided for @receiptFullImageTooltip.
  ///
  /// In it, this message translates to:
  /// **'Usa immagine intera'**
  String get receiptFullImageTooltip;

  /// No description provided for @receiptFilterOriginal.
  ///
  /// In it, this message translates to:
  /// **'Originale'**
  String get receiptFilterOriginal;

  /// No description provided for @receiptFilterEnhanced.
  ///
  /// In it, this message translates to:
  /// **'Migliorato'**
  String get receiptFilterEnhanced;

  /// No description provided for @receiptFilterBw.
  ///
  /// In it, this message translates to:
  /// **'B/N'**
  String get receiptFilterBw;

  /// No description provided for @receiptCropAction.
  ///
  /// In it, this message translates to:
  /// **'Ritaglia / Raddrizza'**
  String get receiptCropAction;

  /// No description provided for @receiptUpdated.
  ///
  /// In it, this message translates to:
  /// **'Scontrino aggiornato.'**
  String get receiptUpdated;

  /// No description provided for @receiptProcessing.
  ///
  /// In it, this message translates to:
  /// **'Elaborazione scontrino...'**
  String get receiptProcessing;

  /// No description provided for @settingsCountry.
  ///
  /// In it, this message translates to:
  /// **'Paese / Regione'**
  String get settingsCountry;

  /// No description provided for @settingsCountryAuto.
  ///
  /// In it, this message translates to:
  /// **'Automatico'**
  String get settingsCountryAuto;

  /// No description provided for @settingsCountryItaly.
  ///
  /// In it, this message translates to:
  /// **'Italia'**
  String get settingsCountryItaly;

  /// No description provided for @settingsCountryOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get settingsCountryOther;

  /// No description provided for @celiacVoucherConfigure.
  ///
  /// In it, this message translates to:
  /// **'Configura'**
  String get celiacVoucherConfigure;

  /// No description provided for @celiacVoucherSheetTitle.
  ///
  /// In it, this message translates to:
  /// **'Configura Buono Celiachia (SSN/ASL)'**
  String get celiacVoucherSheetTitle;

  /// No description provided for @celiacVoucherSheetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Limiti mensili ufficiali D.M. 10 agosto 2018 (Italia).'**
  String get celiacVoucherSheetSubtitle;

  /// No description provided for @celiacVoucherAgeGroupLabel.
  ///
  /// In it, this message translates to:
  /// **'Fascia d\'età'**
  String get celiacVoucherAgeGroupLabel;

  /// No description provided for @celiacVoucherGenderLabel.
  ///
  /// In it, this message translates to:
  /// **'Sesso'**
  String get celiacVoucherGenderLabel;

  /// No description provided for @celiacVoucherGenderMale.
  ///
  /// In it, this message translates to:
  /// **'Uomo'**
  String get celiacVoucherGenderMale;

  /// No description provided for @celiacVoucherGenderFemale.
  ///
  /// In it, this message translates to:
  /// **'Donna'**
  String get celiacVoucherGenderFemale;

  /// No description provided for @celiacVoucherMonthlyCapLabel.
  ///
  /// In it, this message translates to:
  /// **'Tetto mensile erogabile'**
  String get celiacVoucherMonthlyCapLabel;

  /// No description provided for @celiacVoucherPerMonth.
  ///
  /// In it, this message translates to:
  /// **'/mese'**
  String get celiacVoucherPerMonth;

  /// No description provided for @celiacVoucherAutoApplyTitle.
  ///
  /// In it, this message translates to:
  /// **'Applica automaticamente ogni mese'**
  String get celiacVoucherAutoApplyTitle;

  /// No description provided for @celiacVoucherAutoApplySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Usa questo tetto per i nuovi mesi senza doverlo reimpostare.'**
  String get celiacVoucherAutoApplySubtitle;

  /// No description provided for @celiacVoucherAutoBadge.
  ///
  /// In it, this message translates to:
  /// **'Auto ogni mese'**
  String get celiacVoucherAutoBadge;

  /// No description provided for @celiacVoucherSaveAndApply.
  ///
  /// In it, this message translates to:
  /// **'Salva e applica'**
  String get celiacVoucherSaveAndApply;

  /// No description provided for @celiacVoucherDisable.
  ///
  /// In it, this message translates to:
  /// **'Disattiva'**
  String get celiacVoucherDisable;

  /// No description provided for @celiacVoucherCompactSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Tetto mensile SSN/ASL (Italia)'**
  String get celiacVoucherCompactSubtitle;

  /// No description provided for @receiptZoomInTooltip.
  ///
  /// In it, this message translates to:
  /// **'Ingrandisci'**
  String get receiptZoomInTooltip;

  /// No description provided for @receiptZoomOutTooltip.
  ///
  /// In it, this message translates to:
  /// **'Riduci zoom'**
  String get receiptZoomOutTooltip;

  /// No description provided for @receiptZoomResetTooltip.
  ///
  /// In it, this message translates to:
  /// **'Ripristina zoom 1×'**
  String get receiptZoomResetTooltip;

  /// No description provided for @receiptShareTooltip.
  ///
  /// In it, this message translates to:
  /// **'Condividi scontrino'**
  String get receiptShareTooltip;

  /// No description provided for @receiptZoomHint.
  ///
  /// In it, this message translates to:
  /// **'Doppio tap per ingrandire · Pizzica fino a 6×'**
  String get receiptZoomHint;

  /// No description provided for @receiptAlreadyEnhancedNote.
  ///
  /// In it, this message translates to:
  /// **'Miglioramento già applicato su questo scontrino.'**
  String get receiptAlreadyEnhancedNote;

  /// No description provided for @upsellValueTagline.
  ///
  /// In it, this message translates to:
  /// **'Meno di 2 pacchi di pasta senza glutine all\'anno.'**
  String get upsellValueTagline;

  /// No description provided for @upsellPlanYearly.
  ///
  /// In it, this message translates to:
  /// **'Annuale'**
  String get upsellPlanYearly;

  /// No description provided for @upsellPlanYearlySub.
  ///
  /// In it, this message translates to:
  /// **'Rinnovo automatico annuale, disdicibile quando vuoi.'**
  String get upsellPlanYearlySub;

  /// No description provided for @upsellPlanLifetime.
  ///
  /// In it, this message translates to:
  /// **'Per sempre'**
  String get upsellPlanLifetime;

  /// No description provided for @upsellPlanLifetimeSub.
  ///
  /// In it, this message translates to:
  /// **'Pagamento unico · Nessun rinnovo.'**
  String get upsellPlanLifetimeSub;

  /// No description provided for @upsellBestValueBadge.
  ///
  /// In it, this message translates to:
  /// **'Più scelto'**
  String get upsellBestValueBadge;

  /// No description provided for @upsellPerYear.
  ///
  /// In it, this message translates to:
  /// **'/anno'**
  String get upsellPerYear;

  /// No description provided for @upsellOneTime.
  ///
  /// In it, this message translates to:
  /// **'una tantum'**
  String get upsellOneTime;

  /// No description provided for @upsellContinueWithPrice.
  ///
  /// In it, this message translates to:
  /// **'Continua · {price}'**
  String upsellContinueWithPrice(String price);

  /// No description provided for @upsellRenewalDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'L\'abbonamento annuale si rinnova automaticamente salvo disdetta almeno 24 ore prima della scadenza nelle impostazioni dello store.'**
  String get upsellRenewalDisclaimer;

  /// No description provided for @upsellLifetimeDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Pagamento unico: sblocca Glufri Pro per sempre senza alcun addebito ricorrente.'**
  String get upsellLifetimeDisclaimer;

  /// No description provided for @upsellTermsOfUse.
  ///
  /// In it, this message translates to:
  /// **'Termini d\'uso'**
  String get upsellTermsOfUse;

  /// No description provided for @upsellUpgradeBanner.
  ///
  /// In it, this message translates to:
  /// **'Passa a Glufri Pro'**
  String get upsellUpgradeBanner;

  /// No description provided for @upsellUpgradeBannerSub.
  ///
  /// In it, this message translates to:
  /// **'Zero pubblicità, backup cloud, liste e preferiti illimitati.'**
  String get upsellUpgradeBannerSub;

  /// No description provided for @rewardedUnlockExportTitle.
  ///
  /// In it, this message translates to:
  /// **'Esporta gratis questo report'**
  String get rewardedUnlockExportTitle;

  /// No description provided for @rewardedUnlockExportBody.
  ///
  /// In it, this message translates to:
  /// **'Guarda un breve video per sbloccare gratuitamente l\'esportazione PDF/CSV, oppure passa a Glufri Pro per esportazioni illimitate senza attese.'**
  String get rewardedUnlockExportBody;

  /// No description provided for @rewardedUnlockHistoryTitle.
  ///
  /// In it, this message translates to:
  /// **'Sblocca Cronologia Prezzi (24h)'**
  String get rewardedUnlockHistoryTitle;

  /// No description provided for @rewardedUnlockHistoryBody.
  ///
  /// In it, this message translates to:
  /// **'Guarda un breve video per accedere gratuitamente a cronologia prezzi e dettagli Open Food Facts per 24 ore, oppure passa a Glufri Pro.'**
  String get rewardedUnlockHistoryBody;

  /// No description provided for @rewardedWatchVideoAction.
  ///
  /// In it, this message translates to:
  /// **'Guarda breve video'**
  String get rewardedWatchVideoAction;

  /// No description provided for @rewardedAdUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Video non disponibile al momento. Riprova tra poco o passa a Pro.'**
  String get rewardedAdUnavailable;

  /// No description provided for @rewardedHistoryUnlocked.
  ///
  /// In it, this message translates to:
  /// **'Cronologia prezzi sbloccata per 24 ore!'**
  String get rewardedHistoryUnlocked;

  /// No description provided for @freeLimitListsTitle.
  ///
  /// In it, this message translates to:
  /// **'Limite liste raggiunto'**
  String get freeLimitListsTitle;

  /// No description provided for @freeLimitListsBody.
  ///
  /// In it, this message translates to:
  /// **'Il piano gratuito include 1 lista della spesa. Passa a Glufri Pro per crearne quante ne vuoi.'**
  String get freeLimitListsBody;

  /// No description provided for @freeLimitFavoritesTitle.
  ///
  /// In it, this message translates to:
  /// **'Limite preferiti raggiunto'**
  String get freeLimitFavoritesTitle;

  /// No description provided for @freeLimitFavoritesBody.
  ///
  /// In it, this message translates to:
  /// **'Il piano gratuito include fino a 15 prodotti preferiti. Passa a Glufri Pro per preferiti illimitati.'**
  String get freeLimitFavoritesBody;

  /// No description provided for @statsProLocked12Months.
  ///
  /// In it, this message translates to:
  /// **'Le statistiche a 12 mesi sono incluse in Glufri Pro.'**
  String get statsProLocked12Months;

  /// No description provided for @tableValueFree1.
  ///
  /// In it, this message translates to:
  /// **'1'**
  String get tableValueFree1;

  /// No description provided for @tableValueFree15.
  ///
  /// In it, this message translates to:
  /// **'15'**
  String get tableValueFree15;

  /// No description provided for @tableValueVideo.
  ///
  /// In it, this message translates to:
  /// **'Video'**
  String get tableValueVideo;

  /// No description provided for @tableValueVideo24h.
  ///
  /// In it, this message translates to:
  /// **'24h Video'**
  String get tableValueVideo24h;

  /// No description provided for @tableValue6m.
  ///
  /// In it, this message translates to:
  /// **'6 mesi'**
  String get tableValue6m;

  /// No description provided for @tableValue12m.
  ///
  /// In it, this message translates to:
  /// **'12 mesi'**
  String get tableValue12m;

  /// No description provided for @tableValueZeroAds.
  ///
  /// In it, this message translates to:
  /// **'Zero'**
  String get tableValueZeroAds;

  /// No description provided for @tableValueUnlimited.
  ///
  /// In it, this message translates to:
  /// **'∞'**
  String get tableValueUnlimited;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

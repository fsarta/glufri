// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get add => 'Add';

  @override
  String get appName => 'Glufri';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get continueAction => 'CONTINUE';

  @override
  String get create => 'Create';

  @override
  String get delete => 'Delete';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get edit => 'Edit';

  @override
  String get loading => 'Loading...';

  @override
  String get or => 'or';

  @override
  String get price => 'Price';

  @override
  String get productName => 'Product Name';

  @override
  String get quantity => 'Quantity';

  @override
  String get save => 'Save';

  @override
  String get skip => 'Skip';

  @override
  String get start => 'Start';

  @override
  String get store => 'Store';

  @override
  String get total => 'Total';

  @override
  String get unit => 'Unit';

  @override
  String get undoAction => 'UNDO';

  @override
  String get update => 'Update';

  @override
  String get favoriteProducts => 'Favorite Products';

  @override
  String get forgotPasswordScreenTitle => 'Recover Password';

  @override
  String get monthlyBudget => 'Monthly Budget';

  @override
  String get purchaseHistory => 'Purchase History';

  @override
  String get scanBarcodeTitle => 'Scan EAN-13';

  @override
  String get settings => 'Settings';

  @override
  String get shoppingLists => 'Shopping Lists';

  @override
  String get shoppingListsScreenTitle => 'Shopping Lists';

  @override
  String get onboardingScanBody =>
      'Use the camera to scan product barcodes and add them to your cart.';

  @override
  String get onboardingScanTitle => 'Scan and Add';

  @override
  String get onboardingTrackBody =>
      'Save your purchases and view the history to analyze your spending.';

  @override
  String get onboardingTrackTitle => 'Keep Everything Under Control';

  @override
  String get onboardingWelcomeBody =>
      'Your app to track gluten-free purchases quickly and easily.';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Glufri!';

  @override
  String get account => 'Account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Login';

  @override
  String get alreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get email => 'Email';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordInstruction =>
      'Enter the email associated with your account. We\'ll send you a link to reset your password.';

  @override
  String get forgotPasswordSubtitle =>
      'No problem! Enter your email and we\'ll help you out.';

  @override
  String get forgotPasswordTitle => 'Forgot Password?';

  @override
  String get googleLoginFailed => 'Google login failed. Please try again.';

  @override
  String get invalidEmailError => 'Please enter a valid email.';

  @override
  String loggedInAs(String email) {
    return 'Logged in as $email';
  }

  @override
  String get login => 'Login';

  @override
  String get loginAction => 'LOGIN';

  @override
  String get loginError => 'Invalid email or password. Please try again.';

  @override
  String get loginToSaveData => 'Log in to save your data';

  @override
  String get loginSubtitle => 'Login to your account to continue.';

  @override
  String get loginSuccess => 'Welcome!';

  @override
  String get loginWelcome => 'Welcome Back!';

  @override
  String get loginWithGoogle => 'Login with Google';

  @override
  String get logoutSuccess => 'Logged out successfully.';

  @override
  String get noAccount => 'Don\'t have an account? Sign up';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get password => 'Password';

  @override
  String get passwordLengthError =>
      'The password must be at least 6 characters long.';

  @override
  String get passwordsDoNotMatchError => 'Passwords do not match.';

  @override
  String get resetEmailError =>
      'Error sending the email. The address may not be valid.';

  @override
  String get resetEmailSuccess =>
      'Recovery email sent successfully! Check your inbox.';

  @override
  String get sendResetEmail => 'SEND RESET EMAIL';

  @override
  String get signup => 'Sign up';

  @override
  String get signupAction => 'SIGN UP';

  @override
  String get signupError =>
      'Error during signup. Please try again. (e.g., the email might already be in use)';

  @override
  String get signupSubtitle => 'Create an account to save your data';

  @override
  String get signupTitle => 'Create your account';

  @override
  String get user => 'User';

  @override
  String get userGuest => 'Guest User';

  @override
  String get addItem => 'Add Item';

  @override
  String get addProductToStart => 'Add a product to get started.';

  @override
  String andMoreProducts(int count) {
    return '... and $count more products.';
  }

  @override
  String get atStore => 'at';

  @override
  String get barcodeOptional => 'Barcode (Optional)';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get editPurchase => 'Edit Purchase';

  @override
  String get exportCsvPro => 'Export CSV (Pro)';

  @override
  String get exportPdfAnnualReport => 'Export Annual Report';

  @override
  String get exportPdfCompleteReport => 'Complete Report';

  @override
  String get exportPdfMonthlyReport => 'Export Monthly Report';

  @override
  String get exportPdfReportTooltip => 'Export Report';

  @override
  String get filterByDateTooltip => 'Filter by date';

  @override
  String get foundProducts => 'Found products:';

  @override
  String get genericPurchase => 'Generic purchase';

  @override
  String get glutenFree => 'Gluten-Free';

  @override
  String get glutenFreeProduct => 'Gluten-Free Product';

  @override
  String get lastPrice => 'Last price:';

  @override
  String get mainProducts => 'Main products:';

  @override
  String get mustBeGreaterThanZero => 'Must be > 0';

  @override
  String get newPurchase => 'New Purchase';

  @override
  String noProductsFoundFor(String query) {
    return 'No products found for \"$query\"';
  }

  @override
  String get noPurchases =>
      'No purchases recorded.\nPress \"+\" to get started!';

  @override
  String get noStoreSpecified => 'No store specified';

  @override
  String get other => 'Other';

  @override
  String pdfReportTitleAnnual(String year) {
    return 'Spending Report - $year';
  }

  @override
  String get pdfReportTitleComplete => 'Complete Spending Report';

  @override
  String pdfReportTitleMonthly(String date) {
    return 'Spending Report - $date';
  }

  @override
  String priceRange(Object max, Object min) {
    return 'Prices: from €$min to €$max';
  }

  @override
  String get productHistoryTitle => 'Product already purchased!';

  @override
  String get productNameCannotBeEmpty => 'Name cannot be empty';

  @override
  String get productNotFoundOrNetworkError =>
      'Product not found or network error.';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String get purchaseDetail => 'Purchase Detail';

  @override
  String purchaseExport(String store) {
    return 'Glufri Purchase Export - $store';
  }

  @override
  String get purchaseMarkedForDeletion => 'Purchase deleted.';

  @override
  String get purchaseSavedSuccess => 'Purchase saved successfully!';

  @override
  String purchasedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Purchased $count times',
      one: 'Purchased 1 time',
      zero: 'Never purchased',
    );
    return '$_temp0';
  }

  @override
  String get removeDateFilterTooltip => 'Remove date filter';

  @override
  String get savePurchase => 'Save Purchase';

  @override
  String get scanBarcode => 'Scan Barcode';

  @override
  String get searchPlaceholder => 'Search by store or product...';

  @override
  String selectMonthOfYear(String year) {
    return 'Select a Month of $year';
  }

  @override
  String get shareSummary => 'Share Summary';

  @override
  String get shareText =>
      'Here\'s my latest gluten-free purchase tracked with the Glufri app! 🛒';

  @override
  String get storeHint => 'e.g., Rossi Supermarket';

  @override
  String get times => 'times';

  @override
  String get totalGlutenFree => 'Gluten-Free Total';

  @override
  String get totalOther => 'Other Total';

  @override
  String get totalOverall => 'Overall Total';

  @override
  String get trackedWith => 'Tracked with Glufri App';

  @override
  String get weightVolumePieces => 'Weight / Volume / Pieces';

  @override
  String get addFromFavorites => 'Add from Favorites';

  @override
  String get addItemToShoppingList => 'Add Item';

  @override
  String get addItemTooltip => 'Add item';

  @override
  String get addManual => 'Add manually';

  @override
  String checkedItems(String checked, String total) {
    return '$checked/$total completed';
  }

  @override
  String get createNewListTooltip => 'New List';

  @override
  String get createListDialogTitle => 'Create New List';

  @override
  String deleteListConfirmationBody(String listName) {
    return 'Are you sure you want to delete the list \'$listName\'?';
  }

  @override
  String get deleteListConfirmationTitle => 'Confirm Deletion';

  @override
  String get emptyShoppingList =>
      'No shopping lists found.\nPress \'+\' to create one.';

  @override
  String itemAddedToList(String itemName) {
    return '\'$itemName\' added to list.';
  }

  @override
  String get listName => 'List name';

  @override
  String get listNameEmptyError => 'Name cannot be empty.';

  @override
  String get noItemsInShoppingList =>
      'Add or un-check at least one item to start.';

  @override
  String get startPurchaseFromList => 'Start Purchase from List';

  @override
  String get addEditFavoriteDialogAdd => 'Add Favorite';

  @override
  String get addEditFavoriteDialogEdit => 'Edit Favorite';

  @override
  String get addFavoriteProduct => 'Add Favorite';

  @override
  String get addFromFavoritesTooltip => 'Add from Favorites';

  @override
  String get addToFavorites => 'Add to favorite products';

  @override
  String get defaultPrice => 'Default Price (Optional)';

  @override
  String deleteFavoriteConfirmationBody(String productName) {
    return 'Are you sure you want to remove \'$productName\' from your favorites?';
  }

  @override
  String favoriteProductRemoved(Object productName) {
    return '\'$productName\' removed from favorites.';
  }

  @override
  String get noFavoriteProducts =>
      'You don\'t have any favorite products yet.\nSave them from a purchase to find them here.';

  @override
  String get noFavoritesAvailable => 'You don\'t have any favorite products.';

  @override
  String get selectFavorite => 'Select a Favorite';

  @override
  String get settingsFavProducts => 'Favorite Products';

  @override
  String get budgetSaved => 'Budget saved!';

  @override
  String get budgetSetGlutenFree => 'Gluten-Free Budget';

  @override
  String get budgetSetTotal => 'Total Budget';

  @override
  String budgetTitle(String monthYear) {
    return 'Budget for $monthYear';
  }

  @override
  String get budgetTrend => 'Spending Trend';

  @override
  String get remainingBudget => 'Remaining Budget';

  @override
  String get saveBudget => 'Save Budget';

  @override
  String get setBudget => 'Set Budgets';

  @override
  String get dark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get light => 'Light';

  @override
  String privacyPolicyBody(String controller, String email) {
    return 'Privacy Policy (GDPR – EU Reg. 2016/679)\n\n1. Data Controller\nController: $controller\nPrivacy contact: $email\n\n2. Local storage on device\nPurchases, budgets, favorites, and shopping lists are stored locally on your device using Hive. Without a cloud account, this data stays only on your device.\n\n3. Optional cloud backup (Firebase)\nIf you sign in with email or Google Sign-In, your data is transmitted and stored securely on Google Firebase (Authentication and Cloud Firestore), linked exclusively to your user ID.\nLegal basis: performance of the requested service (Art. 6(1)(b) GDPR).\n\n4. Advertising and GDPR consent (Google AdMob)\nFor free-tier users, the app displays banner and interstitial ads provided by Google AdMob. In the EU/EEA/UK, personalized ads are only requested with your consent via Google UMP.\nLegal basis: user consent (Art. 6(1)(a) GDPR) or legitimate interest for non-personalized ads.\nYou can update or withdraw your consent at any time in Settings → Ad Privacy Preferences.\n\n5. In-app purchases (Google Play / App Store)\nGlufri Pro subscriptions are handled directly by the official app stores (Google Play / App Store). The app never collects or stores your payment card details.\n\n6. Product lookup (Open Food Facts)\nWhen you scan a barcode, only the barcode number is sent to the public Open Food Facts API to retrieve product information.\n\n7. Support emails\nWhen contacting support via email, you can choose whether to attach technical debug information (app version, OS, optional user ID, Pro status). This data is used solely to answer your request.\n\n8. Retention and your GDPR rights (Art. 15–22 GDPR)\nCloud data is retained as long as your account remains active. You may:\n• Access and export your data in CSV/PDF format (data portability).\n• Rectify purchases, lists, budgets, and favorites directly in the app.\n• Permanently delete your account and all cloud data in Settings → Delete Account.\n• Withdraw advertising consent in Settings → Ad Privacy Preferences.\n• Lodge a complaint with your local Data Protection Authority.\n\nFor privacy requests: $email\n\n9. Optional GPS Location (OpenStreetMap)\nOnly when you grant permission or tap the GPS button does the app read your location to suggest nearby supermarkets via OpenStreetMap Overpass API. Coordinates are never saved to the cloud unless you choose to store them in a saved store entry.';
  }

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get settingsAccountAndBackup => 'Account and Backup (Pro)';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLoginForBackup => 'Log in with Google to enable backup';

  @override
  String get settingsLoginFailed => 'Login failed. Please try again.';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get system => 'System';

  @override
  String get theme => 'Theme';

  @override
  String get proRequiredForHistory => 'Go Pro to see price history!';

  @override
  String get unlockPro => 'UNLOCK';

  @override
  String get upsellAction => 'Subscribe Now (Annual Price)';

  @override
  String get upsellFeature1 => 'Multi-device Backup and Sync';

  @override
  String get upsellFeature2 => 'Unlimited CSV Exports';

  @override
  String get upsellFeature3 => 'Ad-free experience';

  @override
  String get upsellFeature4 => 'Priority Support';

  @override
  String get upsellHeadline => 'Unlock the Full Potential!';

  @override
  String get upsellRestore => 'Restore Purchases';

  @override
  String get upsellTitle => 'Upgrade to Glufri Pro';

  @override
  String get backupError => 'Error during backup.';

  @override
  String get backupInProgress => 'Backup in progress...';

  @override
  String get backupSuccess => 'Backup completed successfully!';

  @override
  String get migrationDeleted => 'Local data deleted successfully.';

  @override
  String get migrationDialogActionDelete => 'DELETE';

  @override
  String get migrationDialogActionIgnore => 'NO, LEAVE THEM';

  @override
  String get migrationDialogActionMerge => 'YES, MERGE';

  @override
  String migrationDialogBody(int count) {
    return 'You have $count purchases saved on this device. What do you want to do?';
  }

  @override
  String get migrationDialogTitle => 'Local Purchases Detected';

  @override
  String get migrationSuccess => 'Local purchases merged with your account!';

  @override
  String get restoreConfirmationBody =>
      'This will overwrite all local data with the data saved in the cloud. Continue?';

  @override
  String get restoreConfirmationTitle => 'Restore Confirmation';

  @override
  String get restoreError => 'Error during restore.';

  @override
  String get restoreInProgress => 'Restoring in progress...';

  @override
  String get restoreSuccess => 'Data restored successfully!';

  @override
  String get settingsAuthError => 'Authentication error';

  @override
  String get settingsBackupNow => 'Back Up Now';

  @override
  String get settingsLogout => 'Logout';

  @override
  String get settingsRestoreFromCloud => 'Restore from Cloud';

  @override
  String get deleteConfirmationMessage =>
      'Are you sure you want to delete this purchase? This action is irreversible.';

  @override
  String get deleteConfirmationTitle => 'Delete Confirmation';

  @override
  String get exportError => 'Export error.';

  @override
  String genericError(Object error) {
    return 'An error occurred:\n$error';
  }

  @override
  String get invalidValue => 'Invalid value';

  @override
  String get listNotFound => 'List not found or deleted.';

  @override
  String get optionalDetails => 'Optional details';

  @override
  String get pdfCreationError => 'Error creating the PDF.';

  @override
  String get purchaseDeletedSuccess => 'Purchase deleted successfully.';

  @override
  String get requiredField => 'Required field';

  @override
  String get shareError => 'Sharing error.';

  @override
  String get shoppingListError => 'Error loading lists.';

  @override
  String get syncError => 'Synchronization error.';

  @override
  String get upsellSubtitle =>
      'Take total control of your gluten-free spending.';

  @override
  String get proFeatureTitleBackup => 'Multi-device Backup & Sync';

  @override
  String get proFeatureBodyBackup =>
      'Your data is precious. Securely save every purchase to the cloud. Changing phones or using a tablet? Instantly find all your synced data, lists, and favorites. Maximum security, zero worries.';

  @override
  String get proFeatureTitleLists => 'Smart Shopping Lists';

  @override
  String get proFeatureBodyLists =>
      'Planning is everything. Create unlimited shopping lists, add products from your favorites with a tap, and once you\'re at the supermarket, turn the list into a new purchase with a single button. No more paper notes or separate apps.';

  @override
  String get proFeatureTitleFavorites => 'Unlimited Favorite Products';

  @override
  String get proFeatureBodyFavorites =>
      'Save time on every shopping trip. Save the products you buy most often as favorites, set a default price, and add them to your lists or future purchases in a flash. Your personal supermarket, always in your pocket.';

  @override
  String get proFeatureTitleBudget => 'Monthly Budget Control';

  @override
  String get proFeatureBodyBudget =>
      'How much do you really spend on gluten-free items? Set total monthly budgets and specific ones for gluten-free products. Track your expenses in real-time and see your remaining budget as you add products to your cart. No more surprises at the end of the month.';

  @override
  String get proFeatureTitleDetails => 'In-depth Product Details (with OFF)';

  @override
  String get proFeatureBodyDetails =>
      'Make more informed choices. Scan a barcode and instantly discover ingredients, allergens, the Nutri-Score, and the degree of processing (NOVA). Glufri becomes your assistant for shopping that is not only gluten-free, but also healthier.';

  @override
  String get proFeatureTitleHistory => 'Price History';

  @override
  String get proFeatureBodyHistory =>
      'Are you paying the right price? When you scan a product you\'ve already purchased, Glufri Pro instantly shows you the last price you paid and warns you if you\'re spending more. Shop like a pro.';

  @override
  String get proFeatureTitleExport => 'Unlimited Exports (PDF & CSV)';

  @override
  String get proFeatureBodyExport =>
      'Your data, your rules. Generate monthly or annual reports in PDF, perfect for personal analysis or tax deductions. Export individual purchases in CSV format for in-depth analysis with spreadsheets. Full control over your spending data.';

  @override
  String get proFeatureTitleNoAds => 'Ad-Free Experience';

  @override
  String get proFeatureBodyNoAds =>
      'Focus only on your shopping. The Pro version removes all ads, offering you a cleaner, faster, and distraction-free experience.';

  @override
  String get comparisonTitle => 'Compare Plans';

  @override
  String get featureHeader => 'Feature';

  @override
  String get freeHeader => 'Free';

  @override
  String get proHeader => 'PRO';

  @override
  String get settingsLanguageItalian => 'Italian';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get navLists => 'Lists';

  @override
  String get navBudget => 'Budget';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirmationTitle => 'Delete Account';

  @override
  String get deleteAccountConfirmationBody =>
      'This action will permanently delete your account and all data saved in the cloud. Continue?';

  @override
  String get deleteAccountSuccess => 'Account deleted successfully.';

  @override
  String get deleteAccountReauthRequired =>
      'For security reasons, please sign in again before deleting your account.';

  @override
  String get deleteAccountError => 'Error deleting account.';

  @override
  String budgetScreenTitle(Object month) {
    return '$month Budget';
  }

  @override
  String get spendingTrend => 'Spending Overview';

  @override
  String get budgetGlutenFree => 'Gluten-Free Budget';

  @override
  String get budgetTotal => 'Total Budget';

  @override
  String get budgetResidue => 'Remaining Budget';

  @override
  String get budgetInvalidAmount => 'Please enter a valid amount (>= 0).';

  @override
  String get addFavorite => 'Add Favorite';

  @override
  String get editFavorite => 'Edit Favorite';

  @override
  String favoriteRemoved(Object name) {
    return '\'$name\' removed from favorites.';
  }

  @override
  String get favoriteDefaultPriceOptional => 'Default Price (Optional)';

  @override
  String get noFavoritesYet => 'You have no favorite products.';

  @override
  String favoriteAddedToList(Object name) {
    return '\'$name\' added to list.';
  }

  @override
  String get duplicateFavoriteWarning =>
      'This product is already in favorites.';

  @override
  String get shoppingListsTitle => 'Shopping Lists';

  @override
  String get noShoppingLists => 'No shopping lists.\nTap \'+\' to create one.';

  @override
  String completedCount(Object checked, Object total) {
    return '$checked / $total completed';
  }

  @override
  String deleteListConfirmation(Object name) {
    return 'Are you sure you want to delete the list \'$name\'?';
  }

  @override
  String get newList => 'New List';

  @override
  String get createNewList => 'Create New List';

  @override
  String get renameList => 'Rename List';

  @override
  String get listNameEmpty => 'Name cannot be empty.';

  @override
  String get addOrUncheckItemToStart =>
      'Add or uncheck at least one item to start.';

  @override
  String get addManually => 'Add manually';

  @override
  String get editItem => 'Edit Item';

  @override
  String get shoppingListsLoadError => 'Error loading lists.';

  @override
  String get purchaseDate => 'Purchase date';

  @override
  String get unsavedCartTitle => 'Leave without saving?';

  @override
  String get unsavedCartMessage =>
      'You have items in your cart. Leaving now will discard them.';

  @override
  String get discard => 'Leave';

  @override
  String get exportReport => 'Export Report';

  @override
  String get exportMonthlyReport => 'Export Monthly Report';

  @override
  String get exportAnnualReport => 'Export Annual Report';

  @override
  String get exportFullReport => 'Full Report';

  @override
  String get fullReportTitle => 'Full Spending Report';

  @override
  String reportTitleWithPeriod(Object period) {
    return 'Spending Report - $period';
  }

  @override
  String get pdfExportError => 'Error creating PDF.';

  @override
  String get noPurchasesToExport =>
      'No purchases to export for the selected period.';

  @override
  String get filterByDate => 'Filter by date';

  @override
  String get clearDateFilter => 'Clear date filter';

  @override
  String get onlyGlutenFreeFilter => 'Gluten-Free Only';

  @override
  String get proPriceHistoryTeaser => 'Upgrade to Pro to view price history!';

  @override
  String get discover => 'DISCOVER';

  @override
  String get glutenWarningDetected =>
      'Warning: this product may contain gluten according to Open Food Facts.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get scannerPermissionDenied =>
      'Camera permission denied or unavailable.';

  @override
  String get toggleFlash => 'Flash';

  @override
  String get switchCamera => 'Switch camera';

  @override
  String get storeMatches => 'Matching stores';

  @override
  String get purchaseNotFound => 'Purchase not found or deleted.';

  @override
  String get restoreNoPurchasesFound =>
      'No previous purchases found to restore.';

  @override
  String get purchaseFailed => 'Purchase failed. Please try again.';

  @override
  String get purchaseSuccess => 'Glufri Pro activated!';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Page $page of $total';
  }

  @override
  String get pdfSummaryTitle => 'General Summary';

  @override
  String get pdfTotalSpent => 'Total Spent:';

  @override
  String get pdfGlutenFreeSpent => 'Gluten-Free Spent:';

  @override
  String get pdfOtherSpent => 'Other Spent:';

  @override
  String pdfPurchaseTotal(Object amount) {
    return 'Purchase Total: $amount';
  }

  @override
  String get pdfColProduct => 'Product';

  @override
  String get pdfColQty => 'Qty';

  @override
  String get pdfColUnitPrice => 'Unit Price';

  @override
  String get pdfColSubtotal => 'Subtotal';

  @override
  String get offlineAuthRequired =>
      'This action requires an Internet connection.';

  @override
  String get offlineFeatureUnavailable => 'Feature unavailable offline.';

  @override
  String get productDetails => 'Product details';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String budgetRemainingAmount(String amount) {
    return '$amount € remaining';
  }

  @override
  String budgetExceededAmount(String amount) {
    return 'Over budget by $amount €';
  }

  @override
  String get budgetApproachingWarning =>
      'Warning: you are close to your monthly budget limit.';

  @override
  String get budgetExceededWarning =>
      'Warning: you have exceeded your monthly budget!';

  @override
  String get budgetNotSetHint =>
      'Set a monthly limit below to track your spending in real time.';

  @override
  String get budgetCopyPreviousMonth => 'Copy from last month';

  @override
  String get budgetCleared => 'Budget cleared.';

  @override
  String get budgetClearAction => 'Clear';

  @override
  String get budgetCurrentMonthAction => 'Today';

  @override
  String budgetPurchasesCount(int count) {
    return '$count purchases this month';
  }

  @override
  String budgetExceededOnSave(String amount) {
    return 'Purchase saved! Warning: monthly budget exceeded by $amount €.';
  }

  @override
  String get faqSearchHint => 'Search for a question...';

  @override
  String get faqLoadError => 'Error loading FAQs.';

  @override
  String get faqNoResults => 'No matching answers found.';

  @override
  String get faqNotFoundPrompt => 'Didn\'t find your answer?';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get reportIssueTitle => 'Contact Support';

  @override
  String get reportIssueCategoryPrompt =>
      'Choose a category to help us understand the issue.';

  @override
  String get reportCategoryTechnical => 'Technical issue';

  @override
  String get reportCategoryFeature => 'Feature question';

  @override
  String get reportCategorySuggestion => 'Suggestion';

  @override
  String get reportCategoryOther => 'Other';

  @override
  String get reportIssueDescriptionPrompt =>
      'Describe your issue or suggestion in detail.';

  @override
  String get reportIssueDescriptionHint =>
      'The more details you provide, the better we can help...';

  @override
  String get reportIssueAttachDebug => 'Attach debug information';

  @override
  String get reportIssueAttachDebugSubtitle =>
      'Helps resolve the issue faster.';

  @override
  String get reportIssueSendButton => 'Send report via email';

  @override
  String reportIssueEmailError(String email) {
    return 'Could not open email app. Please contact us at $email';
  }

  @override
  String get reportIssueEmailBodyIntro =>
      'Describe your issue or suggestion here:';

  @override
  String reportIssueEmailSubject(String category) {
    return 'Glufri Support: [$category]';
  }

  @override
  String get reportIssueDebugNotice =>
      'Do not modify the technical information below.';

  @override
  String get settingsInfoSection => 'Info & Privacy';

  @override
  String get settingsPrivacyPreferences => 'Ad privacy preferences';

  @override
  String get settingsPrivacyPreferencesSubtitle =>
      'Manage GDPR consent for Google AdMob.';

  @override
  String get privacyPreferencesUpdated => 'Privacy preferences updated.';

  @override
  String get privacyPreferencesUnavailable =>
      'Ad privacy preferences are not required or unavailable right now.';

  @override
  String get aboutAppTitle => 'About Glufri';

  @override
  String get aboutAppDescription =>
      'Easily track your gluten-free purchases, monthly budgets, shopping lists, and favorite products.';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get openSourceLicenses => 'Open-source licenses';

  @override
  String get openFoodFactsAttributionTitle => 'Open Food Facts attribution';

  @override
  String get openFoodFactsAttributionBody =>
      'Product data is provided by the open Open Food Facts database (ODbL license).';

  @override
  String get openFoodFactsVisit => 'Visit Open Food Facts';

  @override
  String get productProcessingNova => 'Processing (NOVA)';

  @override
  String get productIngredients => 'Ingredients';

  @override
  String get productAllergens => 'Allergens';

  @override
  String get notAvailableShort => 'N/A';

  @override
  String get novaGroup1 => 'Unprocessed';

  @override
  String get novaGroup2 => 'Minimally processed';

  @override
  String get novaGroup3 => 'Processed';

  @override
  String get novaGroup4 => 'Ultra-processed';

  @override
  String get savedStoresTitle => 'Saved stores';

  @override
  String get addStore => 'New store';

  @override
  String get editStore => 'Edit store';

  @override
  String get noSavedStores =>
      'No saved stores yet.\nAdd a store to quickly select it with all its details.';

  @override
  String get storeSearchHint => 'Search store or city...';

  @override
  String get storeSaved => 'Store saved.';

  @override
  String storeDeleted(String name) {
    return '\'$name\' removed from saved stores.';
  }

  @override
  String get storeDuplicateWarning => 'A store with this name already exists.';

  @override
  String get storeNameLabel => 'Store name';

  @override
  String get storeBusinessName => 'Business name (optional)';

  @override
  String get storeVatNumber => 'VAT number (optional)';

  @override
  String get storeAddress => 'Street address (optional)';

  @override
  String get storeCity => 'City';

  @override
  String get storePostalCode => 'Postal code';

  @override
  String get storeProvince => 'State / Province';

  @override
  String get storeCountry => 'Country';

  @override
  String get storePhone => 'Phone (optional)';

  @override
  String get storeNotes => 'Notes (optional)';

  @override
  String get storeCoordinates => 'GPS coordinates (optional)';

  @override
  String get storeUseCurrentLocation => 'Use current location';

  @override
  String get storeLocationCaptured => 'Location captured.';

  @override
  String get storeNearbyTitle => 'Near you:';

  @override
  String get storeNearbyLoading => 'Looking for nearby stores...';

  @override
  String get storeNearbyNoneFound => 'No stores found nearby.';

  @override
  String get storeNearbyButtonTooltip => 'Suggest nearby stores (GPS)';

  @override
  String get storeLocationPermissionDenied =>
      'Location permission denied. You can still enter the store manually.';

  @override
  String get storeLocationServiceDisabled =>
      'Enable GPS to search for nearby stores.';

  @override
  String get storeSaveOptionalTooltip => 'Save or edit store details';

  @override
  String storeDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String get storeSavedBadge => 'Saved';

  @override
  String get storeFromHistoryBadge => 'History';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptAddPhoto => 'Attach receipt photo';

  @override
  String get receiptAttached => 'Receipt attached';

  @override
  String get receiptReplacePhoto => 'Replace receipt';

  @override
  String get receiptRemovePhoto => 'Remove receipt';

  @override
  String get receiptViewFullScreen => 'View receipt';

  @override
  String get storeFilterHistoryTooltip => 'Show purchases at this store';

  @override
  String storeStatsSummary(int count, String total) {
    return '$count trips · $total €';
  }

  @override
  String get storeSaveDetailsButton => 'Save store card';

  @override
  String get storeEditDetailsTooltip => 'Edit store card';

  @override
  String get celiacVoucherTitle => 'Celiac Voucher Mode (ASL/SSN)';

  @override
  String get celiacVoucherSubtitle =>
      'Quickly set the monthly gluten-free allowance cap (Italian D.M. 10 Aug 2018).';

  @override
  String get celiacVoucherShort => 'Celiac Voucher';

  @override
  String get celiacVoucherActiveLabel => 'Celiac Voucher (Gluten-Free)';

  @override
  String celiacVoucherPresetApplied(String amount) {
    return 'Celiac Voucher set to $amount €';
  }

  @override
  String get celiacVoucherAge6m5y => '6m–5y';

  @override
  String get celiacVoucherAge6_9 => '6–9y';

  @override
  String get celiacVoucherAge10_13M => '10–13y M';

  @override
  String get celiacVoucherAge10_13F => '10–13y F';

  @override
  String get celiacVoucherAge14_17M => '14–17y M';

  @override
  String get celiacVoucherAge14_17F => '14–17y F';

  @override
  String get celiacVoucherAge18_59M => '18–59y M';

  @override
  String get celiacVoucherAge18_59F => '18–59y F';

  @override
  String get celiacVoucherAge60M => '60+ M';

  @override
  String get celiacVoucherAge60F => '60+ F';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsRange6Months => '6 months';

  @override
  String get statisticsRange12Months => '12 months';

  @override
  String get statisticsTotalPeriod => 'Period total';

  @override
  String get statisticsAverageTicket => 'Avg per trip';

  @override
  String get statisticsAverageMonthly => 'Monthly avg';

  @override
  String get statisticsMonthlyTrend => 'Monthly trend';

  @override
  String get statisticsMonthlyHint => 'Tap a bar to see the month breakdown.';

  @override
  String get statisticsBreakdownTitle => 'Gluten-Free vs Other';

  @override
  String get statisticsTopStoresTitle => 'Top supermarkets';

  @override
  String get statisticsNoData => 'No purchases in the selected period.';

  @override
  String statisticsPurchasesShort(int count) {
    return '$count trips';
  }

  @override
  String statisticsGfShare(String percent) {
    return '$percent% GF';
  }

  @override
  String statisticsAverageShort(String amount) {
    return 'Avg $amount €';
  }

  @override
  String get statisticsUnnamedStore => 'Unspecified store';

  @override
  String get statisticsOpenTooltip => 'Open statistics';

  @override
  String get receiptCropTitle => 'Crop receipt';

  @override
  String get receiptCropHint => 'Drag the 4 corners to align the receipt.';

  @override
  String get receiptApplyCrop => 'Apply crop';

  @override
  String get receiptAdjustCorners => 'Adjust corners';

  @override
  String get receiptSaveCropped => 'Save receipt';

  @override
  String get receiptRotateTooltip => 'Rotate 90°';

  @override
  String get receiptAutoDetectTooltip => 'Auto-detect corners';

  @override
  String get receiptFullImageTooltip => 'Use full image';

  @override
  String get receiptFilterOriginal => 'Original';

  @override
  String get receiptFilterEnhanced => 'Enhanced';

  @override
  String get receiptFilterBw => 'B&W';

  @override
  String get receiptCropAction => 'Crop / Straighten';

  @override
  String get receiptUpdated => 'Receipt updated.';

  @override
  String get receiptProcessing => 'Processing receipt...';

  @override
  String get settingsCountry => 'Country / Region';

  @override
  String get settingsCountryAuto => 'Automatic';

  @override
  String get settingsCountryItaly => 'Italy';

  @override
  String get settingsCountryOther => 'Other';

  @override
  String get celiacVoucherConfigure => 'Set up';

  @override
  String get celiacVoucherSheetTitle => 'Set up Celiac Voucher (SSN/ASL)';

  @override
  String get celiacVoucherSheetSubtitle =>
      'Official monthly limits under Italian D.M. 10 Aug 2018.';

  @override
  String get celiacVoucherAgeGroupLabel => 'Age group';

  @override
  String get celiacVoucherGenderLabel => 'Sex';

  @override
  String get celiacVoucherGenderMale => 'Male';

  @override
  String get celiacVoucherGenderFemale => 'Female';

  @override
  String get celiacVoucherMonthlyCapLabel => 'Monthly allowance cap';

  @override
  String get celiacVoucherPerMonth => '/mo';

  @override
  String get celiacVoucherAutoApplyTitle => 'Auto-apply every month';

  @override
  String get celiacVoucherAutoApplySubtitle =>
      'Use this cap for new months without setting it again.';

  @override
  String get celiacVoucherAutoBadge => 'Monthly auto';

  @override
  String get celiacVoucherSaveAndApply => 'Save and apply';

  @override
  String get celiacVoucherDisable => 'Disable';

  @override
  String get celiacVoucherCompactSubtitle =>
      'Italian SSN/ASL monthly allowance';

  @override
  String get receiptZoomInTooltip => 'Zoom in';

  @override
  String get receiptZoomOutTooltip => 'Zoom out';

  @override
  String get receiptZoomResetTooltip => 'Reset zoom 1×';

  @override
  String get receiptShareTooltip => 'Share receipt';

  @override
  String get receiptZoomHint => 'Double-tap to zoom · Pinch up to 6×';

  @override
  String get receiptAlreadyEnhancedNote =>
      'Enhancement already applied to this receipt.';

  @override
  String get upsellValueTagline =>
      'Less than 2 packs of gluten-free pasta a year.';

  @override
  String get upsellPlanYearly => 'Yearly';

  @override
  String get upsellPlanYearlySub => 'Auto-renews yearly, cancel anytime.';

  @override
  String get upsellPlanLifetime => 'Lifetime';

  @override
  String get upsellPlanLifetimeSub => 'One-time payment · No renewal.';

  @override
  String get upsellBestValueBadge => 'Most popular';

  @override
  String get upsellPerYear => '/yr';

  @override
  String get upsellOneTime => 'one-time';

  @override
  String upsellContinueWithPrice(String price) {
    return 'Continue · $price';
  }

  @override
  String get upsellRenewalDisclaimer =>
      'The yearly subscription renews automatically unless cancelled at least 24 hours before the end of the period in your store settings.';

  @override
  String get upsellLifetimeDisclaimer =>
      'One-time payment: unlock Glufri Pro forever with no recurring charges.';

  @override
  String get upsellTermsOfUse => 'Terms of Use';

  @override
  String get upsellUpgradeBanner => 'Upgrade to Glufri Pro';

  @override
  String get upsellUpgradeBannerSub =>
      'No ads, cloud backup, unlimited lists and favorites.';

  @override
  String get rewardedUnlockExportTitle => 'Export this report for free';

  @override
  String get rewardedUnlockExportBody =>
      'Watch a short video to unlock this PDF/CSV export for free, or upgrade to Glufri Pro for unlimited instant exports.';

  @override
  String get rewardedUnlockHistoryTitle => 'Unlock Price History (24h)';

  @override
  String get rewardedUnlockHistoryBody =>
      'Watch a short video to unlock price history and Open Food Facts details for 24 hours, or upgrade to Glufri Pro.';

  @override
  String get rewardedWatchVideoAction => 'Watch short video';

  @override
  String get rewardedAdUnavailable =>
      'Video unavailable right now. Try again shortly or upgrade to Pro.';

  @override
  String get rewardedHistoryUnlocked => 'Price history unlocked for 24 hours!';

  @override
  String get freeLimitListsTitle => 'List limit reached';

  @override
  String get freeLimitListsBody =>
      'The free plan includes 1 shopping list. Upgrade to Glufri Pro for unlimited lists.';

  @override
  String get freeLimitFavoritesTitle => 'Favorites limit reached';

  @override
  String get freeLimitFavoritesBody =>
      'The free plan includes up to 15 favorites. Upgrade to Glufri Pro for unlimited favorites.';

  @override
  String get statsProLocked12Months =>
      '12-month statistics are included in Glufri Pro.';

  @override
  String get tableValueFree1 => '1';

  @override
  String get tableValueFree15 => '15';

  @override
  String get tableValueVideo => 'Video';

  @override
  String get tableValueVideo24h => '24h Video';

  @override
  String get tableValue6m => '6 mo';

  @override
  String get tableValue12m => '12 mo';

  @override
  String get tableValueZeroAds => 'None';

  @override
  String get tableValueUnlimited => '∞';
}

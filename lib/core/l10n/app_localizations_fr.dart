// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get add => 'Ajouter';

  @override
  String get appName => 'Glufri';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get continueAction => 'CONTINUER';

  @override
  String get create => 'Créer';

  @override
  String get delete => 'Supprimer';

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get edit => 'Modifier';

  @override
  String get loading => 'Chargement...';

  @override
  String get or => 'ou';

  @override
  String get price => 'Prix';

  @override
  String get productName => 'Nom du Produit';

  @override
  String get quantity => 'Quantité';

  @override
  String get save => 'Enregistrer';

  @override
  String get skip => 'Passer';

  @override
  String get start => 'Commencer';

  @override
  String get store => 'Magasin';

  @override
  String get total => 'Total';

  @override
  String get unit => 'Unité';

  @override
  String get undoAction => 'ANNULER';

  @override
  String get update => 'Mettre à jour';

  @override
  String get favoriteProducts => 'Produits Favoris';

  @override
  String get forgotPasswordScreenTitle => 'Récupérer le Mot de Passe';

  @override
  String get monthlyBudget => 'Budget Mensuel';

  @override
  String get purchaseHistory => 'Historique des Achats';

  @override
  String get scanBarcodeTitle => 'Scanner EAN-13';

  @override
  String get settings => 'Paramètres';

  @override
  String get shoppingLists => 'Listes de Courses';

  @override
  String get shoppingListsScreenTitle => 'Listes de Courses';

  @override
  String get onboardingScanBody =>
      'Utilisez la caméra pour scanner le code-barres des produits et les ajouter à votre panier.';

  @override
  String get onboardingScanTitle => 'Scanner et Ajouter';

  @override
  String get onboardingTrackBody =>
      'Enregistrez vos achats et consultez l\'historique pour analyser vos dépenses.';

  @override
  String get onboardingTrackTitle => 'Gardez Tout sous Contrôle';

  @override
  String get onboardingWelcomeBody =>
      'Votre application pour suivre les achats sans gluten de manière simple et rapide.';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue sur Glufri !';

  @override
  String get account => 'Compte';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ? Se connecter';

  @override
  String get alreadyHaveAccountPrompt => 'Vous avez déjà un compte ?';

  @override
  String get backToLogin => 'Retour à la Connexion';

  @override
  String get confirmPassword => 'Confirmer le Mot de passe';

  @override
  String get email => 'E-mail';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordInstruction =>
      'Entrez l\'e-mail associé à votre compte. Nous vous enverrons un lien pour réinitialiser votre mot de passe.';

  @override
  String get forgotPasswordSubtitle =>
      'Pas de problème ! Entrez votre e-mail et nous vous aiderons.';

  @override
  String get forgotPasswordTitle => 'Mot de Passe Oublié ?';

  @override
  String get googleLoginFailed =>
      'Échec de la connexion avec Google. Veuillez réessayer.';

  @override
  String get invalidEmailError => 'Veuillez entrer une adresse e-mail valide.';

  @override
  String loggedInAs(String email) {
    return 'Connecté en tant que $email';
  }

  @override
  String get login => 'Se connecter';

  @override
  String get loginAction => 'SE CONNECTER';

  @override
  String get loginError =>
      'E-mail ou mot de passe invalide. Veuillez réessayer.';

  @override
  String get loginToSaveData => 'Connectez-vous pour sauvegarder vos données';

  @override
  String get loginSubtitle => 'Connectez-vous à votre compte pour continuer.';

  @override
  String get loginSuccess => 'Bienvenue !';

  @override
  String get loginWelcome => 'Bienvenue de nouveau !';

  @override
  String get loginWithGoogle => 'Se connecter avec Google';

  @override
  String get logoutSuccess => 'Déconnexion réussie.';

  @override
  String get noAccount => 'Vous n\'avez pas de compte ? S\'inscrire';

  @override
  String get noAccountPrompt => 'Vous n\'avez pas de compte ?';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordLengthError =>
      'Le mot de passe doit contenir au moins 6 caractères.';

  @override
  String get passwordsDoNotMatchError =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get resetEmailError =>
      'Erreur lors de l\'envoi de l\'e-mail. L\'adresse pourrait ne pas être valide.';

  @override
  String get resetEmailSuccess =>
      'E-mail de récupération envoyé avec succès ! Vérifiez votre boîte de réception.';

  @override
  String get sendResetEmail => 'ENVOYER L\'E-MAIL DE RÉINITIALISATION';

  @override
  String get signup => 'S\'inscrire';

  @override
  String get signupAction => 'S\'INSCRIRE';

  @override
  String get signupError =>
      'Erreur lors de l\'inscription. Veuillez réessayer. (ex. l\'e-mail pourrait déjà être utilisé)';

  @override
  String get signupSubtitle => 'Créez un compte pour sauvegarder vos données';

  @override
  String get signupTitle => 'Créez votre compte';

  @override
  String get user => 'Utilisateur';

  @override
  String get userGuest => 'Utilisateur Invité';

  @override
  String get addItem => 'Ajouter un Produit';

  @override
  String get addProductToStart => 'Ajoutez un produit pour commencer.';

  @override
  String andMoreProducts(int count) {
    return '... et $count autres produits.';
  }

  @override
  String get atStore => 'chez';

  @override
  String get barcodeOptional => 'Code-barres (Facultatif)';

  @override
  String get editProduct => 'Modifier le Produit';

  @override
  String get editPurchase => 'Modifier l\'Achat';

  @override
  String get exportCsvPro => 'Exporter en CSV (Pro)';

  @override
  String get exportPdfAnnualReport => 'Exporter le Rapport Annuel';

  @override
  String get exportPdfCompleteReport => 'Rapport Complet';

  @override
  String get exportPdfMonthlyReport => 'Exporter le Rapport Mensuel';

  @override
  String get exportPdfReportTooltip => 'Exporter le Rapport';

  @override
  String get filterByDateTooltip => 'Filtrer par date';

  @override
  String get foundProducts => 'Produits trouvés :';

  @override
  String get genericPurchase => 'Achat générique';

  @override
  String get glutenFree => 'Sans Gluten';

  @override
  String get glutenFreeProduct => 'Produit Sans Gluten';

  @override
  String get lastPrice => 'Dernier prix :';

  @override
  String get mainProducts => 'Produits principaux :';

  @override
  String get mustBeGreaterThanZero => 'Doit être > 0';

  @override
  String get newPurchase => 'Nouvel Achat';

  @override
  String noProductsFoundFor(String query) {
    return 'Aucun produit trouvé pour \"$query\"';
  }

  @override
  String get noPurchases =>
      'Aucun achat enregistré.\nAppuyez sur \"+\" pour commencer !';

  @override
  String get noStoreSpecified => 'Aucun magasin spécifié';

  @override
  String get other => 'Autre';

  @override
  String pdfReportTitleAnnual(String year) {
    return 'Rapport de Dépenses - $year';
  }

  @override
  String get pdfReportTitleComplete => 'Rapport de Dépenses Complet';

  @override
  String pdfReportTitleMonthly(String date) {
    return 'Rapport de Dépenses - $date';
  }

  @override
  String priceRange(Object max, Object min) {
    return 'Prix : de $min€ à $max€';
  }

  @override
  String get productHistoryTitle => 'Produit déjà acheté !';

  @override
  String get productNameCannotBeEmpty => 'Le nom ne peut pas être vide';

  @override
  String get productNotFoundOrNetworkError =>
      'Produit non trouvé ou erreur de réseau.';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
      zero: 'Aucun produit',
    );
    return '$_temp0';
  }

  @override
  String get purchaseDetail => 'Détail de l\'Achat';

  @override
  String purchaseExport(String store) {
    return 'Exportation Achat Glufri - $store';
  }

  @override
  String get purchaseMarkedForDeletion => 'Achat supprimé.';

  @override
  String get purchaseSavedSuccess => 'Achat enregistré avec succès !';

  @override
  String purchasedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acheté $count fois',
      one: 'Acheté 1 fois',
      zero: 'Jamais acheté',
    );
    return '$_temp0';
  }

  @override
  String get removeDateFilterTooltip => 'Supprimer le filtre de date';

  @override
  String get savePurchase => 'Enregistrer l\'Achat';

  @override
  String get scanBarcode => 'Scanner le Code-barres';

  @override
  String get searchPlaceholder => 'Rechercher par magasin ou produit...';

  @override
  String selectMonthOfYear(String year) {
    return 'Sélectionnez un Mois de $year';
  }

  @override
  String get shareSummary => 'Partager le Résumé';

  @override
  String get shareText =>
      'Voici mon dernier achat sans gluten suivi avec l\'app Glufri ! 🛒';

  @override
  String get storeHint => 'Ex. Supermarché Rossi';

  @override
  String get times => 'fois';

  @override
  String get totalGlutenFree => 'Total Sans Gluten';

  @override
  String get totalOther => 'Total Autre';

  @override
  String get totalOverall => 'Total Global';

  @override
  String get trackedWith => 'Suivi avec l\'App Glufri';

  @override
  String get weightVolumePieces => 'Poids / Volume / Pièces';

  @override
  String get addFromFavorites => 'Ajouter des Favoris';

  @override
  String get addItemToShoppingList => 'Ajouter un Produit';

  @override
  String get addItemTooltip => 'Ajouter un élément';

  @override
  String get addManual => 'Ajouter manuellement';

  @override
  String checkedItems(String checked, String total) {
    return '$checked/$total terminés';
  }

  @override
  String get createNewListTooltip => 'Nouvelle Liste';

  @override
  String get createListDialogTitle => 'Créer une Nouvelle Liste';

  @override
  String deleteListConfirmationBody(String listName) {
    return 'Êtes-vous sûr de vouloir supprimer la liste \'$listName\' ?';
  }

  @override
  String get deleteListConfirmationTitle => 'Confirmation de Suppression';

  @override
  String get emptyShoppingList =>
      'Aucune liste de courses trouvée.\nAppuyez sur \'+\' pour en créer une.';

  @override
  String itemAddedToList(String itemName) {
    return '\'$itemName\' a été ajouté à la liste.';
  }

  @override
  String get listName => 'Nom de la liste';

  @override
  String get listNameEmptyError => 'Le nom ne peut pas être vide.';

  @override
  String get noItemsInShoppingList =>
      'Ajoutez ou décochez au moins un article pour commencer.';

  @override
  String get startPurchaseFromList => 'Commencer l\'Achat depuis la Liste';

  @override
  String get addEditFavoriteDialogAdd => 'Ajouter un Favori';

  @override
  String get addEditFavoriteDialogEdit => 'Modifier un Favori';

  @override
  String get addFavoriteProduct => 'Ajouter un Favori';

  @override
  String get addFromFavoritesTooltip => 'Ajouter des Favoris';

  @override
  String get addToFavorites => 'Ajouter aux produits favoris';

  @override
  String get defaultPrice => 'Prix par défaut (Facultatif)';

  @override
  String deleteFavoriteConfirmationBody(String productName) {
    return 'Êtes-vous sûr de vouloir supprimer \'$productName\' de vos favoris ?';
  }

  @override
  String favoriteProductRemoved(Object productName) {
    return '\'$productName\' a été retiré des favoris.';
  }

  @override
  String get noFavoriteProducts =>
      'Vous n\'avez pas encore de produits favoris.\nEnregistrez-les depuis un achat per les retrouver ici.';

  @override
  String get noFavoritesAvailable => 'Vous n\'avez aucun produit favori.';

  @override
  String get selectFavorite => 'Sélectionner un Favori';

  @override
  String get settingsFavProducts => 'Produits Favoris';

  @override
  String get budgetSaved => 'Budget enregistré !';

  @override
  String get budgetSetGlutenFree => 'Budget Sans Gluten';

  @override
  String get budgetSetTotal => 'Budget Total';

  @override
  String budgetTitle(String monthYear) {
    return 'Budget pour $monthYear';
  }

  @override
  String get budgetTrend => 'Tendance des Dépenses';

  @override
  String get remainingBudget => 'Budget Restant';

  @override
  String get saveBudget => 'Enregistrer le Budget';

  @override
  String get setBudget => 'Définir les Budgets';

  @override
  String get dark => 'Sombre';

  @override
  String get language => 'Langue';

  @override
  String get light => 'Clair';

  @override
  String privacyPolicyBody(String controller, String email) {
    return 'Politique de Confidentialité (RGPD – Règl. UE 2016/679)\n\n1. Responsable du traitement\nResponsable : $controller\nContact confidentialité : $email\n\n2. Stockage local sur l\'appareil\nLes achats, budgets, favoris et listes de courses sont enregistrés localement sur votre appareil via Hive. Sans compte cloud, ces données restent uniquement sur votre appareil.\n\n3. Sauvegarde cloud optionnelle (Firebase)\nSi vous vous connectez par e-mail ou Google Sign-In, vos données sont transmises et stockées sur Google Firebase (Authentication et Cloud Firestore), associées exclusivement à votre identifiant utilisateur.\nBase légale : exécution du service demandé (Art. 6(1)(b) RGPD).\n\n4. Publicité et consentement RGPD (Google AdMob)\nPour les utilisateurs gratuits, l\'application affiche des bannières et interstitiels fournis par Google AdMob. Dans l\'UE/EEE/Royaume-Uni, les annonces personnalisées ne sont demandées qu\'avec consentement via Google UMP.\nBase légale : consentement (Art. 6(1)(a) RGPD) ou intérêt légitime pour les annonces non personnalisées.\nVous pouvez modifier ou retirer votre choix dans Paramètres → Préférences de confidentialité des annonces.\n\n5. Achats intégrés (Google Play / App Store)\nLes abonnements Glufri Pro sont gérés directement par les boutiques officielles. L\'application ne collecte ni ne conserve vos données bancaires.\n\n6. Recherche de produits (Open Food Facts)\nLorsque vous scannez un code-barres, seul ce code est envoyé à l\'API publique d\'Open Food Facts pour récupérer les informations du produit.\n\n7. E-mails de support\nSi vous contactez le support par e-mail, vous pouvez choisir de joindre des données techniques de débogage (version, OS, ID utilisateur optionnel, statut Pro). Elles servent uniquement à traiter votre demande.\n\n8. Conservation et droits (Art. 15–22 RGPD)\nLes données cloud sont conservées tant que votre compte est actif. Vous pouvez :\n• Accéder à vos données et les exporter en CSV/PDF (portabilité).\n• Rectifier vos achats, listes, budgets et favoris dans l\'application.\n• Supprimer définitivement votre compte et vos données cloud dans Paramètres → Supprimer le compte.\n• Retirer votre consentement publicitaire dans Paramètres → Préférences de confidentialité des annonces.\n• Déposer une réclamation auprès de l\'autorité de protection des données compétente.\n\nPour toute demande liée à la confidentialité : $email\n\n9. Position GPS optionnelle (OpenStreetMap)\nUniquement si vous accordez la permission ou appuyez sur le bouton GPS, l\'application lit votre position pour suggérer des supermarchés proches via OpenStreetMap Overpass API. Les coordonnées ne sont envoyées au cloud que si vous les enregistrez volontairement dans un magasin.';
  }

  @override
  String get privacyPolicyTitle => 'Politique de Confidentialité';

  @override
  String get settingsAccountAndBackup => 'Compte et Sauvegarde (Pro)';

  @override
  String get settingsLanguageSystem => 'Système';

  @override
  String get settingsLoginForBackup =>
      'Connectez-vous avec Google pour activer la sauvegarde';

  @override
  String get settingsLoginFailed =>
      'Échec de la connexion. Veuillez réessayer.';

  @override
  String get settingsPrivacyPolicy => 'Politique de Confidentialité';

  @override
  String get system => 'Système';

  @override
  String get theme => 'Thème';

  @override
  String get proRequiredForHistory =>
      'Passez à la version Pro pour voir l\'historique des prix !';

  @override
  String get unlockPro => 'DÉVERROUILLER';

  @override
  String get upsellAction => 'S\'abonner Maintenant (Prix Annuel)';

  @override
  String get upsellFeature1 => 'Sauvegarde et Sync Multi-appareils';

  @override
  String get upsellFeature2 => 'Exportations CSV illimitées';

  @override
  String get upsellFeature3 => 'Expérience sans publicité';

  @override
  String get upsellFeature4 => 'Support Prioritaire';

  @override
  String get upsellHeadline => 'Débloquez le Potentiel Complet !';

  @override
  String get upsellRestore => 'Restaurer les Achats';

  @override
  String get upsellTitle => 'Passer à Glufri Pro';

  @override
  String get backupError => 'Erreur lors de la sauvegarde.';

  @override
  String get backupInProgress => 'Sauvegarde en cours...';

  @override
  String get backupSuccess => 'Sauvegarde terminée avec succès !';

  @override
  String get migrationDeleted => 'Données locales supprimées avec succès.';

  @override
  String get migrationDialogActionDelete => 'SUPPRIMER';

  @override
  String get migrationDialogActionIgnore => 'NON, LAISSER';

  @override
  String get migrationDialogActionMerge => 'OUI, FUSIONNER';

  @override
  String migrationDialogBody(int count) {
    return 'Vous avez $count achats sauvegardés sur cet appareil. Que voulez-vous faire ?';
  }

  @override
  String get migrationDialogTitle => 'Achats Locaux Détectés';

  @override
  String get migrationSuccess => 'Achats locaux fusionnés avec votre compte !';

  @override
  String get restoreConfirmationBody =>
      'Cela écrasera toutes les données locales avec les données sauvegardées dans le cloud. Continuer ?';

  @override
  String get restoreConfirmationTitle => 'Confirmation de Restauration';

  @override
  String get restoreError => 'Erreur lors de la restauration.';

  @override
  String get restoreInProgress => 'Restauration en cours...';

  @override
  String get restoreSuccess => 'Données restaurées avec succès !';

  @override
  String get settingsAuthError => 'Erreur d\'authentification';

  @override
  String get settingsBackupNow => 'Sauvegarder Maintenant';

  @override
  String get settingsLogout => 'Déconnexion';

  @override
  String get settingsRestoreFromCloud => 'Restaurer depuis le Cloud';

  @override
  String get deleteConfirmationMessage =>
      'Êtes-vous sûr de vouloir supprimer cet achat ? Cette action est irréversible.';

  @override
  String get deleteConfirmationTitle => 'Confirmation de Suppression';

  @override
  String get exportError => 'Erreur d\'exportation.';

  @override
  String genericError(Object error) {
    return 'Une erreur est survenue :\n$error';
  }

  @override
  String get invalidValue => 'Valeur non valide';

  @override
  String get listNotFound => 'Liste non trouvée ou supprimée.';

  @override
  String get optionalDetails => 'Détails optionnels';

  @override
  String get pdfCreationError => 'Erreur lors de la création du PDF.';

  @override
  String get purchaseDeletedSuccess => 'Achat supprimé avec succès.';

  @override
  String get requiredField => 'Champ obligatoire';

  @override
  String get shareError => 'Erreur de partage.';

  @override
  String get shoppingListError => 'Erreur lors du chargement des listes.';

  @override
  String get syncError => 'Erreur de synchronisation.';

  @override
  String get upsellSubtitle =>
      'Prenez le contrôle total de vos dépenses sans gluten.';

  @override
  String get proFeatureTitleBackup =>
      'Sauvegarde & Synchronisation Multi-appareils';

  @override
  String get proFeatureBodyBackup =>
      'Vos données sont précieuses. Sauvegardez chaque achat en toute sécurité dans le cloud. Vous changez de téléphone ou utilisez une tablette ? Retrouvez instantanément toutes vos données, listes et favoris synchronisés. Sécurité maximale, zéro souci.';

  @override
  String get proFeatureTitleLists => 'Listes de Courses Intelligentes';

  @override
  String get proFeatureBodyLists =>
      'La planification est essentielle. Créez des listes de courses illimitées, ajoutez des produits depuis vos favoris d\'un simple toucher et, une fois au supermarché, transformez la liste en un nouvel achat avec un seul bouton. Fini les bouts de papier ou les applications séparées.';

  @override
  String get proFeatureTitleFavorites => 'Produits Favoris Illimités';

  @override
  String get proFeatureBodyFavorites =>
      'Gagnez du temps à chaque course. Enregistrez les produits que vous achetez le plus souvent comme favoris, définissez un prix par défaut et ajoutez-les à vos listes ou à vos futurs achats en un éclair. Votre supermarché personnel, toujours dans votre poche.';

  @override
  String get proFeatureTitleBudget => 'Contrôle du Budget Mensuel';

  @override
  String get proFeatureBodyBudget =>
      'Combien dépensez-vous réellement pour le sans gluten ? Fixez des budgets mensuels totaux et spécifiques pour le sans gluten. Suivez vos dépenses en temps réel et voyez votre budget restant pendant que vous ajoutez des produits au panier. Fini les surprises à la fin du mois.';

  @override
  String get proFeatureTitleDetails =>
      'Détails de Produit Approfondis (avec OFF)';

  @override
  String get proFeatureBodyDetails =>
      'Faites des choix plus éclairés. Scannez un code-barres et découvrez immédiatement les ingrédients, les allergènes, le Nutri-Score et le degré de transformation (NOVA). Glufri devient votre assistant pour une course non seulement sans gluten, mais aussi plus saine.';

  @override
  String get proFeatureTitleHistory => 'Historique des Prix';

  @override
  String get proFeatureBodyHistory =>
      'Payez-vous le bon prix ? Lorsque vous scannez un produit que vous avez déjà acheté, Glufri Pro vous montre instantanément le dernier prix payé et vous avertit si vous dépensez plus. Faites vos courses comme un professionnel.';

  @override
  String get proFeatureTitleExport => 'Exportations Illimitées (PDF & CSV)';

  @override
  String get proFeatureBodyExport =>
      'Vos données, vos règles. Générez des rapports mensuels ou annuels en PDF, parfaits pour une analyse personnelle ou pour des déductions fiscales. Exportez les achats individuels au format CSV pour une analyse approfondie avec des feuilles de calcul. Contrôle total sur vos données de dépenses.';

  @override
  String get proFeatureTitleNoAds => 'Expérience Sans Interruption';

  @override
  String get proFeatureBodyNoAds =>
      'Concentrez-vous uniquement sur vos courses. La version Pro supprime toutes les publicités, vous offrant une expérience plus propre, plus rapide et sans distraction.';

  @override
  String get comparisonTitle => 'Comparer les Plans';

  @override
  String get featureHeader => 'Fonctionnalité';

  @override
  String get freeHeader => 'Gratuit';

  @override
  String get proHeader => 'PRO';

  @override
  String get settingsLanguageItalian => 'Italien';

  @override
  String get settingsLanguageEnglish => 'Anglais';

  @override
  String get navLists => 'Listes';

  @override
  String get navBudget => 'Budget';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmationTitle => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmationBody =>
      'Cette action supprimera définitivement votre compte et toutes les données enregistrées dans le cloud. Continuer ?';

  @override
  String get deleteAccountSuccess => 'Compte supprimé avec succès.';

  @override
  String get deleteAccountReauthRequired =>
      'Pour des raisons de sécurité, veuillez vous reconnecter avant de supprimer votre compte.';

  @override
  String get deleteAccountError => 'Erreur lors de la suppression du compte.';

  @override
  String budgetScreenTitle(Object month) {
    return 'Budget de $month';
  }

  @override
  String get spendingTrend => 'Aperçu des dépenses';

  @override
  String get budgetGlutenFree => 'Budget Sans Gluten';

  @override
  String get budgetTotal => 'Budget Total';

  @override
  String get budgetResidue => 'Budget restant';

  @override
  String get budgetInvalidAmount => 'Veuillez saisir un montant valide (>= 0).';

  @override
  String get addFavorite => 'Ajouter un favori';

  @override
  String get editFavorite => 'Modifier le favori';

  @override
  String favoriteRemoved(Object name) {
    return '\'$name\' retiré des favoris.';
  }

  @override
  String get favoriteDefaultPriceOptional => 'Prix par défaut (Optionnel)';

  @override
  String get noFavoritesYet => 'Vous n\'avez aucun produit favori.';

  @override
  String favoriteAddedToList(Object name) {
    return '\'$name\' ajouté à la liste.';
  }

  @override
  String get duplicateFavoriteWarning =>
      'Ce produit est déjà dans les favoris.';

  @override
  String get shoppingListsTitle => 'Listes de courses';

  @override
  String get noShoppingLists =>
      'Aucune liste de courses.\nAppuyez sur \'+\' pour en créer une.';

  @override
  String completedCount(Object checked, Object total) {
    return '$checked / $total terminés';
  }

  @override
  String deleteListConfirmation(Object name) {
    return 'Voulez-vous vraiment supprimer la liste \'$name\' ?';
  }

  @override
  String get newList => 'Nouvelle liste';

  @override
  String get createNewList => 'Créer une liste';

  @override
  String get renameList => 'Renommer la liste';

  @override
  String get listNameEmpty => 'Le nom ne peut pas être vide.';

  @override
  String get addOrUncheckItemToStart =>
      'Ajoutez ou décochez au moins un article pour commencer.';

  @override
  String get addManually => 'Ajouter manuellement';

  @override
  String get editItem => 'Modifier l\'article';

  @override
  String get shoppingListsLoadError => 'Erreur lors du chargement des listes.';

  @override
  String get purchaseDate => 'Date d\'achat';

  @override
  String get unsavedCartTitle => 'Quitter sans enregistrer ?';

  @override
  String get unsavedCartMessage =>
      'Vous avez des articles dans votre panier. Si vous quittez maintenant, ils seront perdus.';

  @override
  String get discard => 'Quitter';

  @override
  String get exportReport => 'Exporter le rapport';

  @override
  String get exportMonthlyReport => 'Exporter le rapport mensuel';

  @override
  String get exportAnnualReport => 'Exporter le rapport annuel';

  @override
  String get exportFullReport => 'Rapport complet';

  @override
  String get fullReportTitle => 'Rapport complet des dépenses';

  @override
  String reportTitleWithPeriod(Object period) {
    return 'Rapport des dépenses - $period';
  }

  @override
  String get pdfExportError => 'Erreur lors de la création du PDF.';

  @override
  String get noPurchasesToExport =>
      'Aucun achat à exporter pour la période sélectionnée.';

  @override
  String get filterByDate => 'Filtrer par date';

  @override
  String get clearDateFilter => 'Supprimer le filtre de date';

  @override
  String get onlyGlutenFreeFilter => 'Sans gluten uniquement';

  @override
  String get proPriceHistoryTeaser =>
      'Passez à Pro pour voir l\'historique des prix !';

  @override
  String get discover => 'DÉCOUVRIR';

  @override
  String get glutenWarningDetected =>
      'Attention : ce produit peut contenir du gluten selon Open Food Facts.';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get camera => 'Appareil photo';

  @override
  String get gallery => 'Galerie';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get scannerPermissionDenied =>
      'Autorisation caméra refusée ou indisponible.';

  @override
  String get toggleFlash => 'Flash';

  @override
  String get switchCamera => 'Changer de caméra';

  @override
  String get storeMatches => 'Magasins trouvés';

  @override
  String get purchaseNotFound => 'Achat introuvable ou supprimé.';

  @override
  String get restoreNoPurchasesFound =>
      'Aucun achat précédent trouvé à restaurer.';

  @override
  String get purchaseFailed => 'Achat échoué. Veuillez réessayer.';

  @override
  String get purchaseSuccess => 'Glufri Pro activé !';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Page $page sur $total';
  }

  @override
  String get pdfSummaryTitle => 'Résumé général';

  @override
  String get pdfTotalSpent => 'Dépenses totales :';

  @override
  String get pdfGlutenFreeSpent => 'Dépenses sans gluten :';

  @override
  String get pdfOtherSpent => 'Autres dépenses :';

  @override
  String pdfPurchaseTotal(Object amount) {
    return 'Total achat : $amount';
  }

  @override
  String get pdfColProduct => 'Produit';

  @override
  String get pdfColQty => 'Qté';

  @override
  String get pdfColUnitPrice => 'P. unitaire';

  @override
  String get pdfColSubtotal => 'Sous-total';

  @override
  String get offlineAuthRequired =>
      'Cette action nécessite une connexion Internet.';

  @override
  String get offlineFeatureUnavailable =>
      'Fonctionnalité indisponible hors ligne.';

  @override
  String get productDetails => 'Détails du produit';

  @override
  String get helpAndSupport => 'Aide et Support';

  @override
  String get noResultsFound => 'Aucun résultat trouvé.';

  @override
  String budgetRemainingAmount(String amount) {
    return 'Reste $amount €';
  }

  @override
  String budgetExceededAmount(String amount) {
    return 'Dépassé de $amount €';
  }

  @override
  String get budgetApproachingWarning =>
      'Attention : vous approchez de votre limite de budget mensuel.';

  @override
  String get budgetExceededWarning =>
      'Attention : vous avez dépassé votre budget mensuel !';

  @override
  String get budgetNotSetHint =>
      'Définissez une limite mensuelle ci-dessous pour suivre vos dépenses en temps réel.';

  @override
  String get budgetCopyPreviousMonth => 'Copier du mois dernier';

  @override
  String get budgetCleared => 'Budget réinitialisé.';

  @override
  String get budgetClearAction => 'Effacer';

  @override
  String get budgetCurrentMonthAction => 'Aujourd\'hui';

  @override
  String budgetPurchasesCount(int count) {
    return '$count achats ce mois-ci';
  }

  @override
  String budgetExceededOnSave(String amount) {
    return 'Achat enregistré ! Attention : budget mensuel dépassé de $amount €.';
  }

  @override
  String get faqSearchHint => 'Rechercher une question...';

  @override
  String get faqLoadError => 'Erreur lors du chargement des FAQ.';

  @override
  String get faqNoResults => 'Aucune réponse trouvée.';

  @override
  String get faqNotFoundPrompt => 'Vous n\'avez pas trouvé la réponse ?';

  @override
  String get contactSupport => 'Contacter le support';

  @override
  String get reportIssueTitle => 'Contacter le Support';

  @override
  String get reportIssueCategoryPrompt =>
      'Choisissez une catégorie pour nous aider à mieux comprendre le problème.';

  @override
  String get reportCategoryTechnical => 'Problème technique';

  @override
  String get reportCategoryFeature => 'Question sur une fonctionnalité';

  @override
  String get reportCategorySuggestion => 'Suggestion';

  @override
  String get reportCategoryOther => 'Autre';

  @override
  String get reportIssueDescriptionPrompt =>
      'Décrivez votre problème ou suggestion en détail.';

  @override
  String get reportIssueDescriptionHint =>
      'Plus vous donnez de détails, mieux nous pourrons vous aider...';

  @override
  String get reportIssueAttachDebug => 'Joindre les informations de débogage';

  @override
  String get reportIssueAttachDebugSubtitle =>
      'Aide à résoudre le problème plus rapidement.';

  @override
  String get reportIssueSendButton => 'Envoyer le rapport par e-mail';

  @override
  String reportIssueEmailError(String email) {
    return 'Impossible d\'ouvrir l\'application e-mail. Contactez-nous à $email';
  }

  @override
  String get reportIssueEmailBodyIntro =>
      'Décrivez ici votre problème ou suggestion :';

  @override
  String reportIssueEmailSubject(String category) {
    return 'Support Glufri : [$category]';
  }

  @override
  String get reportIssueDebugNotice =>
      'Ne modifiez pas les informations techniques ci-dessous.';

  @override
  String get settingsInfoSection => 'Informations et Confidentialité';

  @override
  String get settingsPrivacyPreferences =>
      'Préférences de confidentialité des annonces';

  @override
  String get settingsPrivacyPreferencesSubtitle =>
      'Gérer le consentement RGPD pour Google AdMob.';

  @override
  String get privacyPreferencesUpdated =>
      'Préférences de confidentialité mises à jour.';

  @override
  String get privacyPreferencesUnavailable =>
      'Les préférences de confidentialité des annonces ne sont pas requises ou indisponibles pour le moment.';

  @override
  String get aboutAppTitle => 'À propos de Glufri';

  @override
  String get aboutAppDescription =>
      'Suivez facilement vos achats sans gluten, budgets mensuels, listes de courses et produits favoris.';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get openSourceLicenses => 'Licences open-source';

  @override
  String get openFoodFactsAttributionTitle => 'Attribution Open Food Facts';

  @override
  String get openFoodFactsAttributionBody =>
      'Les données produits proviennent de la base ouverte Open Food Facts (licence ODbL).';

  @override
  String get openFoodFactsVisit => 'Visiter Open Food Facts';

  @override
  String get productProcessingNova => 'Transformation (NOVA)';

  @override
  String get productIngredients => 'Ingrédients';

  @override
  String get productAllergens => 'Allergènes';

  @override
  String get notAvailableShort => 'N/D';

  @override
  String get novaGroup1 => 'Non transformé';

  @override
  String get novaGroup2 => 'Peu transformé';

  @override
  String get novaGroup3 => 'Transformé';

  @override
  String get novaGroup4 => 'Ultra-transformé';

  @override
  String get savedStoresTitle => 'Magasins enregistrés';

  @override
  String get addStore => 'Nouveau magasin';

  @override
  String get editStore => 'Modifier le magasin';

  @override
  String get noSavedStores =>
      'Aucun magasin enregistré.\nAjoutez un magasin pour le sélectionner rapidement avec toutes ses infos.';

  @override
  String get storeSearchHint => 'Rechercher un magasin ou une ville...';

  @override
  String get storeSaved => 'Magasin enregistré.';

  @override
  String storeDeleted(String name) {
    return '\'$name\' supprimé.';
  }

  @override
  String get storeDuplicateWarning => 'Un magasin portant ce nom existe déjà.';

  @override
  String get storeNameLabel => 'Nom du magasin';

  @override
  String get storeBusinessName => 'Raison sociale (optionnel)';

  @override
  String get storeVatNumber => 'Numéro TVA (optionnel)';

  @override
  String get storeAddress => 'Adresse (optionnel)';

  @override
  String get storeCity => 'Ville';

  @override
  String get storePostalCode => 'Code postal';

  @override
  String get storeProvince => 'Région / Province';

  @override
  String get storeCountry => 'Pays';

  @override
  String get storePhone => 'Téléphone (optionnel)';

  @override
  String get storeNotes => 'Notes (optionnel)';

  @override
  String get storeCoordinates => 'Coordonnées GPS (optionnel)';

  @override
  String get storeUseCurrentLocation => 'Utiliser la position actuelle';

  @override
  String get storeLocationCaptured => 'Position enregistrée.';

  @override
  String get storeNearbyTitle => 'Près de vous :';

  @override
  String get storeNearbyLoading => 'Recherche de magasins à proximité...';

  @override
  String get storeNearbyNoneFound => 'Aucun magasin trouvé à proximité.';

  @override
  String get storeNearbyButtonTooltip => 'Suggérer les magasins proches (GPS)';

  @override
  String get storeLocationPermissionDenied =>
      'Autorisation de localisation refusée. Vous pouvez saisir le magasin manuellement.';

  @override
  String get storeLocationServiceDisabled =>
      'Activez le GPS pour rechercher les magasins proches.';

  @override
  String get storeSaveOptionalTooltip =>
      'Enregistrer ou modifier la fiche du magasin';

  @override
  String storeDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String get storeSavedBadge => 'Enregistré';

  @override
  String get storeFromHistoryBadge => 'Historique';

  @override
  String get receiptTitle => 'Ticket de caisse';

  @override
  String get receiptAddPhoto => 'Joindre une photo du ticket';

  @override
  String get receiptAttached => 'Ticket joint';

  @override
  String get receiptReplacePhoto => 'Remplacer le ticket';

  @override
  String get receiptRemovePhoto => 'Supprimer le ticket';

  @override
  String get receiptViewFullScreen => 'Voir le ticket';

  @override
  String get storeFilterHistoryTooltip => 'Afficher les achats dans ce magasin';

  @override
  String storeStatsSummary(int count, String total) {
    return '$count achats · $total €';
  }

  @override
  String get storeSaveDetailsButton => 'Enregistrer la fiche magasin';

  @override
  String get storeEditDetailsTooltip => 'Modifier la fiche magasin';

  @override
  String get celiacVoucherTitle => 'Mode Bon Cœliaque (ASL/SSN)';

  @override
  String get celiacVoucherSubtitle =>
      'Définissez rapidement le plafond mensuel sans gluten (D.M. 10 août 2018).';

  @override
  String get celiacVoucherShort => 'Bon Cœliaque';

  @override
  String get celiacVoucherActiveLabel => 'Bon Cœliaque (Sans Gluten)';

  @override
  String celiacVoucherPresetApplied(String amount) {
    return 'Bon Cœliaque défini à $amount €';
  }

  @override
  String get celiacVoucherAge6m5y => '6m–5a';

  @override
  String get celiacVoucherAge6_9 => '6–9a';

  @override
  String get celiacVoucherAge10_13M => '10–13a H';

  @override
  String get celiacVoucherAge10_13F => '10–13a F';

  @override
  String get celiacVoucherAge14_17M => '14–17a H';

  @override
  String get celiacVoucherAge14_17F => '14–17a F';

  @override
  String get celiacVoucherAge18_59M => '18–59a H';

  @override
  String get celiacVoucherAge18_59F => '18–59a F';

  @override
  String get celiacVoucherAge60M => '60+ H';

  @override
  String get celiacVoucherAge60F => '60+ F';

  @override
  String get statisticsTitle => 'Statistiques';

  @override
  String get statisticsRange6Months => '6 mois';

  @override
  String get statisticsRange12Months => '12 mois';

  @override
  String get statisticsTotalPeriod => 'Total période';

  @override
  String get statisticsAverageTicket => 'Moy. par achat';

  @override
  String get statisticsAverageMonthly => 'Moy. mensuelle';

  @override
  String get statisticsMonthlyTrend => 'Évolution mensuelle';

  @override
  String get statisticsMonthlyHint =>
      'Touchez une barre pour voir le détail du mois.';

  @override
  String get statisticsBreakdownTitle => 'Sans Gluten vs Autre';

  @override
  String get statisticsTopStoresTitle => 'Classement des magasins';

  @override
  String get statisticsNoData => 'Aucun achat sur la période sélectionnée.';

  @override
  String statisticsPurchasesShort(int count) {
    return '$count achats';
  }

  @override
  String statisticsGfShare(String percent) {
    return '$percent% SG';
  }

  @override
  String statisticsAverageShort(String amount) {
    return 'Moy. $amount €';
  }

  @override
  String get statisticsUnnamedStore => 'Magasin non précisé';

  @override
  String get statisticsOpenTooltip => 'Ouvrir les statistiques';

  @override
  String get receiptCropTitle => 'Recadrer le ticket';

  @override
  String get receiptCropHint =>
      'Faites glisser les 4 coins pour aligner le ticket.';

  @override
  String get receiptApplyCrop => 'Appliquer le recadrage';

  @override
  String get receiptAdjustCorners => 'Ajuster les coins';

  @override
  String get receiptSaveCropped => 'Enregistrer le ticket';

  @override
  String get receiptRotateTooltip => 'Pivoter à 90°';

  @override
  String get receiptAutoDetectTooltip => 'Détecter les coins automatiquement';

  @override
  String get receiptFullImageTooltip => 'Utiliser l\'image entière';

  @override
  String get receiptFilterOriginal => 'Original';

  @override
  String get receiptFilterEnhanced => 'Amélioré';

  @override
  String get receiptFilterBw => 'N/B';

  @override
  String get receiptCropAction => 'Recadrer / Redresser';

  @override
  String get receiptUpdated => 'Ticket mis à jour.';

  @override
  String get receiptProcessing => 'Traitement du ticket...';

  @override
  String get settingsCountry => 'Pays / Région';

  @override
  String get settingsCountryAuto => 'Automatique';

  @override
  String get settingsCountryItaly => 'Italie';

  @override
  String get settingsCountryOther => 'Autre';

  @override
  String get celiacVoucherConfigure => 'Configurer';

  @override
  String get celiacVoucherSheetTitle => 'Configurer le Bon Cœliaque (SSN/ASL)';

  @override
  String get celiacVoucherSheetSubtitle =>
      'Plafonds mensuels officiels D.M. 10 août 2018 (Italie).';

  @override
  String get celiacVoucherAgeGroupLabel => 'Tranche d\'âge';

  @override
  String get celiacVoucherGenderLabel => 'Sexe';

  @override
  String get celiacVoucherGenderMale => 'Homme';

  @override
  String get celiacVoucherGenderFemale => 'Femme';

  @override
  String get celiacVoucherMonthlyCapLabel => 'Plafond mensuel alloué';

  @override
  String get celiacVoucherPerMonth => '/mois';

  @override
  String get celiacVoucherAutoApplyTitle =>
      'Appliquer automatiquement chaque mois';

  @override
  String get celiacVoucherAutoApplySubtitle =>
      'Utiliser ce plafond pour les nouveaux mois sans le ressaisir.';

  @override
  String get celiacVoucherAutoBadge => 'Auto mensuel';

  @override
  String get celiacVoucherSaveAndApply => 'Enregistrer et appliquer';

  @override
  String get celiacVoucherDisable => 'Désactiver';

  @override
  String get celiacVoucherCompactSubtitle => 'Plafond mensuel SSN/ASL (Italie)';

  @override
  String get receiptZoomInTooltip => 'Zoomer';

  @override
  String get receiptZoomOutTooltip => 'Dézoomer';

  @override
  String get receiptZoomResetTooltip => 'Réinitialiser le zoom 1×';

  @override
  String get receiptShareTooltip => 'Partager le ticket';

  @override
  String get receiptZoomHint => 'Double-tape pour zoomer · Pincez jusqu\'à 6×';

  @override
  String get receiptAlreadyEnhancedNote =>
      'L\'amélioration a déjà été appliquée à ce ticket.';

  @override
  String get upsellValueTagline =>
      'Moins de 2 paquets de pâtes sans gluten par an.';

  @override
  String get upsellPlanYearly => 'Annuel';

  @override
  String get upsellPlanYearlySub =>
      'Renouvellement annuel automatique, résiliable à tout moment.';

  @override
  String get upsellPlanLifetime => 'À vie';

  @override
  String get upsellPlanLifetimeSub => 'Paiement unique · Aucun renouvellement.';

  @override
  String get upsellBestValueBadge => 'Le plus choisi';

  @override
  String get upsellPerYear => '/an';

  @override
  String get upsellOneTime => 'paiement unique';

  @override
  String upsellContinueWithPrice(String price) {
    return 'Continuer · $price';
  }

  @override
  String get upsellRenewalDisclaimer =>
      'L\'abonnement annuel se renouvelle automatiquement sauf résiliation au moins 24 heures avant l\'échéance dans les réglages du store.';

  @override
  String get upsellLifetimeDisclaimer =>
      'Paiement unique : débloquez Glufri Pro à vie sans aucun prélèvement récurrent.';

  @override
  String get upsellTermsOfUse => 'Conditions d\'utilisation';

  @override
  String get upsellUpgradeBanner => 'Passer à Glufri Pro';

  @override
  String get upsellUpgradeBannerSub =>
      'Zéro pub, sauvegarde cloud, listes et favoris illimités.';

  @override
  String get rewardedUnlockExportTitle => 'Exporter ce rapport gratuitement';

  @override
  String get rewardedUnlockExportBody =>
      'Regardez une courte vidéo pour débloquer gratuitement l\'export PDF/CSV, ou passez à Glufri Pro.';

  @override
  String get rewardedUnlockHistoryTitle => 'Débloquer l\'historique (24h)';

  @override
  String get rewardedUnlockHistoryBody =>
      'Regardez une courte vidéo pour accéder à l\'historique des prix et aux détails Open Food Facts pendant 24 heures, ou passez à Pro.';

  @override
  String get rewardedWatchVideoAction => 'Voir une courte vidéo';

  @override
  String get rewardedAdUnavailable =>
      'Vidéo indisponible pour le moment. Réessayez plus tard ou passez à Pro.';

  @override
  String get rewardedHistoryUnlocked =>
      'Historique des prix débloqué pour 24 heures !';

  @override
  String get freeLimitListsTitle => 'Limite de listes atteinte';

  @override
  String get freeLimitListsBody =>
      'L\'offre gratuite inclut 1 liste de courses. Passez à Glufri Pro pour des listes illimitées.';

  @override
  String get freeLimitFavoritesTitle => 'Limite de favoris atteinte';

  @override
  String get freeLimitFavoritesBody =>
      'L\'offre gratuite inclut jusqu\'à 15 favoris. Passez à Glufri Pro pour des favoris illimités.';

  @override
  String get statsProLocked12Months =>
      'Les statistiques sur 12 mois sont incluses dans Glufri Pro.';

  @override
  String get tableValueFree1 => '1';

  @override
  String get tableValueFree15 => '15';

  @override
  String get tableValueVideo => 'Vidéo';

  @override
  String get tableValueVideo24h => '24h Vidéo';

  @override
  String get tableValue6m => '6 mois';

  @override
  String get tableValue12m => '12 mois';

  @override
  String get tableValueZeroAds => 'Zéro';

  @override
  String get tableValueUnlimited => '∞';
}

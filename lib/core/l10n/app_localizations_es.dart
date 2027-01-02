// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get add => 'Añadir';

  @override
  String get appName => 'Glufri';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get continueAction => 'CONTINUAR';

  @override
  String get create => 'Crear';

  @override
  String get delete => 'Eliminar';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get edit => 'Editar';

  @override
  String get loading => 'Cargando...';

  @override
  String get or => 'o';

  @override
  String get price => 'Precio';

  @override
  String get productName => 'Nombre del Producto';

  @override
  String get quantity => 'Cantidad';

  @override
  String get save => 'Guardar';

  @override
  String get skip => 'Omitir';

  @override
  String get start => 'Empezar';

  @override
  String get store => 'Tienda';

  @override
  String get total => 'Total';

  @override
  String get unit => 'Unidad';

  @override
  String get undoAction => 'DESHACER';

  @override
  String get update => 'Actualizar';

  @override
  String get favoriteProducts => 'Productos Favoritos';

  @override
  String get forgotPasswordScreenTitle => 'Recuperar Contraseña';

  @override
  String get monthlyBudget => 'Presupuesto Mensual';

  @override
  String get purchaseHistory => 'Historial de Compras';

  @override
  String get scanBarcodeTitle => 'Escanear EAN-13';

  @override
  String get settings => 'Ajustes';

  @override
  String get shoppingLists => 'Listas de Compra';

  @override
  String get shoppingListsScreenTitle => 'Listas de Compra';

  @override
  String get onboardingScanBody =>
      'Usa la cámara para escanear el código de barras de los productos y añadirlos a tu carrito.';

  @override
  String get onboardingScanTitle => 'Escanear y Añadir';

  @override
  String get onboardingTrackBody =>
      'Guarda tus compras y consulta el historial para analizar tus gastos.';

  @override
  String get onboardingTrackTitle => 'Mantén Todo Bajo Control';

  @override
  String get onboardingWelcomeBody =>
      'Tu app para registrar compras sin gluten de forma rápida y sencilla.';

  @override
  String get onboardingWelcomeTitle => '¡Bienvenido a Glufri!';

  @override
  String get account => 'Cuenta';

  @override
  String get alreadyHaveAccount => '¿Ya tienes una cuenta? Inicia sesión';

  @override
  String get alreadyHaveAccountPrompt => '¿Ya tienes una cuenta?';

  @override
  String get backToLogin => 'Volver al Inicio de Sesión';

  @override
  String get confirmPassword => 'Confirmar Contraseña';

  @override
  String get email => 'Correo electrónico';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get forgotPasswordInstruction =>
      'Introduce el correo electrónico asociado a tu cuenta. Te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get forgotPasswordSubtitle =>
      '¡No hay problema! Introduce tu correo electrónico y te ayudaremos.';

  @override
  String get forgotPasswordTitle => '¿Contraseña Olvidada?';

  @override
  String get googleLoginFailed =>
      'Error al iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get invalidEmailError => 'Introduce un correo electrónico válido.';

  @override
  String loggedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String get login => 'Iniciar sesión';

  @override
  String get loginAction => 'INICIAR SESIÓN';

  @override
  String get loginError =>
      'Correo electrónico o contraseña no válidos. Inténtalo de nuevo.';

  @override
  String get loginToSaveData => 'Inicia sesión para guardar tus datos';

  @override
  String get loginSubtitle => 'Inicia sesión en tu cuenta para continuar.';

  @override
  String get loginSuccess => '¡Bienvenido/a!';

  @override
  String get loginWelcome => '¡Bienvenido de Nuevo!';

  @override
  String get loginWithGoogle => 'Iniciar sesión con Google';

  @override
  String get logoutSuccess => 'Sesión cerrada con éxito.';

  @override
  String get noAccount => '¿No tienes una cuenta? Regístrate';

  @override
  String get noAccountPrompt => '¿No tienes una cuenta?';

  @override
  String get password => 'Contraseña';

  @override
  String get passwordLengthError =>
      'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get passwordsDoNotMatchError => 'Las contraseñas no coinciden.';

  @override
  String get resetEmailError =>
      'Error al enviar el correo. La dirección podría no ser válida.';

  @override
  String get resetEmailSuccess =>
      'Correo de recuperación enviado con éxito. Revisa tu bandeja de entrada.';

  @override
  String get sendResetEmail => 'ENVIAR CORREO DE RECUPERACIÓN';

  @override
  String get signup => 'Registrarse';

  @override
  String get signupAction => 'REGISTRARSE';

  @override
  String get signupError =>
      'Error durante el registro. Inténtalo de nuevo. (ej. el correo electrónico ya podría estar en uso)';

  @override
  String get signupSubtitle => 'Crea una cuenta para guardar tus datos';

  @override
  String get signupTitle => 'Crea tu cuenta';

  @override
  String get user => 'Usuario';

  @override
  String get userGuest => 'Usuario Invitado';

  @override
  String get addItem => 'Añadir Producto';

  @override
  String get addProductToStart => 'Añade un producto para empezar.';

  @override
  String andMoreProducts(int count) {
    return '... y $count productos más.';
  }

  @override
  String get atStore => 'en';

  @override
  String get barcodeOptional => 'Código de Barras (Opcional)';

  @override
  String get editProduct => 'Editar Producto';

  @override
  String get editPurchase => 'Editar Compra';

  @override
  String get exportCsvPro => 'Exportar CSV (Pro)';

  @override
  String get exportPdfAnnualReport => 'Exportar Informe Anual';

  @override
  String get exportPdfCompleteReport => 'Informe Completo';

  @override
  String get exportPdfMonthlyReport => 'Exportar Informe Mensual';

  @override
  String get exportPdfReportTooltip => 'Exportar Informe';

  @override
  String get filterByDateTooltip => 'Filtrar por fecha';

  @override
  String get foundProducts => 'Productos encontrados:';

  @override
  String get genericPurchase => 'Compra genérica';

  @override
  String get glutenFree => 'Sin Gluten';

  @override
  String get glutenFreeProduct => 'Producto Sin Gluten';

  @override
  String get lastPrice => 'Último precio:';

  @override
  String get mainProducts => 'Productos principales:';

  @override
  String get mustBeGreaterThanZero => 'Debe ser > 0';

  @override
  String get newPurchase => 'Nueva Compra';

  @override
  String noProductsFoundFor(String query) {
    return 'No se encontraron productos para \"$query\"';
  }

  @override
  String get noPurchases =>
      'No se registraron compras.\n¡Pulsa \"+\" para empezar!';

  @override
  String get noStoreSpecified => 'No se especificó la tienda';

  @override
  String get other => 'Otros';

  @override
  String pdfReportTitleAnnual(String year) {
    return 'Informe de Gastos - $year';
  }

  @override
  String get pdfReportTitleComplete => 'Informe de Gastos Completo';

  @override
  String pdfReportTitleMonthly(String date) {
    return 'Informe de Gastos - $date';
  }

  @override
  String priceRange(Object max, Object min) {
    return 'Precios: de $min€ a $max€';
  }

  @override
  String get productHistoryTitle => '¡Producto ya comprado!';

  @override
  String get productNameCannotBeEmpty => 'El nombre no puede estar vacío';

  @override
  String get productNotFoundOrNetworkError =>
      'Producto no encontrado o error de red.';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: 'Ningún producto',
    );
    return '$_temp0';
  }

  @override
  String get purchaseDetail => 'Detalle de Compra';

  @override
  String purchaseExport(String store) {
    return 'Exportación de Compra Glufri - $store';
  }

  @override
  String get purchaseMarkedForDeletion => 'Compra eliminada.';

  @override
  String get purchaseSavedSuccess => '¡Compra guardada con éxito!';

  @override
  String purchasedXTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comprado $count veces',
      one: 'Comprado 1 vez',
      zero: 'Nunca comprado',
    );
    return '$_temp0';
  }

  @override
  String get removeDateFilterTooltip => 'Quitar filtro de fecha';

  @override
  String get savePurchase => 'Guardar Compra';

  @override
  String get scanBarcode => 'Escanear Código';

  @override
  String get searchPlaceholder => 'Buscar por tienda o producto...';

  @override
  String selectMonthOfYear(String year) {
    return 'Selecciona un Mes de $year';
  }

  @override
  String get shareSummary => 'Compartir Resumen';

  @override
  String get shareText =>
      '¡Aquí está mi última compra sin gluten registrada con la app Glufri! 🛒';

  @override
  String get storeHint => 'Ej. Supermercado Rossi';

  @override
  String get times => 'veces';

  @override
  String get totalGlutenFree => 'Total Sin Gluten';

  @override
  String get totalOther => 'Total Otros';

  @override
  String get totalOverall => 'Total General';

  @override
  String get trackedWith => 'Seguimiento con la App Glufri';

  @override
  String get weightVolumePieces => 'Peso / Volumen / Piezas';

  @override
  String get addFromFavorites => 'Añadir de Favoritos';

  @override
  String get addItemToShoppingList => 'Añadir Producto';

  @override
  String get addItemTooltip => 'Añadir elemento';

  @override
  String get addManual => 'Añadir manualmente';

  @override
  String checkedItems(String checked, String total) {
    return '$checked/$total completados';
  }

  @override
  String get createNewListTooltip => 'Nueva Lista';

  @override
  String get createListDialogTitle => 'Crear Nueva Lista';

  @override
  String deleteListConfirmationBody(String listName) {
    return '¿Estás seguro de que quieres eliminar la lista \'$listName\'?';
  }

  @override
  String get deleteListConfirmationTitle => 'Confirmar Eliminación';

  @override
  String get emptyShoppingList =>
      'No se encontraron listas de compra.\nPulsa \'+\' para crear una.';

  @override
  String itemAddedToList(String itemName) {
    return 'Se ha añadido \'$itemName\' a la lista.';
  }

  @override
  String get listName => 'Nombre de la lista';

  @override
  String get listNameEmptyError => 'El nombre no puede estar vacío.';

  @override
  String get noItemsInShoppingList =>
      'Añade o desmarca al menos un producto para empezar.';

  @override
  String get startPurchaseFromList => 'Empezar Compra desde la Lista';

  @override
  String get addEditFavoriteDialogAdd => 'Añadir Favorito';

  @override
  String get addEditFavoriteDialogEdit => 'Editar Favorito';

  @override
  String get addFavoriteProduct => 'Añadir Favorito';

  @override
  String get addFromFavoritesTooltip => 'Añadir de Favoritos';

  @override
  String get addToFavorites => 'Añadir a productos favoritos';

  @override
  String get defaultPrice => 'Precio Predeterminado (Opcional)';

  @override
  String deleteFavoriteConfirmationBody(String productName) {
    return '¿Estás seguro de que quieres eliminar \'$productName\' de tus favoritos?';
  }

  @override
  String favoriteProductRemoved(Object productName) {
    return '\'$productName\' eliminado de favoritos.';
  }

  @override
  String get noFavoriteProducts =>
      'Todavía no tienes productos favoritos.\nGuárdalos de una compra para encontrarlos aquí.';

  @override
  String get noFavoritesAvailable => 'No tienes ningún producto favorito.';

  @override
  String get selectFavorite => 'Selecciona un Favorito';

  @override
  String get settingsFavProducts => 'Productos Favoritos';

  @override
  String get budgetSaved => '¡Presupuesto guardado!';

  @override
  String get budgetSetGlutenFree => 'Presupuesto Sin Gluten';

  @override
  String get budgetSetTotal => 'Presupuesto Total';

  @override
  String budgetTitle(String monthYear) {
    return 'Presupuesto para $monthYear';
  }

  @override
  String get budgetTrend => 'Tendencia de Gasto';

  @override
  String get remainingBudget => 'Presupuesto Restante';

  @override
  String get saveBudget => 'Guardar Presupuesto';

  @override
  String get setBudget => 'Establecer Presupuestos';

  @override
  String get dark => 'Oscuro';

  @override
  String get language => 'Idioma';

  @override
  String get light => 'Claro';

  @override
  String privacyPolicyBody(String controller, String email) {
    return 'Política de Privacidad (RGPD – Reg. UE 2016/679)\n\n1. Responsable del tratamiento\nResponsable: $controller\nContacto de privacidad: $email\n\n2. Almacenamiento local en el dispositivo\nLas compras, presupuestos, favoritos y listas de la compra se guardan localmente en tu dispositivo mediante Hive. Sin cuenta en la nube, estos datos permanecen solo en tu dispositivo.\n\n3. Copia de seguridad en la nube opcional (Firebase)\nSi decides iniciar sesión con correo electrónico o Google Sign-In, tus datos se transmiten y almacenan en Google Firebase (Authentication y Cloud Firestore), vinculados exclusivamente a tu ID de usuario.\nBase legal: ejecución del servicio solicitado (Art. 6(1)(b) RGPD).\n\n4. Publicidad y consentimiento RGPD (Google AdMob)\nPara los usuarios del plan gratuito, la aplicación muestra anuncios banner e intersticiales de Google AdMob. En la UE/EEE/Reino Unido, los anuncios personalizados solo se solicitan con consentimiento mediante Google UMP.\nBase legal: consentimiento (Art. 6(1)(a) RGPD) o interés legítimo para anuncios no personalizados.\nPuedes modificar o retirar tu consentimiento en Ajustes → Preferencias de privacidad de anuncios.\n\n5. Compras dentro de la aplicación (Google Play / App Store)\nLas suscripciones Glufri Pro son gestionadas directamente por las tiendas oficiales. La app no recopila ni almacena datos de pago.\n\n6. Búsqueda de productos (Open Food Facts)\nAl escanear un código de barras, solo se envía dicho código a la API pública de Open Food Facts para obtener información del producto.\n\n7. Correos de soporte\nSi contactas con soporte por correo, puedes elegir si adjuntar información técnica de depuración (versión, SO, ID de usuario opcional, estado Pro). Se usa solo para responder a tu solicitud.\n\n8. Conservación y derechos (Art. 15–22 RGPD)\nLos datos en la nube se conservan mientras la cuenta esté activa. Puedes:\n• Acceder y exportar tus datos en CSV/PDF (portabilidad).\n• Rectificar compras, listas, presupuestos y favoritos en la app.\n• Eliminar definitivamente tu cuenta y datos en la nube en Ajustes → Eliminar cuenta.\n• Retirar el consentimiento publicitario en Ajustes → Preferencias de privacidad de anuncios.\n• Presentar una reclamación ante la Autoridad de Protección de Datos competente.\n\nPara consultas de privacidad: $email\n\n9. Ubicación GPS opcional (OpenStreetMap)\nSolo cuando das permiso o pulsas el botón GPS, la app lee tu ubicación para sugerir supermercados cercanos mediante OpenStreetMap Overpass API. Las coordenadas no se suben a la nube salvo que decidas guardarlas en una tienda.';
  }

  @override
  String get privacyPolicyTitle => 'Política de Privacidad';

  @override
  String get settingsAccountAndBackup => 'Cuenta y Copia de Seguridad (Pro)';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsLoginForBackup =>
      'Inicia sesión con Google para habilitar la copia de seguridad';

  @override
  String get settingsLoginFailed =>
      'Error al iniciar sesión. Inténtalo de nuevo.';

  @override
  String get settingsPrivacyPolicy => 'Política de Privacidad';

  @override
  String get system => 'Sistema';

  @override
  String get theme => 'Tema';

  @override
  String get proRequiredForHistory =>
      '¡Hazte Pro para ver el historial de precios!';

  @override
  String get unlockPro => 'DESBLOQUEAR';

  @override
  String get upsellAction => 'Suscríbete Ahora (Precio Anual)';

  @override
  String get upsellFeature1 =>
      'Copia de seguridad y sincronización Multi-dispositivo';

  @override
  String get upsellFeature2 => 'Exportaciones ilimitadas a CSV';

  @override
  String get upsellFeature3 => 'Experiencia sin publicidad';

  @override
  String get upsellFeature4 => 'Soporte Prioritario';

  @override
  String get upsellHeadline => '¡Desbloquea el Potencial Completo!';

  @override
  String get upsellRestore => 'Restaurar Compras';

  @override
  String get upsellTitle => 'Actualiza a Glufri Pro';

  @override
  String get backupError => 'Error durante la copia de seguridad.';

  @override
  String get backupInProgress => 'Copia de seguridad en curso...';

  @override
  String get backupSuccess => '¡Copia de seguridad completada con éxito!';

  @override
  String get migrationDeleted => 'Datos locales eliminados con éxito.';

  @override
  String get migrationDialogActionDelete => 'ELIMINAR';

  @override
  String get migrationDialogActionIgnore => 'NO, DEJARLOS';

  @override
  String get migrationDialogActionMerge => 'SÍ, FUSIONAR';

  @override
  String migrationDialogBody(int count) {
    return 'Tienes $count compras guardadas en este dispositivo. ¿Qué quieres hacer?';
  }

  @override
  String get migrationDialogTitle => 'Compras Locales Detectadas';

  @override
  String get migrationSuccess => '¡Compras locales fusionadas con tu cuenta!';

  @override
  String get restoreConfirmationBody =>
      'Esto sobrescribirá todos los datos locales con los datos guardados en la nube. ¿Continuar?';

  @override
  String get restoreConfirmationTitle => 'Confirmar Restauración';

  @override
  String get restoreError => 'Error durante la restauración.';

  @override
  String get restoreInProgress => 'Restauración en curso...';

  @override
  String get restoreSuccess => '¡Datos restaurados con éxito!';

  @override
  String get settingsAuthError => 'Error de autenticación';

  @override
  String get settingsBackupNow => 'Hacer Copia de Seguridad Ahora';

  @override
  String get settingsLogout => 'Cerrar sesión';

  @override
  String get settingsRestoreFromCloud => 'Restaurar desde la Nube';

  @override
  String get deleteConfirmationMessage =>
      '¿Estás seguro de que quieres eliminar esta compra? La acción es irreversible.';

  @override
  String get deleteConfirmationTitle => 'Confirmar Eliminación';

  @override
  String get exportError => 'Error de exportación.';

  @override
  String genericError(Object error) {
    return 'Ocurrió un error:\n$error';
  }

  @override
  String get invalidValue => 'Valor no válido';

  @override
  String get listNotFound => 'Lista no encontrada o eliminada.';

  @override
  String get optionalDetails => 'Detalles opcionales';

  @override
  String get pdfCreationError => 'Error al crear el PDF.';

  @override
  String get purchaseDeletedSuccess => 'Compra eliminada con éxito.';

  @override
  String get requiredField => 'Campo obligatorio';

  @override
  String get shareError => 'Error al compartir.';

  @override
  String get shoppingListError => 'Error al cargar las listas.';

  @override
  String get syncError => 'Error de sincronización.';

  @override
  String get upsellSubtitle =>
      'Toma el control total de tus gastos sin gluten.';

  @override
  String get proFeatureTitleBackup =>
      'Copia de Seguridad y Sincronización Multi-dispositivo';

  @override
  String get proFeatureBodyBackup =>
      'Tus datos son valiosos. Guarda cada compra de forma segura en la nube. ¿Cambias de teléfono o usas una tableta? Encuentra al instante todos tus datos, listas y favoritos sincronizados. Máxima seguridad, cero preocupaciones.';

  @override
  String get proFeatureTitleLists => 'Listas de Compras Inteligentes';

  @override
  String get proFeatureBodyLists =>
      'La planificación es todo. Crea listas de compras ilimitadas, agrega productos de tus favoritos con un toque y, una vez en el supermercado, convierte la lista en una nueva compra con un solo botón. Nunca más notas de papel o aplicaciones separadas.';

  @override
  String get proFeatureTitleFavorites => 'Productos Favoritos Ilimitados';

  @override
  String get proFeatureBodyFavorites =>
      'Ahorra tiempo en cada compra. Guarda los productos que compras más a menudo como favoritos, establece un precio predeterminado y agrégalos a tus listas o futuras compras en un instante. Tu supermercado personal, siempre en tu bolsillo.';

  @override
  String get proFeatureTitleBudget => 'Control de Presupuesto Mensual';

  @override
  String get proFeatureBodyBudget =>
      '¿Cuánto gastas realmente en productos sin gluten? Establece presupuestos mensuales totales y específicos para el gluten-free. Rastrea tus gastos en tiempo real y ve tu presupuesto restante mientras añades productos al carrito. No más sorpresas a fin de mes.';

  @override
  String get proFeatureTitleDetails =>
      'Detalles de Producto Profundos (con OFF)';

  @override
  String get proFeatureBodyDetails =>
      'Toma decisiones más conscientes. Escanea un código de barras y descubre al instante ingredientes, alérgenos, el Nutri-Score y el grado de procesamiento (NOVA). Glufri se convierte en tu asistente para una compra no solo sin gluten, sino también más saludable.';

  @override
  String get proFeatureTitleHistory => 'Historial de Precios';

  @override
  String get proFeatureBodyHistory =>
      '¿Estás pagando el precio correcto? Cuando escaneas un producto que ya has comprado, Glufri Pro te muestra al instante el último precio pagado y te avisa si estás gastando más. Compra como un profesional.';

  @override
  String get proFeatureTitleExport => 'Exportaciones Ilimitadas (PDF y CSV)';

  @override
  String get proFeatureBodyExport =>
      'Tus datos, tus reglas. Genera informes mensuales o anuales en PDF, perfectos para análisis personales o deducciones fiscales. Exporta las compras individuales en formato CSV para un análisis profundo con hojas de cálculo. Control total sobre tus datos de gasto.';

  @override
  String get proFeatureTitleNoAds => 'Experiencia Sin Interrupciones';

  @override
  String get proFeatureBodyNoAds =>
      'Concéntrate solo en tu compra. La versión Pro elimina toda la publicidad, ofreciéndote una experiencia más limpia, rápida y sin distracciones.';

  @override
  String get comparisonTitle => 'Compara Planes';

  @override
  String get featureHeader => 'Funcionalidad';

  @override
  String get freeHeader => 'Free';

  @override
  String get proHeader => 'PRO';

  @override
  String get settingsLanguageItalian => 'Italiano';

  @override
  String get settingsLanguageEnglish => 'Inglés';

  @override
  String get navLists => 'Listas';

  @override
  String get navBudget => 'Presupuesto';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get deleteAccount => 'Eliminar Cuenta';

  @override
  String get deleteAccountConfirmationTitle => 'Eliminar Cuenta';

  @override
  String get deleteAccountConfirmationBody =>
      'Esta acción eliminará permanentemente tu cuenta y todos los datos guardados en la nube. ¿Continuar?';

  @override
  String get deleteAccountSuccess => 'Cuenta eliminada con éxito.';

  @override
  String get deleteAccountReauthRequired =>
      'Por seguridad, vuelve a iniciar sesión antes de eliminar tu cuenta.';

  @override
  String get deleteAccountError => 'Error al eliminar la cuenta.';

  @override
  String budgetScreenTitle(Object month) {
    return 'Presupuesto de $month';
  }

  @override
  String get spendingTrend => 'Resumen de Gastos';

  @override
  String get budgetGlutenFree => 'Presupuesto Sin Gluten';

  @override
  String get budgetTotal => 'Presupuesto Total';

  @override
  String get budgetResidue => 'Presupuesto Restante';

  @override
  String get budgetInvalidAmount => 'Introduce un importe válido (>= 0).';

  @override
  String get addFavorite => 'Añadir Favorito';

  @override
  String get editFavorite => 'Editar Favorito';

  @override
  String favoriteRemoved(Object name) {
    return '\'$name\' eliminado de favoritos.';
  }

  @override
  String get favoriteDefaultPriceOptional => 'Precio por Defecto (Opcional)';

  @override
  String get noFavoritesYet => 'No tienes productos favoritos.';

  @override
  String favoriteAddedToList(Object name) {
    return '\'$name\' añadido a la lista.';
  }

  @override
  String get duplicateFavoriteWarning => 'Este producto ya está en favoritos.';

  @override
  String get shoppingListsTitle => 'Listas de la Compra';

  @override
  String get noShoppingLists =>
      'No hay listas de la compra.\nPulsa \'+\' para crear una.';

  @override
  String completedCount(Object checked, Object total) {
    return '$checked / $total completados';
  }

  @override
  String deleteListConfirmation(Object name) {
    return '¿Seguro que quieres eliminar la lista \'$name\'?';
  }

  @override
  String get newList => 'Nueva Lista';

  @override
  String get createNewList => 'Crear Nueva Lista';

  @override
  String get renameList => 'Renombrar Lista';

  @override
  String get listNameEmpty => 'El nombre no puede estar vacío.';

  @override
  String get addOrUncheckItemToStart =>
      'Añade o desmarca al menos un artículo para empezar.';

  @override
  String get addManually => 'Añadir manualmente';

  @override
  String get editItem => 'Editar Artículo';

  @override
  String get shoppingListsLoadError => 'Error al cargar las listas.';

  @override
  String get purchaseDate => 'Fecha de compra';

  @override
  String get unsavedCartTitle => '¿Salir sin guardar?';

  @override
  String get unsavedCartMessage =>
      'Tienes productos en el carrito. Si sales ahora, se perderán.';

  @override
  String get discard => 'Salir';

  @override
  String get exportReport => 'Exportar Informe';

  @override
  String get exportMonthlyReport => 'Exportar Informe Mensual';

  @override
  String get exportAnnualReport => 'Exportar Informe Anual';

  @override
  String get exportFullReport => 'Informe Completo';

  @override
  String get fullReportTitle => 'Informe Completo de Gastos';

  @override
  String reportTitleWithPeriod(Object period) {
    return 'Informe de Gastos - $period';
  }

  @override
  String get pdfExportError => 'Error al crear el PDF.';

  @override
  String get noPurchasesToExport =>
      'No hay compras para exportar en el periodo seleccionado.';

  @override
  String get filterByDate => 'Filtrar por fecha';

  @override
  String get clearDateFilter => 'Quitar filtro de fecha';

  @override
  String get onlyGlutenFreeFilter => 'Solo Sin Gluten';

  @override
  String get proPriceHistoryTeaser =>
      '¡Pásate a Pro para ver el historial de precios!';

  @override
  String get discover => 'DESCUBRIR';

  @override
  String get glutenWarningDetected =>
      'Atención: este producto puede contener gluten según Open Food Facts.';

  @override
  String get addPhoto => 'Añadir foto';

  @override
  String get camera => 'Cámara';

  @override
  String get gallery => 'Galería';

  @override
  String get removePhoto => 'Eliminar foto';

  @override
  String get scannerPermissionDenied =>
      'Permiso de cámara denegado o no disponible.';

  @override
  String get toggleFlash => 'Linterna';

  @override
  String get switchCamera => 'Cambiar cámara';

  @override
  String get storeMatches => 'Tiendas encontradas';

  @override
  String get purchaseNotFound => 'Compra no encontrada o eliminada.';

  @override
  String get restoreNoPurchasesFound =>
      'No se encontraron compras anteriores para restaurar.';

  @override
  String get purchaseFailed => 'Compra fallida. Inténtalo de nuevo.';

  @override
  String get purchaseSuccess => '¡Glufri Pro activado!';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Página $page de $total';
  }

  @override
  String get pdfSummaryTitle => 'Resumen General';

  @override
  String get pdfTotalSpent => 'Gasto Total:';

  @override
  String get pdfGlutenFreeSpent => 'Gasto Sin Gluten:';

  @override
  String get pdfOtherSpent => 'Otros Gastos:';

  @override
  String pdfPurchaseTotal(Object amount) {
    return 'Total Compra: $amount';
  }

  @override
  String get pdfColProduct => 'Producto';

  @override
  String get pdfColQty => 'Cant.';

  @override
  String get pdfColUnitPrice => 'P. Unitario';

  @override
  String get pdfColSubtotal => 'Subtotal';

  @override
  String get offlineAuthRequired => 'Esta acción requiere conexión a Internet.';

  @override
  String get offlineFeatureUnavailable => 'Función no disponible sin conexión.';

  @override
  String get productDetails => 'Detalles del producto';

  @override
  String get helpAndSupport => 'Ayuda y Soporte';

  @override
  String get noResultsFound => 'No se encontraron resultados.';

  @override
  String budgetRemainingAmount(String amount) {
    return 'Quedan $amount €';
  }

  @override
  String budgetExceededAmount(String amount) {
    return 'Excedido por $amount €';
  }

  @override
  String get budgetApproachingWarning =>
      'Atención: estás cerca de tu límite de presupuesto mensual.';

  @override
  String get budgetExceededWarning =>
      '¡Atención: has superado tu presupuesto mensual!';

  @override
  String get budgetNotSetHint =>
      'Configura un límite mensual abajo para controlar tus gastos en tiempo real.';

  @override
  String get budgetCopyPreviousMonth => 'Copiar del mes pasado';

  @override
  String get budgetCleared => 'Presupuesto restablecido.';

  @override
  String get budgetClearAction => 'Borrar';

  @override
  String get budgetCurrentMonthAction => 'Hoy';

  @override
  String budgetPurchasesCount(int count) {
    return '$count compras este mes';
  }

  @override
  String budgetExceededOnSave(String amount) {
    return '¡Compra guardada! Atención: presupuesto mensual superado por $amount €.';
  }

  @override
  String get faqSearchHint => 'Buscar una pregunta...';

  @override
  String get faqLoadError => 'Error al cargar las preguntas frecuentes.';

  @override
  String get faqNoResults => 'No se encontraron respuestas.';

  @override
  String get faqNotFoundPrompt => '¿No encontraste tu respuesta?';

  @override
  String get contactSupport => 'Contactar soporte';

  @override
  String get reportIssueTitle => 'Contactar Soporte';

  @override
  String get reportIssueCategoryPrompt =>
      'Elige una categoría para ayudarnos a entender mejor el problema.';

  @override
  String get reportCategoryTechnical => 'Problema técnico';

  @override
  String get reportCategoryFeature => 'Pregunta sobre una función';

  @override
  String get reportCategorySuggestion => 'Sugerencia';

  @override
  String get reportCategoryOther => 'Otro';

  @override
  String get reportIssueDescriptionPrompt =>
      'Describe tu problema o sugerencia en detalle.';

  @override
  String get reportIssueDescriptionHint =>
      'Cuantos más detalles aportes, mejor podremos ayudarte...';

  @override
  String get reportIssueAttachDebug => 'Adjuntar información de depuración';

  @override
  String get reportIssueAttachDebugSubtitle =>
      'Ayuda a resolver el problema más rápido.';

  @override
  String get reportIssueSendButton => 'Enviar informe por correo';

  @override
  String reportIssueEmailError(String email) {
    return 'No se pudo abrir la app de correo. Contáctanos en $email';
  }

  @override
  String get reportIssueEmailBodyIntro =>
      'Describe aquí tu problema o sugerencia:';

  @override
  String reportIssueEmailSubject(String category) {
    return 'Soporte Glufri: [$category]';
  }

  @override
  String get reportIssueDebugNotice =>
      'No modifiques la información técnica siguiente.';

  @override
  String get settingsInfoSection => 'Información y Privacidad';

  @override
  String get settingsPrivacyPreferences =>
      'Preferencias de privacidad de anuncios';

  @override
  String get settingsPrivacyPreferencesSubtitle =>
      'Gestiona el consentimiento RGPD de Google AdMob.';

  @override
  String get privacyPreferencesUpdated =>
      'Preferencias de privacidad actualizadas.';

  @override
  String get privacyPreferencesUnavailable =>
      'Las preferencias de privacidad de anuncios no son necesarias o no están disponibles ahora.';

  @override
  String get aboutAppTitle => 'Acerca de Glufri';

  @override
  String get aboutAppDescription =>
      'Controla fácilmente tus compras sin gluten, presupuestos mensuales, listas de la compra y productos favoritos.';

  @override
  String appVersionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get openFoodFactsAttributionTitle => 'Atribución a Open Food Facts';

  @override
  String get openFoodFactsAttributionBody =>
      'Los datos de productos provienen de la base de datos abierta Open Food Facts (licencia ODbL).';

  @override
  String get openFoodFactsVisit => 'Visitar Open Food Facts';

  @override
  String get productProcessingNova => 'Procesamiento (NOVA)';

  @override
  String get productIngredients => 'Ingredientes';

  @override
  String get productAllergens => 'Alérgenos';

  @override
  String get notAvailableShort => 'N/D';

  @override
  String get novaGroup1 => 'No procesado';

  @override
  String get novaGroup2 => 'Poco procesado';

  @override
  String get novaGroup3 => 'Procesado';

  @override
  String get novaGroup4 => 'Ultraprocesado';

  @override
  String get savedStoresTitle => 'Tiendas guardadas';

  @override
  String get addStore => 'Nueva tienda';

  @override
  String get editStore => 'Editar tienda';

  @override
  String get noSavedStores =>
      'No hay tiendas guardadas.\nAñade una tienda para seleccionarla rápidamente con todos sus datos.';

  @override
  String get storeSearchHint => 'Buscar tienda o ciudad...';

  @override
  String get storeSaved => 'Tienda guardada.';

  @override
  String storeDeleted(String name) {
    return '\'$name\' eliminada.';
  }

  @override
  String get storeDuplicateWarning => 'Ya existe una tienda con este nombre.';

  @override
  String get storeNameLabel => 'Nombre de la tienda';

  @override
  String get storeBusinessName => 'Razón social (opcional)';

  @override
  String get storeVatNumber => 'NIF / IVA (opcional)';

  @override
  String get storeAddress => 'Dirección (opcional)';

  @override
  String get storeCity => 'Ciudad';

  @override
  String get storePostalCode => 'Código postal';

  @override
  String get storeProvince => 'Provincia';

  @override
  String get storeCountry => 'País';

  @override
  String get storePhone => 'Teléfono (opcional)';

  @override
  String get storeNotes => 'Notas (opcional)';

  @override
  String get storeCoordinates => 'Coordenadas GPS (opcional)';

  @override
  String get storeUseCurrentLocation => 'Usar ubicación actual';

  @override
  String get storeLocationCaptured => 'Ubicación obtenida.';

  @override
  String get storeNearbyTitle => 'Cerca de ti:';

  @override
  String get storeNearbyLoading => 'Buscando supermercados cercanos...';

  @override
  String get storeNearbyNoneFound => 'No se encontraron supermercados cerca.';

  @override
  String get storeNearbyButtonTooltip => 'Sugerir supermercados cercanos (GPS)';

  @override
  String get storeLocationPermissionDenied =>
      'Permiso de ubicación denegado. Puedes introducir la tienda manualmente.';

  @override
  String get storeLocationServiceDisabled =>
      'Activa el GPS para buscar supermercados cercanos.';

  @override
  String get storeSaveOptionalTooltip => 'Guardar o editar datos de la tienda';

  @override
  String storeDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String get storeSavedBadge => 'Guardada';

  @override
  String get storeFromHistoryBadge => 'Historial';

  @override
  String get receiptTitle => 'Ticket';

  @override
  String get receiptAddPhoto => 'Adjuntar foto del ticket';

  @override
  String get receiptAttached => 'Ticket adjuntado';

  @override
  String get receiptReplacePhoto => 'Reemplazar ticket';

  @override
  String get receiptRemovePhoto => 'Eliminar ticket';

  @override
  String get receiptViewFullScreen => 'Ver ticket';

  @override
  String get storeFilterHistoryTooltip => 'Mostrar compras en esta tienda';

  @override
  String storeStatsSummary(int count, String total) {
    return '$count compras · $total €';
  }

  @override
  String get storeSaveDetailsButton => 'Guardar ficha de tienda';

  @override
  String get storeEditDetailsTooltip => 'Editar ficha de tienda';

  @override
  String get celiacVoucherTitle => 'Modo Bono Celíaco (ASL/SSN)';

  @override
  String get celiacVoucherSubtitle =>
      'Establece rápidamente el límite mensual sin gluten (D.M. 10 ago 2018).';

  @override
  String get celiacVoucherShort => 'Bono Celíaco';

  @override
  String get celiacVoucherActiveLabel => 'Bono Celíaco (Sin Gluten)';

  @override
  String celiacVoucherPresetApplied(String amount) {
    return 'Bono Celíaco ajustado a $amount €';
  }

  @override
  String get celiacVoucherAge6m5y => '6m–5a';

  @override
  String get celiacVoucherAge6_9 => '6–9a';

  @override
  String get celiacVoucherAge10_13M => '10–13a H';

  @override
  String get celiacVoucherAge10_13F => '10–13a M';

  @override
  String get celiacVoucherAge14_17M => '14–17a H';

  @override
  String get celiacVoucherAge14_17F => '14–17a M';

  @override
  String get celiacVoucherAge18_59M => '18–59a H';

  @override
  String get celiacVoucherAge18_59F => '18–59a M';

  @override
  String get celiacVoucherAge60M => '60+ H';

  @override
  String get celiacVoucherAge60F => '60+ M';

  @override
  String get statisticsTitle => 'Estadísticas';

  @override
  String get statisticsRange6Months => '6 meses';

  @override
  String get statisticsRange12Months => '12 meses';

  @override
  String get statisticsTotalPeriod => 'Total periodo';

  @override
  String get statisticsAverageTicket => 'Media por compra';

  @override
  String get statisticsAverageMonthly => 'Media mensual';

  @override
  String get statisticsMonthlyTrend => 'Tendencia mensual';

  @override
  String get statisticsMonthlyHint =>
      'Toca una barra para ver el detalle del mes.';

  @override
  String get statisticsBreakdownTitle => 'Sin Gluten vs Otros';

  @override
  String get statisticsTopStoresTitle => 'Ranking de supermercados';

  @override
  String get statisticsNoData => 'Sin compras en el periodo seleccionado.';

  @override
  String statisticsPurchasesShort(int count) {
    return '$count compras';
  }

  @override
  String statisticsGfShare(String percent) {
    return '$percent% SG';
  }

  @override
  String statisticsAverageShort(String amount) {
    return 'Media $amount €';
  }

  @override
  String get statisticsUnnamedStore => 'Tienda no especificada';

  @override
  String get statisticsOpenTooltip => 'Abrir estadísticas';

  @override
  String get receiptCropTitle => 'Recortar ticket';

  @override
  String get receiptCropHint =>
      'Arrastra las 4 esquinas para alinear el ticket.';

  @override
  String get receiptApplyCrop => 'Aplicar recorte';

  @override
  String get receiptAdjustCorners => 'Ajustar esquinas';

  @override
  String get receiptSaveCropped => 'Guardar ticket';

  @override
  String get receiptRotateTooltip => 'Rotar 90°';

  @override
  String get receiptAutoDetectTooltip => 'Detectar esquinas automáticamente';

  @override
  String get receiptFullImageTooltip => 'Usar imagen completa';

  @override
  String get receiptFilterOriginal => 'Original';

  @override
  String get receiptFilterEnhanced => 'Mejorado';

  @override
  String get receiptFilterBw => 'B/N';

  @override
  String get receiptCropAction => 'Recortar / Enderezar';

  @override
  String get receiptUpdated => 'Ticket actualizado.';

  @override
  String get receiptProcessing => 'Procesando ticket...';

  @override
  String get settingsCountry => 'País / Región';

  @override
  String get settingsCountryAuto => 'Automático';

  @override
  String get settingsCountryItaly => 'Italia';

  @override
  String get settingsCountryOther => 'Otro';

  @override
  String get celiacVoucherConfigure => 'Configurar';

  @override
  String get celiacVoucherSheetTitle => 'Configurar Bono Celíaco (SSN/ASL)';

  @override
  String get celiacVoucherSheetSubtitle =>
      'Límites mensuales oficiales según D.M. 10 ago 2018 (Italia).';

  @override
  String get celiacVoucherAgeGroupLabel => 'Grupo de edad';

  @override
  String get celiacVoucherGenderLabel => 'Sexo';

  @override
  String get celiacVoucherGenderMale => 'Hombre';

  @override
  String get celiacVoucherGenderFemale => 'Mujer';

  @override
  String get celiacVoucherMonthlyCapLabel => 'Tope mensual disponible';

  @override
  String get celiacVoucherPerMonth => '/mes';

  @override
  String get celiacVoucherAutoApplyTitle => 'Aplicar automáticamente cada mes';

  @override
  String get celiacVoucherAutoApplySubtitle =>
      'Usa este tope en nuevos meses sin volver a configurarlo.';

  @override
  String get celiacVoucherAutoBadge => 'Auto mensual';

  @override
  String get celiacVoucherSaveAndApply => 'Guardar y aplicar';

  @override
  String get celiacVoucherDisable => 'Desactivar';

  @override
  String get celiacVoucherCompactSubtitle => 'Tope mensual SSN/ASL (Italia)';

  @override
  String get receiptZoomInTooltip => 'Acercar';

  @override
  String get receiptZoomOutTooltip => 'Alejar';

  @override
  String get receiptZoomResetTooltip => 'Restablecer zoom 1×';

  @override
  String get receiptShareTooltip => 'Compartir ticket';

  @override
  String get receiptZoomHint => 'Doble toque para ampliar · Pellizca hasta 6×';

  @override
  String get receiptAlreadyEnhancedNote =>
      'La mejora ya se aplicó a este ticket.';

  @override
  String get upsellValueTagline =>
      'Menos de 2 paquetes de pasta sin gluten al año.';

  @override
  String get upsellPlanYearly => 'Anual';

  @override
  String get upsellPlanYearlySub =>
      'Renovación automática anual, cancela cuando quieras.';

  @override
  String get upsellPlanLifetime => 'Para siempre';

  @override
  String get upsellPlanLifetimeSub => 'Pago único · Sin renovación.';

  @override
  String get upsellBestValueBadge => 'Más elegido';

  @override
  String get upsellPerYear => '/año';

  @override
  String get upsellOneTime => 'pago único';

  @override
  String upsellContinueWithPrice(String price) {
    return 'Continuar · $price';
  }

  @override
  String get upsellRenewalDisclaimer =>
      'La suscripción anual se renueva automáticamente salvo cancelación al menos 24 horas antes del vencimiento en los ajustes de la tienda.';

  @override
  String get upsellLifetimeDisclaimer =>
      'Pago único: desbloquea Glufri Pro para siempre sin cargos recurrentes.';

  @override
  String get upsellTermsOfUse => 'Términos de uso';

  @override
  String get upsellUpgradeBanner => 'Pásate a Glufri Pro';

  @override
  String get upsellUpgradeBannerSub =>
      'Sin anuncios, copia en la nube, listas y favoritos ilimitados.';

  @override
  String get rewardedUnlockExportTitle => 'Exporta este informe gratis';

  @override
  String get rewardedUnlockExportBody =>
      'Mira un breve vídeo para desbloquear gratis la exportación PDF/CSV, o pásate a Glufri Pro para exportaciones ilimitadas.';

  @override
  String get rewardedUnlockHistoryTitle => 'Desbloquear historial (24h)';

  @override
  String get rewardedUnlockHistoryBody =>
      'Mira un breve vídeo para acceder al historial de precios y detalles de Open Food Facts durante 24 horas, o pásate a Pro.';

  @override
  String get rewardedWatchVideoAction => 'Ver vídeo corto';

  @override
  String get rewardedAdUnavailable =>
      'Vídeo no disponible ahora. Inténtalo en breve o pásate a Pro.';

  @override
  String get rewardedHistoryUnlocked =>
      '¡Historial de precios desbloqueado por 24 horas!';

  @override
  String get freeLimitListsTitle => 'Límite de listas alcanzado';

  @override
  String get freeLimitListsBody =>
      'El plan gratuito incluye 1 lista de la compra. Pásate a Glufri Pro para crear listas ilimitadas.';

  @override
  String get freeLimitFavoritesTitle => 'Límite de favoritos alcanzado';

  @override
  String get freeLimitFavoritesBody =>
      'El plan gratuito incluye hasta 15 favoritos. Pásate a Glufri Pro para favoritos ilimitados.';

  @override
  String get statsProLocked12Months =>
      'Las estadísticas de 12 meses están incluidas en Glufri Pro.';

  @override
  String get tableValueFree1 => '1';

  @override
  String get tableValueFree15 => '15';

  @override
  String get tableValueVideo => 'Vídeo';

  @override
  String get tableValueVideo24h => '24h Vídeo';

  @override
  String get tableValue6m => '6 meses';

  @override
  String get tableValue12m => '12 meses';

  @override
  String get tableValueZeroAds => 'Cero';

  @override
  String get tableValueUnlimited => '∞';
}

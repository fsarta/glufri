/// Configurazione centralizzata dei riferimenti legali e di contatto dell'app.
///
/// TODO: Prima della pubblicazione sugli store, sostituisci [dataControllerName],
/// [privacyEmail] e [supportEmail] con i tuoi riferimenti reali definitivi.
class AppLegalConfig {
  AppLegalConfig._();

  /// Nome del titolare del trattamento dei dati (Art. 13 GDPR).
  static const String dataControllerName = 'Glufri (Titolare da configurare)';

  /// Email dedicata alle richieste relative alla privacy / GDPR.
  static const String privacyEmail = 'privacy@glufri.app';

  /// Email dedicata al supporto tecnico agli utenti.
  static const String supportEmail = 'support@glufri.app';

  /// Sito ufficiale Open Food Facts per l'attribuzione dei dati (licenza ODbL).
  static const String openFoodFactsUrl = 'https://world.openfoodfacts.org';

  /// Termini d'uso standard (Apple EULA) per le schermate di abbonamento/acquisti in-app.
  /// TODO: Sostituire con URL dedicato ai Termini d'uso di Glufri prima del rilascio definitivo.
  static const String termsOfUseUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
}

import 'package:glufri/features/settings/data/models/faq_model.dart';

/// Restituisce un set di FAQ locali di fallback nella lingua richiesta
/// (con fallback su inglese `en`), usate offline o se Firestore `faqs` è vuota.
List<FaqModel> getLocalFallbackFaqs(String languageCode) {
  final normalized = _fallbackData.containsKey(languageCode)
      ? languageCode
      : 'en';
  final items = _fallbackData[normalized]!;
  return [
    for (int i = 0; i < items.length; i++)
      FaqModel(
        id: 'local_faq_${i + 1}',
        question: items[i].question,
        answer: items[i].answer,
        keywords: items[i].keywords,
      ),
  ];
}

class _LocalFaqEntry {
  final String question;
  final String answer;
  final List<String> keywords;
  const _LocalFaqEntry({
    required this.question,
    required this.answer,
    required this.keywords,
  });
}

const Map<String, List<_LocalFaqEntry>> _fallbackData = {
  'it': [
    _LocalFaqEntry(
      question: "L'app funziona anche senza connessione Internet?",
      answer:
          "Sì. Tutti gli acquisti, le liste della spesa, i preferiti e i budget vengono salvati localmente sul dispositivo. La connessione serve solo per il backup cloud, la ricerca prodotti su Open Food Facts e gli annunci.",
      keywords: ['offline', 'internet', 'connessione', 'backup', 'locale'],
    ),
    _LocalFaqEntry(
      question: 'Come funziona la scansione dei codici a barre?',
      answer:
          "Quando scansioni un codice a barre, Glufri interroga il database pubblico Open Food Facts inviando solo il codice numerico per recuperare nome, ingredienti, allergeni, Nutri-Score e un avviso se è rilevato glutine.",
      keywords: ['barcode', 'scanner', 'codice', 'glutine', 'open food facts'],
    ),
    _LocalFaqEntry(
      question: 'Come si imposta e monitora il budget mensile?',
      answer:
          "Apri la scheda Budget (funzione Pro), inserisci un limite per Senza Glutine e/o Totale e premi Salva Budget. Vedrai percentuali, importo rimanente, avvisi all'80%, un banner in Home e l'impatto live mentre crei un acquisto.",
      keywords: ['budget', 'limite', 'mensile', 'spesa', 'sforato'],
    ),
    _LocalFaqEntry(
      question: 'Cosa include Glufri Pro e come ripristinare un acquisto?',
      answer:
          "Glufri Pro rimuove la pubblicità e sblocca backup/sync cloud, liste della spesa, preferiti, budget mensile, dettagli nutrizionali avanzati ed export PDF/CSV. Per ripristinare l'abbonamento su un nuovo dispositivo usa 'Ripristina Acquisti' nella schermata Pro.",
      keywords: ['pro', 'abbonamento', 'ripristina', 'acquisto', 'pubblicità'],
    ),
    _LocalFaqEntry(
      question: 'Come posso esportare i miei dati in PDF o CSV?',
      answer:
          "Dalla Cronologia Acquisti puoi esportare il report mensile o completo in PDF con l'icona in alto a destra. Dal dettaglio di un singolo acquisto puoi esportarlo anche in CSV.",
      keywords: ['export', 'pdf', 'csv', 'esporta', 'report', 'condividi'],
    ),
    _LocalFaqEntry(
      question: 'Come eliminare il mio account e gestire il consenso GDPR?',
      answer:
          "Puoi eliminare definitivamente il tuo account e tutti i dati cloud da Impostazioni → Elimina Account. Per modificare o revocare il consenso pubblicitario (Google AdMob) vai in Impostazioni → Preferenze privacy annunci.",
      keywords: ['gdpr', 'privacy', 'elimina', 'account', 'consenso', 'dati'],
    ),
  ],
  'en': [
    _LocalFaqEntry(
      question: 'Does the app work offline?',
      answer:
          'Yes. All purchases, shopping lists, favorites, and budgets are stored locally on your device. An Internet connection is only needed for cloud backup, Open Food Facts product lookup, and ads.',
      keywords: ['offline', 'internet', 'connection', 'backup', 'local'],
    ),
    _LocalFaqEntry(
      question: 'How does barcode scanning work?',
      answer:
          'When you scan a barcode, Glufri sends only the barcode number to the public Open Food Facts database to fetch the name, ingredients, allergens, Nutri-Score, and a warning if gluten is detected.',
      keywords: ['barcode', 'scanner', 'gluten', 'open food facts'],
    ),
    _LocalFaqEntry(
      question: 'How do I set and track a monthly budget?',
      answer:
          'Open the Budget tab (Pro feature), enter a limit for Gluten-Free and/or Total spending, and tap Save Budget. You will see percentages, remaining amount, warnings at 80%, a Home banner, and live updates during a shopping session.',
      keywords: ['budget', 'limit', 'monthly', 'spending', 'remaining'],
    ),
    _LocalFaqEntry(
      question: 'What does Glufri Pro include and how do I restore purchases?',
      answer:
          "Glufri Pro removes ads and unlocks cloud backup/sync, shopping lists, favorites, monthly budgets, detailed nutrition info, and PDF/CSV export. Tap 'Restore Purchases' on the Pro screen to restore your subscription.",
      keywords: ['pro', 'subscription', 'restore', 'purchase', 'ads'],
    ),
    _LocalFaqEntry(
      question: 'How can I export my data as PDF or CSV?',
      answer:
          'From Purchase History, tap the PDF icon in the top bar to export a monthly or full report. From any purchase detail screen, you can also export it as CSV.',
      keywords: ['export', 'pdf', 'csv', 'report', 'share'],
    ),
    _LocalFaqEntry(
      question: 'How do I delete my account and manage GDPR consent?',
      answer:
          'You can permanently delete your account and all cloud data from Settings → Delete Account. To update or withdraw ad consent (Google AdMob), go to Settings → Ad privacy preferences.',
      keywords: ['gdpr', 'privacy', 'delete', 'account', 'consent', 'data'],
    ),
  ],
  'de': [
    _LocalFaqEntry(
      question: 'Funktioniert die App auch offline?',
      answer:
          'Ja. Alle Einkäufe, Einkaufslisten, Favoriten und Budgets werden lokal auf deinem Gerät gespeichert. Eine Internetverbindung ist nur für Cloud-Backup, Open Food Facts und Werbung nötig.',
      keywords: ['offline', 'internet', 'verbindung', 'backup', 'lokal'],
    ),
    _LocalFaqEntry(
      question: 'Wie funktioniert der Barcode-Scanner?',
      answer:
          'Beim Scannen wird nur die Barcode-Nummer an die öffentliche Datenbank Open Food Facts gesendet, um Name, Zutaten, Allergene, Nutri-Score und einen Glutenhinweis abzurufen.',
      keywords: ['barcode', 'scanner', 'gluten', 'open food facts'],
    ),
    _LocalFaqEntry(
      question: 'Wie lege ich ein Monatsbudget fest?',
      answer:
          'Öffne den Tab Budget (Pro-Funktion), gib ein Limit für Glutenfrei und/oder Gesamt ein und tippe auf Budget speichern. Du siehst Prozente, Restbetrag, Warnungen ab 80%, ein Home-Banner und Live-Rückmeldung im Einkauf.',
      keywords: ['budget', 'limit', 'monatlich', 'ausgaben'],
    ),
    _LocalFaqEntry(
      question: 'Was bietet Glufri Pro und wie stelle ich Käufe wieder her?',
      answer:
          "Glufri Pro entfernt Werbung und schaltet Cloud-Backup, Listen, Favoriten, Budgets, Nährwertdetails sowie PDF/CSV-Export frei. Nutze 'Käufe wiederherstellen' auf der Pro-Seite.",
      keywords: ['pro', 'abo', 'wiederherstellen', 'werbung'],
    ),
    _LocalFaqEntry(
      question: 'Wie exportiere ich meine Daten als PDF oder CSV?',
      answer:
          'Im Einkaufsverlauf kannst du über das PDF-Symbol oben einen Bericht exportieren. In der Detailansicht eines Einkaufs ist auch ein CSV-Export möglich.',
      keywords: ['export', 'pdf', 'csv', 'bericht', 'teilen'],
    ),
    _LocalFaqEntry(
      question: 'Wie lösche ich mein Konto und verwalte DSGVO-Einwilligungen?',
      answer:
          'Du kannst dein Konto und alle Cloud-Daten unter Einstellungen → Konto löschen dauerhaft entfernen. Werbeeinwilligungen (Google AdMob) änderst du unter Einstellungen → Datenschutz für Werbung.',
      keywords: ['dsgvo', 'gdpr', 'datenschutz', 'löschen', 'konto', 'einwilligung'],
    ),
  ],
  'es': [
    _LocalFaqEntry(
      question: '¿Funciona la aplicación sin conexión a Internet?',
      answer:
          'Sí. Todas las compras, listas, favoritos y presupuestos se guardan localmente en tu dispositivo. Solo necesitas conexión para la copia en la nube, Open Food Facts y los anuncios.',
      keywords: ['offline', 'internet', 'conexión', 'copia', 'local'],
    ),
    _LocalFaqEntry(
      question: '¿Cómo funciona el escáner de códigos de barras?',
      answer:
          'Al escanear un código de barras, Glufri envía únicamente ese número a la base pública Open Food Facts para obtener nombre, ingredientes, alérgenos, Nutri-Score y un aviso si contiene gluten.',
      keywords: ['barcode', 'código', 'escáner', 'gluten', 'open food facts'],
    ),
    _LocalFaqEntry(
      question: '¿Cómo configuro y controlo el presupuesto mensual?',
      answer:
          'Abre la pestaña Presupuesto (función Pro), introduce un límite Sin Gluten y/o Total y pulsa Guardar Presupuesto. Verás porcentajes, saldo restante, alertas al 80%, un banner en Inicio y seguimiento en vivo al comprar.',
      keywords: ['presupuesto', 'límite', 'mensual', 'gasto'],
    ),
    _LocalFaqEntry(
      question: '¿Qué incluye Glufri Pro y cómo restaurar compras?',
      answer:
          "Glufri Pro elimina anuncios y desbloquea copia en la nube, listas, favoritos, presupuestos, detalles nutricionales y exportación PDF/CSV. Usa 'Restaurar compras' en la pantalla Pro.",
      keywords: ['pro', 'suscripción', 'restaurar', 'anuncios'],
    ),
    _LocalFaqEntry(
      question: '¿Cómo exportar mis datos en PDF o CSV?',
      answer:
          'Desde el Historial de Compras puedes exportar un informe PDF con el icono superior. Desde el detalle de una compra también puedes exportarla en CSV.',
      keywords: ['exportar', 'pdf', 'csv', 'informe', 'compartir'],
    ),
    _LocalFaqEntry(
      question: '¿Cómo eliminar mi cuenta y gestionar el consentimiento RGPD?',
      answer:
          'Puedes eliminar tu cuenta y todos tus datos en la nube en Ajustes → Eliminar cuenta. Para gestionar el consentimiento de anuncios (Google AdMob), ve a Ajustes → Preferencias de privacidad de anuncios.',
      keywords: ['rgpd', 'gdpr', 'privacidad', 'eliminar', 'cuenta', 'consentimiento'],
    ),
  ],
  'fr': [
    _LocalFaqEntry(
      question: "L'application fonctionne-t-elle hors ligne ?",
      answer:
          'Oui. Tous vos achats, listes, favoris et budgets sont stockés localement sur votre appareil. Internet est nécessaire uniquement pour la sauvegarde cloud, Open Food Facts et les annonces.',
      keywords: ['offline', 'hors ligne', 'internet', 'sauvegarde', 'local'],
    ),
    _LocalFaqEntry(
      question: 'Comment fonctionne le scan de codes-barres ?',
      answer:
          "Lors du scan, seul le numéro du code-barres est envoyé à la base publique Open Food Facts pour récupérer le nom, les ingrédients, les allergènes, le Nutri-Score et un avertissement en cas de gluten.",
      keywords: ['code-barres', 'scan', 'gluten', 'open food facts'],
    ),
    _LocalFaqEntry(
      question: 'Comment définir et suivre un budget mensuel ?',
      answer:
          "Ouvrez l'onglet Budget (fonction Pro), saisissez une limite Sans Gluten et/ou Totale puis appuyez sur Enregistrer le budget. Vous verrez les pourcentages, le reste disponible, des alertes à 80 %, une bannière sur l'accueil et le suivi en direct pendant vos courses.",
      keywords: ['budget', 'limite', 'mensuel', 'dépense'],
    ),
    _LocalFaqEntry(
      question: 'Que comprend Glufri Pro et comment restaurer un achat ?',
      answer:
          "Glufri Pro supprime les publicités et débloque la sauvegarde cloud, les listes, les favoris, les budgets, les détails nutritionnels et l'export PDF/CSV. Utilisez 'Restaurer les achats' sur l'écran Pro.",
      keywords: ['pro', 'abonnement', 'restaurer', 'publicités'],
    ),
    _LocalFaqEntry(
      question: 'Comment exporter mes données en PDF ou CSV ?',
      answer:
          "Depuis l'Historique des achats, touchez l'icône PDF en haut pour exporter un rapport. Depuis le détail d'un achat, vous pouvez aussi l'exporter en CSV.",
      keywords: ['export', 'pdf', 'csv', 'rapport', 'partager'],
    ),
    _LocalFaqEntry(
      question: 'Comment supprimer mon compte et gérer le consentement RGPD ?',
      answer:
          'Vous pouvez supprimer définitivement votre compte et toutes vos données cloud dans Paramètres → Supprimer le compte. Pour modifier votre consentement publicitaire (Google AdMob), allez dans Paramètres → Préférences de confidentialité des annonces.',
      keywords: ['rgpd', 'gdpr', 'confidentialité', 'supprimer', 'compte', 'consentement'],
    ),
  ],
};

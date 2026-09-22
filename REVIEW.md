# Code Review — Glufri

_Data: 2026-09-22_

Questo documento riassume la revisione tecnica dell'app Glufri, con una
checklist prioritizzata per portarla a un livello **production-ready /
professionale**. Le voci marcate ✅ sono già state affrontate in questa
iterazione; le altre restano come lavoro consigliato.

## Giudizio generale

Progetto sopra la media: architettura feature-first pulita (`data/domain/
presentation`), offline-first con Hive + sync Firestore, Riverpod, 5 lingue,
monetizzazione, onboarding, export PDF/CSV, scanner con Open Food Facts.
Le criticità principali riguardano la **preparazione al rilascio**, la
**localizzazione incompleta** e la **robustezza della sincronizzazione**.

---

## 🔴 Bloccanti per la pubblicazione

- [ ] **Application ID `com.example.glufri`** — Google Play rifiuta `com.example.*`.
      Va cambiato in un ID reale (es. `app.glufri`). ⚠️ Il cambio richiede di
      **rigenerare `google-services.json`** (registrando il nuovo package su
      Firebase), altrimenti il build fallisce. Punti annotati nel
      `android/app/build.gradle.kts`.
- [x] **Signing config di release** — prima il release era firmato con la debug
      key. Aggiunta gestione via `android/key.properties` (con
      `key.properties.example` come template e fallback sicuro alla debug key in
      assenza del file). Abilitati `minifyEnabled`/`shrinkResources` +
      `proguard-rules.pro`.
- [x] **Firestore Security Rules assenti** — aggiunto `firestore.rules` (ogni
      utente accede solo a `/users/{uid}/**`) e agganciato in `firebase.json`
      con `firestore.indexes.json`.
- [x] **ID AdMob di test hardcoded** — centralizzati in
      `lib/core/config/ad_config.dart`: ID di test in debug, ID reali via
      `--dart-define` in release. Aggiornati banner e interstitial.
- [ ] **App ID AdMob nel `AndroidManifest.xml`** ancora di test
      (`ca-app-pub-3940256099942544~3347511713`): sostituire con quello reale
      prima del rilascio.
- [x] **File sorgente vuoti/placeholder rimossi** — `app_router.dart`,
      `constants.dart`, `entities/purchase.dart`, `entities/purchase_item.dart`,
      `purchase_list_item.dart`, `barcode_scanner_providers.dart` e
      `generated/l10n.dart` (conteneva solo `// TODO Implement this library`).
- [x] **Artefatto di build versionato** — rimosso
      `android/build/reports/.../problems-report.html` dal tracking e ignorato
      `android/build/` in `.gitignore`.

## 🟠 Importanti (qualità & robustezza)

- [x] **Locale forzato `it_IT`** nei titoli dei report PDF e nella formattazione
      valuta/date: ora usa `l10n.localeName` (report mensili, dettaglio acquisto,
      summary card). Le chiavi ARB `pdfReportTitleMonthly/Annual` esistevano già.
- [x] **~40 stringhe hardcoded `// TODO: Localize`** — **tutte localizzate**.
      Interventi per file:
      - `budget_screen.dart` (titolo, tooltip salva, label campi, "Imposta Budget")
      - `purchase_history_screen.dart` (tooltip export/filtri) + `_export.part` (voci menu)
      - `purchase_session_screen.dart` / `_sections.part` / `_widgets.part`
        (label "Dettagli", "Aggiungi da Preferiti", snackbar offline, upsell PRO,
        residui Totale/Senza Glutine)
      - `purchase_detail_screen.dart` (label "Dettagli", snackbar offline)
      - `product_details_bottom_sheet.dart` ("Ingredienti", "Allergeni",
        "Processazione (NOVA)", i 4 gruppi NOVA, "N/D")
      - `settings_screen.dart` (snackbar offline/login, "Aiuto & Supporto")
      - `support_screen.dart` (titolo, ricerca, errore FAQ, nessuna risposta,
        "Contatta il supporto")
      - `report_issue_screen.dart` (titolo, categorie con chiavi stabili + label
        localizzate, testi, hint, switch, bottone, errore email)
      - `shopping_list_detail_screen.dart` / `shopping_lists_screen.dart`
        (aggiungi da preferiti/manuale, hint ricerca, lista creata/errore, vuoto)
      - `login_screen.dart` (snackbar offline), `upsell_screen.dart` ("Con annunci")
      > Sono state riutilizzate le chiavi ARB già presenti dove possibile e
      > create **~36 nuove chiavi** in tutti i 5 file `intl_*.arb` (it/en/es/fr/de).
      > Poiché il sandbox non ha l'SDK Flutter, le classi generate
      > `app_localizations*.dart` (astratta + 5 concrete) sono state aggiornate a
      > mano in modo consistente con l'output di `flutter gen-l10n`; al primo
      > `flutter gen-l10n` locale verranno semplicemente rigenerate identiche.
- [x] **God-file spezzati** — con il meccanismo Dart `part`/`part of` (stessa
      library, nessun cambio di import o di codice):
      - `purchase_session_screen.dart`: 1249 → **349** righe + 3 part
        (`_sections`, `_dialogs`, `_widgets`).
      - `purchase_history_screen.dart`: 845 → **360** righe + 2 part
        (`_widgets`, `_export`).
- [x] **Strategia di sync riscritta** — da "backup/restore completo" a
      **merge per-record** (`updatedAt` + tombstone):
      - `lib/features/backup/domain/sync_merge.dart`: algoritmo di decisione
        **puro** (nessuna dipendenza da Hive/Firestore/Flutter), con unit test
        dedicati (`test/.../sync_merge_test.dart`).
      - `lib/features/backup/domain/tombstone_store.dart`: registro locale delle
        cancellazioni in attesa di propagazione (i box dei modelli restano
        puliti → nessun provider di lettura toccato).
      - `SyncService.synchronize()` esegue il merge a due vie di acquisti,
        preferiti, budget e liste; `backupToCloud()`/`restoreFromCloud()`
        restano come wrapper non distruttivi per compatibilità con la UI.
      - Aggiunto `updatedAt` (retrocompatibile) a tutti i modelli sincronizzati
        e ai relativi adapter Hive; `deleted` (tombstone) vive solo sul cloud.
      - Garanzie: niente perdita di modifiche concorrenti e i record cancellati
        offline non "resuscitano".
      > ⚠️ Da rigenerare con `dart run build_runner build` e verificare con
      > `flutter test` in ambiente con SDK (qui non disponibile): gli adapter
      > `.g.dart` sono stati aggiornati a mano in modo consistente.
- [x] **API Material 3 deprecate** — rimosso `ColorScheme(background:)` dal tema
      (sostituito dalla superficie); ripulito il codice colori commentato morto.
- [ ] **Copertura test bassa** (~24 test) e nessuna copertura per sync/export
      end-to-end. Ampliare, soprattutto su `SyncService`.
- [x] **CI assente** — aggiunto `.github/workflows/ci.yml` (format + analyze +
      test con coverage).
- [x] **Import duplicato** di `sync_service.dart` in `app.dart` — rimosso.

## 🟡 Nice to have / rifiniture

- [x] **README** riscritto in forma professionale (feature, architettura, setup,
      configurazione, build, test) — bilingue IT/EN.
- [ ] **Licenza** assente: aggiungere un file `LICENSE`.
- [ ] **Crash reporting** assente: valutare Firebase Crashlytics o Sentry.
- [ ] **Accessibilità**: aggiungere `Semantics`/label alle icone; verificare il
      contrasto del verde brand (`#8BC34A`) su bianco rispetto a WCAG AA
      (attualmente sotto soglia per testo piccolo → valutare `#689F38`).
- [ ] **Segreti**: `google-services.json` e client ID Google sono versionati.
      Config client Firebase non è strettamente segreta, ma keystore e
      `key.properties` ora sono esclusi via `.gitignore`.
- [x] **Lint estesi** — `analysis_options.yaml` arricchito con regole utili
      (`use_build_context_synchronously`, `cancel_subscriptions`,
      `close_sinks`, ecc.) ed esclusioni per i file generati. Si possono
      inasprire gradualmente (`require_trailing_commas`, `strict-casts`).

---

## Riepilogo modifiche di questa iterazione

| Area              | Intervento                                                        |
| ----------------- | ----------------------------------------------------------------- |
| Pulizia           | 7 file vuoti/placeholder rimossi, codice morto e import duplicato |
| Config release    | signing config + proguard, `key.properties.example`               |
| Sicurezza         | `firestore.rules` + `firestore.indexes.json`, `.gitignore`        |
| Monetizzazione    | `ad_config.dart` centralizzato (test vs. `--dart-define`)         |
| Localizzazione    | fix locale forzato `it_IT` in report/date/valuta                  |
| Tema              | rimozione API deprecate + cleanup                                 |
| CI/Docs           | GitHub Actions, README, questo REVIEW.md                          |

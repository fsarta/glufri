# Glufri — Gluten-Free Purchase Tracker

Glufri è un'app Flutter **offline-first** per tracciare gli acquisti di prodotti
senza glutine, monitorare la spesa e fare scelte alimentari più consapevoli.
I dati vivono sul dispositivo (Hive) e possono essere sincronizzati sul cloud
(Firebase) con un account, per backup e utilizzo multi-dispositivo.

> 🇬🇧 An offline-first Flutter app to track gluten-free grocery purchases,
> monitor spending and make more informed food choices. Data lives on-device
> (Hive) and can be synced to the cloud (Firebase) with an account.

---

## ✨ Funzionalità

- 🧾 **Sessioni di acquisto**: aggiungi prodotti manualmente o via scanner di
  codici a barre, con quantità, prezzo unitario e prezzo al kg/l.
- 📷 **Scanner + Open Food Facts**: recupero automatico di nome, immagine,
  ingredienti, allergeni, Nutri-Score e gruppo NOVA.
- 📊 **Cronologia e report**: acquisti raggruppati per anno/mese, con totali
  gluten-free vs. regolari.
- 📄 **Export PDF & CSV**: report mensili, annuali o completi (feature Pro).
- 🛒 **Liste della spesa** e ⭐ **prodotti preferiti**.
- 💶 **Budget mensili** con avanzamento in tempo reale (feature Pro).
- ☁️ **Backup & sync cloud** con Firebase Auth (email + Google) e Firestore.
- 🌍 **5 lingue**: italiano, inglese, spagnolo, francese, tedesco.
- 🌗 Tema chiaro/scuro, onboarding, monetizzazione (IAP Pro + banner AdMob).

## 🏗️ Architettura

Struttura **feature-first** con separazione a livelli per ogni feature:

```
lib/
├── core/            # config (tema, l10n, ad), providers, utils, widget condivisi
└── features/
    ├── purchase/    # acquisti (cuore dell'app)
    │   ├── data/         # models (Hive), datasources, repositories
    │   ├── domain/       # entities, repository interfaces, services
    │   └── presentation/ # screens, widgets, providers (Riverpod)
    ├── shopping_list/
    ├── favorites/
    ├── budget/
    ├── backup/      # auth + sync
    ├── monetization/
    ├── scanner/
    ├── settings/
    ├── onboarding/
    └── shell/       # scaffold di navigazione principale
```

**Stack tecnologico**

| Ambito            | Scelta                                   |
| ----------------- | ---------------------------------------- |
| State management  | Riverpod (`flutter_riverpod`)            |
| Persistenza local | Hive                                     |
| Backend / sync    | Firebase (Auth, Firestore)               |
| API prodotti      | Open Food Facts                          |
| Localizzazione    | `flutter_localizations` + `gen-l10n`     |
| Monetizzazione    | `in_app_purchase`, `google_mobile_ads`   |

## 🚀 Setup del progetto

1. **Installa Flutter** (canale stable):
   ```bash
   flutter --version
   ```
2. **Installa le dipendenze:**
   ```bash
   flutter pub get
   ```
3. **Genera le localizzazioni:**
   ```bash
   flutter gen-l10n
   ```
4. **Genera il codice (Hive / adapters):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. **Avvia l'app:**
   ```bash
   flutter run
   ```

## 🔐 Configurazione (Firebase, AdMob, firma)

- **Firebase**: la configurazione client (`android/app/google-services.json`,
  `lib/firebase_options.dart`) è generata con
  [FlutterFire CLI](https://firebase.flutter.dev/docs/cli):
  ```bash
  flutterfire configure
  ```
- **Firestore Security Rules**: definite in [`firestore.rules`](firestore.rules)
  (ogni utente accede solo ai propri dati). Deploy:
  ```bash
  firebase deploy --only firestore:rules
  ```
- **AdMob**: gli ID sono gestiti in `lib/core/config/ad_config.dart`. In debug
  vengono usati gli ID di test di Google; in release si passano quelli reali:
  ```bash
  flutter build appbundle \
    --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-XXXX/YYYY \
    --dart-define=ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-XXXX/ZZZZ
  ```
- **Firma di release Android**: copia `android/key.properties.example` in
  `android/key.properties` e compila i valori (file ignorato da git).

## 🧪 Test & qualità

```bash
flutter analyze          # analisi statica (lint estesi in analysis_options.yaml)
flutter test             # unit + widget test
flutter test --coverage  # con copertura (coverage/lcov.info)
```

La pipeline CI (`.github/workflows/ci.yml`) esegue automaticamente
format-check, analyze e test su ogni push e pull request.

## 📦 Build di release

```bash
# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ipa --release
```

> Prima della pubblicazione consulta [`REVIEW.md`](REVIEW.md) per la checklist
> completa (application id, firma, security rules, ID pubblicitari reali).

## 📄 Licenza

Da definire. Vedi la sezione "Nice to have" in [`REVIEW.md`](REVIEW.md).

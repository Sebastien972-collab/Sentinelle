# SentinelleTests

La cible XCTest `SentinelleTests` est intégrée à `Sentinelle.xcodeproj` et au scheme partagé **Sentinelle**. Le dossier est synchronisé avec Xcode : les nouveaux fichiers `.swift` de tests sont inclus automatiquement.

## Exécution

Utiliser Xcode 26 ou ultérieur avec un SDK et un simulateur iOS 26 ou ultérieur. Dans Xcode, sélectionner le scheme **Sentinelle**, choisir un simulateur puis lancer **Product → Test** (`⌘U`).

Depuis la racine du dépôt, lister les destinations disponibles :

```bash
xcodebuild -project Sentinelle.xcodeproj -scheme Sentinelle -showdestinations
```

Lancer les tests avec l'identifiant d'un simulateur de cette liste :

```bash
xcodebuild \
  -project Sentinelle.xcodeproj \
  -scheme Sentinelle \
  -configuration Debug \
  -destination 'platform=iOS Simulator,id=SIMULATOR_UUID' \
  -derivedDataPath /tmp/SentinelleDerivedData \
  CODE_SIGNING_ALLOWED=NO \
  test
```

Pour vérifier uniquement la compilation de l'app, du widget et des tests :

```bash
xcodebuild \
  -project Sentinelle.xcodeproj \
  -scheme Sentinelle \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath /tmp/SentinelleDerivedData \
  CODE_SIGNING_ALLOWED=NO \
  build-for-testing
```

Le dépôt ne configure pas actuellement d'outil de lint tiers. Les erreurs et avertissements du compilateur Xcode restent à examiner lors du build.

## GitHub Actions

Le workflow **iOS validation** se déclenche sur les pull requests vers `main` qui touchent l’application, les tests ou le projet, ainsi que manuellement (`workflow_dispatch`). Un déclencheur `push` limité à `feat/journal-experience-enhancements` permet également de valider cette première branche avant l’intégration du workflow dans `main`. Les exécutions concurrentes de la même branche sont remplacées par la plus récente. Le runner `macos-latest` sélectionne un iPhone disponible sous iOS 26 ou ultérieur, puis compile et exécute XCTest sans signature. Chaque test est limité à 60 secondes par défaut (120 au maximum). Les logs et le bundle `.xcresult` sont conservés comme artefacts pendant sept jours.

GitHub doit connaître le workflow sur la branche par défaut avant de proposer son déclenchement manuel. Sa présence sur une branche de travail seule ne garantit pas qu'un dispatch soit possible.

## Portée

Les tests unitaires utilisent des données synthétiques, des préférences isolées et des doublures pour les services lorsque nécessaire. Ils couvrent la logique locale des tendances, les préférences et la disponibilité de l'assistant, ainsi que les régressions de journalisation.

Les tests de service ne démontrent pas la qualité sémantique d'une reformulation réelle. Les propositions Foundation Models, le sélecteur Journaling Suggestions, les médias iCloud, les interactions VoiceOver et les variations de clavier doivent aussi être vérifiés sur un iPhone compatible. Les compilations et tests iOS nécessitent macOS et Xcode ; une vérification statique sous Linux ne les remplace pas.

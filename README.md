# Noctis

Un journal interactif centré sur le bien-être quotidien. Noctis vous accompagne dans l’exploration de vos pensées, le suivi de vos journées et la création de capsules temporelles pour observer votre évolution avec sérénité. L’expérience est volontairement simple, intime et apaisante — un espace personnel pour prendre du recul et cultiver l’équilibre. ✨
## Vision

Noctis a été conçu pour encourager des moments de pause et de clarté. À travers une interface épurée et des interactions réfléchies, l’application favorise une pratique régulière du journaling qui s’intègre naturellement dans la vie quotidienne. La fonctionnalité de capsule temporelle invite à revisiter vos états d’esprit passés pour mieux comprendre votre parcours.

## Fonctionnalités principales

- 📝 Écriture quotidienne
  - Créez des entrées libres ou guidées, rapidement et sans friction.
  - Sauvegarde automatique, édition fluide, tags et recherche.

- 📊 Suivi de l’humeur et des journées
  - Indicateurs simples pour capturer votre ressenti et vos habitudes.
  - Vue d’ensemble pour identifier tendances et progrès au fil du temps.

- ⏳ Capsules temporelles
  - Scellez des entrées et rouvrez-les à une date choisie.
  - Redécouvrez vos pensées avec contexte et bienveillance.

- 🔒 Confidentialité et sécurité
  - Stockage local priorisé et synchronisation iCloud (optionnelle).
  - Protection par Face ID / Touch ID (selon appareil).

- 🌙 Design apaisant
  - Interface minimaliste, typographie soignée et animations discrètes.
  - Thème sombre par défaut, confortable en soirée.

## Technologies

- Swift et Swift Concurrency
- SwiftUI et Observation
- SwiftData et CloudKit
- Foundation Models pour l’assistant de bien-être compatible Apple Intelligence
- HealthKit pour les données d’humeur autorisées par l’utilisateur
- WidgetKit
- XCTest

Le projet ne dépend actuellement d’aucune bibliothèque tierce. Le premier échange avec l’API utilise `URLSession`; les futures solutions de réseau, d’espacement et de toast seront choisies séparément.

## Architecture

Le projet suit une architecture MVVM organisée par responsabilité :

```text
Sentinelle/
├── UI/
│   ├── Screens/              # Écrans et ViewModels regroupés par fonctionnalité
│   └── ReusableComponents/   # Composants SwiftUI partagés
├── Core/
│   ├── DI/                   # Composition des dépendances de l’application
│   ├── Managers/             # Services transverses liés au cycle de l’app
│   ├── Security/
│   └── Errors/
├── Data/
│   ├── Network/              # Client HTTP natif
│   ├── DTOs/                 # Contrats de transport avec l’API
│   ├── Repositories/         # Implémentations des accès distants
│   ├── Persistence/          # Modèles SwiftData
│   ├── Services/             # Intégrations Apple Intelligence et HealthKit
│   ├── Stores/               # Keychain, App Group et UserDefaults
│   └── Mappers/              # Conversion des données externes
├── Domain/
│   ├── Entities/
│   ├── Enums/
│   ├── Protocols/
│   ├── Repositories/
│   ├── Services/
│   └── UseCases/
└── Supporting Files/         # Point d’entrée, assets et configuration
```

Le journal s’ouvre sans compte. Le client de connexion, actuellement désactivé, utilise `POST /auth/login` et `POST /auth/password-reset`. En développement, l’API cible `http://127.0.0.1:8080`. La variable d’environnement `SENTINELLE_API_BASE_URL` permet de remplacer cette adresse dans le scheme Xcode.

## Installation / Lancement du projet

1. Installer une version de Xcode prenant en charge iOS 26.
2. Cloner le dépôt.
3. Ouvrir `Sentinelle.xcodeproj`.
4. Sélectionner le scheme `Sentinelle` et une destination iOS compatible.
5. Configurer son équipe de signature pour tester sur un appareil et utiliser les capacités iCloud ou HealthKit.

Certaines fonctionnalités dépendent de la disponibilité d’Apple Intelligence, de HealthKit ou des autorisations accordées sur l’appareil.

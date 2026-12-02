<!-- Created by Sébastien DAGUIN -->

# MLD — Sentinelle

Ce modèle logique de données est établi à partir du code iOS présent dans le projet au 28 octobre 2026. L’application utilise SwiftData pour ses entrées de journal et ses capsules temporelles, avec une configuration CloudKit et un repli local si l’initialisation du conteneur échoue.

Le diagramme présente leur **traduction relationnelle** : le tableau d’images d’un journal est décomposé dans une table `JOURNAL_IMAGE` pour conserver une image par ligne et son ordre. Cette table et les contraintes relationnelles ci-dessous constituent une proposition documentaire ; elles ne sont pas implémentées dans le projet.

## Diagramme relationnel

```mermaid
erDiagram
    JOURNAL ||--o{ JOURNAL_IMAGE : contient

    JOURNAL {
        string id PK
        datetime date
        string title
        string text
        string dailyMood
    }

    JOURNAL_IMAGE {
        string journalId PK, FK
        int position PK
        binary data
    }

    TIME_CAPSULE {
        uuid id PK
        string message
        datetime creationDate
        datetime openDate
        boolean isOpened
    }
```

`PK` désigne une clé primaire et `FK` une clé étrangère. Les types sont logiques et ne dépendent pas d’un moteur SQL particulier.

```text
JOURNAL(id, date, title, text, dailyMood)
  PK : id

JOURNAL_IMAGE(journalId, position, data)
  PK : (journalId, position)
  FK : journalId → JOURNAL.id

TIME_CAPSULE(id, message, creationDate, openDate, isOpened)
  PK : id
```

## Dictionnaire des données

Tous les attributs ci-dessous correspondent à des valeurs non optionnelles dans le modèle source. Une chaîne vide reste possible pour les champs textuels.

| Entité | Attribut | Type logique | Rôle et valeur initiale dans le code |
| --- | --- | --- | --- |
| `JOURNAL` | `id` | Chaîne | Identifiant applicatif, initialisé avec `UUID().uuidString`. |
| `JOURNAL` | `date` | Date et heure | Date de l’entrée, initialisée à la date courante puis fournie à la création ; modifiable dans l’éditeur. |
| `JOURNAL` | `title` | Chaîne | Titre de l’entrée ; valeur par défaut : `""`. |
| `JOURNAL` | `text` | Chaîne | Texte de l’entrée ; valeur par défaut : `""`. |
| `JOURNAL` | `dailyMood` | Chaîne | Libellé de l’humeur ; valeur par défaut : `"Neutre"`. |
| `JOURNAL_IMAGE` | `journalId` | Chaîne | Identifiant du journal auquel appartient l’image, introduit pour la traduction relationnelle. |
| `JOURNAL_IMAGE` | `position` | Entier | Index dans le tableau `imageData`, à partir de `0`, introduit pour conserver l’ordre des images. |
| `JOURNAL_IMAGE` | `data` | Binaire | Contenu d’un élément du tableau `[Data]` du journal. |
| `TIME_CAPSULE` | `id` | UUID | Identifiant applicatif, initialisé avec `UUID()`. |
| `TIME_CAPSULE` | `message` | Chaîne | Message destiné à une lecture ultérieure ; valeur par défaut du modèle : `""`. |
| `TIME_CAPSULE` | `creationDate` | Date et heure | Date courante au moment de la création de la capsule. |
| `TIME_CAPSULE` | `openDate` | Date et heure | Date à partir de laquelle le message est affichable, fournie à la création. |
| `TIME_CAPSULE` | `isOpened` | Booléen | État d’ouverture modifiable ; valeur initiale : `false`. |

## Relations et contraintes

- Un journal contient **0 à N images**. Chaque image appartient à **un seul journal**.
- La clé composée `(journalId, position)` distingue les images d’un journal tout en conservant leur ordre. Dans cette traduction, `position` doit être positif ou nul et les images doivent être supprimées avec leur journal.
- Les capsules temporelles sont indépendantes des entrées de journal : aucun lien `journalId` ni aucune relation SwiftData ne les relie dans le code actuel.
- Plusieurs journaux peuvent avoir la même date : aucune contrainte d’unicité par jour n’est déclarée.
- L’éditeur accepte une entrée si elle contient au moins un titre non blanc, un texte non blanc ou une image. Cette règle est vérifiée par le ViewModel ; elle n’est pas une contrainte de base de données.
- L’écran de création d’une capsule désactive l’enregistrement lorsque le message est vide. Le modèle et sa méthode de création ne déclarent pas cette contrainte.
- Le message d’une capsule est affiché lorsque `Date() >= openDate`. `isOpened` peut être remis à `false` par l’interface : il ne représente pas un historique de première lecture.

Le domaine de valeurs utilisé par l’application pour `dailyMood` est défini dans `MoodType` :

```text
Très heureux, Heureux, Motivé, Calme, Neutre, Stressé,
Triste, Déprimé, Énervé, Fatigué, Confus
```

Le champ persisté est une chaîne ; aucune table `MOOD` ni contrainte de domaine n’est déclarée dans le schéma SwiftData.

## Correspondance avec le stockage actuel

Le conteneur SwiftData enregistre exactement ces deux modèles :

```text
Journal(id: String, date: Date, title: String, text: String,
        dailyMood: String, imageData: [Data])

TimeCapsule(id: UUID, message: String, creationDate: Date,
            openDate: Date, isOpened: Bool)
```

Les images sont actuellement intégrées à `Journal.imageData` ; aucun modèle `JournalImage` n’existe. Aucun des deux modèles ne déclare de relation ni d’attribut unique.

Les `PK` du diagramme désignent donc les clés retenues pour la traduction relationnelle. SwiftData gère sa propre identité persistante ; le code ne déclare pas les propriétés applicatives `id` comme uniques. Une implémentation SQL de ce MLD nécessiterait de garantir leur unicité et de créer les contraintes proposées. Le diagramme ne décrit pas les tables internes générées par SwiftData.

## Autres données de l’application

| Données | Stockage ou origine constaté |
| --- | --- |
| Compte utilisateur | Le journal est accessible sans compte. Les modèles SwiftData du client ne contiennent aucun identifiant de compte. |
| Code de verrouillage local | Keychain, via `AppPasscodeStore`. |
| Préférences de l’assistant | Objet `WellbeingAssistantPreferences` encodé en JSON dans `UserDefaults`. |
| Apparence, notifications et options de verrouillage | `UserDefaults` / `AppStorage`. |
| Séries de jours d’écriture | Calculées à partir des dates des journaux, puis stockées dans les `UserDefaults` de l’App Group pour le widget. |
| Tags | Extraits des hashtags du titre et du texte ; aucune table dédiée. |
| Tendances et résultats de l’assistant | Calculés à partir des journaux ; aucun modèle SwiftData dédié. |
| Humeur exportée vers Apple Santé | Enregistrement dans HealthKit lorsque l’utilisateur l’autorise. |
| Fonds d’écran | Structures et catalogue de démonstration dans le code ; aucun modèle SwiftData dédié. |

Le schéma de la base serveur d’authentification reste à déterminer à partir du backend. Aucun attribut `userId` ne rattache actuellement les journaux ou les capsules à un compte de l’API dans les modèles iOS.

## Sources dans le projet

- [Conteneur SwiftData](Sentinelle/Supporting%20Files/SentinelleApp.swift)
- [Modèle Journal](Sentinelle/Data/Persistence/SwiftData/Models/Journal.swift)
- [Modèle TimeCapsule](Sentinelle/Data/Persistence/SwiftData/Models/TimeCapsule.swift)
- [Domaine des humeurs](Sentinelle/Domain/Enums/Journaling/MoodType.swift)
- [Validation et persistance des journaux](Sentinelle/UI/Screens/Journaling/ViewModels/JournalViewModel.swift)
- [Ordre d’affichage des images](Sentinelle/UI/Screens/Journaling/Views/Components/JournalImagesView.swift)
- [Création des capsules](Sentinelle/UI/Screens/TimeCapsule/ViewModels/TimeCapsuleViewModel.swift)
- [Formulaire de capsule](Sentinelle/UI/Screens/TimeCapsule/Views/CapsulTimeView.swift)
- [Ouverture et lecture des capsules](Sentinelle/UI/Screens/TimeCapsule/Views/CapsuleDetailView.swift)
- [Contrats d’authentification](Sentinelle/Data/DTOs/Authentication/AuthenticationDTOs.swift)
- [Accès à l’API d’authentification](Sentinelle/Data/Repositories/RemoteAuthenticationRepository.swift)

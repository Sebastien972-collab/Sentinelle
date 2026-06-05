# SentinelleTests

Tests unitaires pour la logique locale de l'Assistant de bien-être.

## Activation

Le projet ne contient pas encore de cible de test. Pour activer ces tests :

1. Dans Xcode : **File → New → Target → Unit Testing Bundle**.
2. Nommer la cible `SentinelleTests`.
3. Dans l'onglet **Build Phases → Compile Sources** de la cible, glisser le dossier
   `SentinelleTests/` à la racine du repo.
4. S'assurer que **`@testable import Sentinelle`** fonctionne (la cible host doit être `Sentinelle`).

Les fichiers de tests sont organisés sous `SentinelleTests/WellbeingAssistant/`.

## Ce qui est couvert

- `LocalWellbeingAnalyzerTests` : reformulation, suggestions, tonalité, thèmes,
  synthèse de tendance, garde-fous (aucun terme médical produit).
- `WellbeingAssistantAvailabilityServiceTests` : compatibilité matérielle + iOS,
  rejet du simulateur, rejet des modèles non compatibles.
- `WellbeingAssistantServiceTests` : fallback local forcé si Apple Intelligence
  n'est pas disponible, désactivation propagée, override `preferLocalAnalysisOnly`.
- `WellbeingAssistantSettingsViewModelTests` : masquage de l'option Apple
  Intelligence sur appareil non compatible, message d'état correct selon les
  trois cas (non supporté, supporté indisponible, disponible).

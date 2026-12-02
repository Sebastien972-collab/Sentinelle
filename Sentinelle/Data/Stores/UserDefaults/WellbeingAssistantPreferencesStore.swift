import Foundation

/// Persistance simple des préférences de l'assistant via `UserDefaults`.
/// On garde un type valeur immuable côté API : pas de mutation accidentelle.
final class WellbeingAssistantPreferencesStore {

    private let defaults: UserDefaults
    private let key = "wellbeingAssistantPreferences"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> WellbeingAssistantPreferences {
        guard let data = defaults.data(forKey: key) else { return .default }
        return (try? JSONDecoder().decode(WellbeingAssistantPreferences.self, from: data)) ?? .default
    }

    func save(_ preferences: WellbeingAssistantPreferences) {
        guard let data = try? JSONEncoder().encode(preferences) else { return }
        defaults.set(data, forKey: key)
    }

    func reset() {
        defaults.removeObject(forKey: key)
    }
}

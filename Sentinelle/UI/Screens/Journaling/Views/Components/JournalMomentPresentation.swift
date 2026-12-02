import Foundation
import HealthKit

/// Presentation of stored values, never an analysis or an inference about the author's emotions.
enum JournalMomentPresentation {
    struct Metric: Identifiable {
        var title: String
        var value: String
        var id: String { title }
    }

    static func metrics(_ metrics: JournalMoment.Metrics) -> [Metric] {
        var result: [Metric] = []
        if let seconds = metrics.durationSeconds, seconds.isFinite, seconds >= 0 {
            let formatter = DateComponentsFormatter()
            formatter.allowedUnits = seconds >= 3_600 ? [.hour, .minute] : [.minute, .second]
            formatter.unitsStyle = .abbreviated
            if let value = formatter.string(from: seconds) {
                result.append(.init(title: String(localized: "Durée"), value: value))
            }
        }
        if let meters = metrics.distanceMeters, meters.isFinite, meters >= 0 {
            result.append(.init(
                title: String(localized: "Distance"),
                value: Measurement(value: meters, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated))
            ))
        }
        if let energy = metrics.energyKilocalories, energy.isFinite, energy >= 0 {
            result.append(.init(
                title: String(localized: "Énergie active"),
                value: Measurement(value: energy, unit: UnitEnergy.kilocalories).formatted(.measurement(width: .abbreviated))
            ))
        }
        if let rate = metrics.averageHeartRate, rate.isFinite, rate >= 0 {
            let value = rate.formatted(.number.precision(.fractionLength(0)))
            result.append(.init(title: String(localized: "Fréquence cardiaque moyenne"), value: String(localized: "\(value) batt./min")))
        }
        if let steps = metrics.steps, steps >= 0 {
            result.append(.init(title: String(localized: "Pas"), value: steps.formatted()))
        }
        return result
    }

    static func stateTitle(_ state: JournalMoment.StateOfMind) -> String {
        guard let classification = HKStateOfMind.ValenceClassification(rawValue: state.classification) else {
            return String(localized: "État d’esprit partagé")
        }
        switch classification {
        case .veryUnpleasant: return String(localized: "Très désagréable")
        case .unpleasant: return String(localized: "Désagréable")
        case .slightlyUnpleasant: return String(localized: "Plutôt désagréable")
        case .neutral: return String(localized: "Neutre")
        case .slightlyPleasant: return String(localized: "Plutôt agréable")
        case .pleasant: return String(localized: "Agréable")
        case .veryPleasant: return String(localized: "Très agréable")
        @unknown default: return String(localized: "État d’esprit partagé")
        }
    }

    static func stateLabels(_ state: JournalMoment.StateOfMind) -> String? {
        joined(state.labels.compactMap(HKStateOfMind.Label.init(rawValue:)).compactMap(label))
    }

    static func stateKind(_ state: JournalMoment.StateOfMind) -> String? {
        guard let kind = HKStateOfMind.Kind(rawValue: state.kind) else { return nil }
        switch kind {
        case .dailyMood: return String(localized: "Humeur de la journée")
        case .momentaryEmotion: return String(localized: "Émotion du moment")
        @unknown default: return nil
        }
    }

    static func stateAssociations(_ state: JournalMoment.StateOfMind) -> String? {
        joined(state.associations.compactMap(HKStateOfMind.Association.init(rawValue:)).compactMap(association))
    }

    private static func joined(_ values: [String]) -> String? {
        values.isEmpty ? nil : values.joined(separator: " · ")
    }

    private static func label(_ value: HKStateOfMind.Label) -> String? {
        switch value {
        case .amazed: String(localized: "Émerveillement")
        case .amused: String(localized: "Amusement")
        case .angry: String(localized: "Colère")
        case .annoyed: String(localized: "Agacement")
        case .anxious: String(localized: "Anxiété")
        case .ashamed: String(localized: "Honte")
        case .brave: String(localized: "Courage")
        case .calm: String(localized: "Calme")
        case .confident: String(localized: "Confiance")
        case .content: String(localized: "Contentement")
        case .disappointed: String(localized: "Déception")
        case .discouraged: String(localized: "Découragement")
        case .disgusted: String(localized: "Dégoût")
        case .drained: String(localized: "Épuisement")
        case .embarrassed: String(localized: "Embarras")
        case .excited: String(localized: "Enthousiasme")
        case .frustrated: String(localized: "Frustration")
        case .grateful: String(localized: "Gratitude")
        case .guilty: String(localized: "Culpabilité")
        case .happy: String(localized: "Bonheur")
        case .hopeful: String(localized: "Espoir")
        case .hopeless: String(localized: "Désespoir")
        case .indifferent: String(localized: "Indifférence")
        case .irritated: String(localized: "Irritation")
        case .jealous: String(localized: "Jalousie")
        case .joyful: String(localized: "Joie")
        case .lonely: String(localized: "Solitude")
        case .overwhelmed: String(localized: "Débordement")
        case .passionate: String(localized: "Passion")
        case .peaceful: String(localized: "Sérénité")
        case .proud: String(localized: "Fierté")
        case .relieved: String(localized: "Soulagement")
        case .sad: String(localized: "Tristesse")
        case .satisfied: String(localized: "Satisfaction")
        case .scared: String(localized: "Peur")
        case .stressed: String(localized: "Stress")
        case .surprised: String(localized: "Surprise")
        case .worried: String(localized: "Inquiétude")
        @unknown default: nil
        }
    }

    private static func association(_ value: HKStateOfMind.Association) -> String? {
        switch value {
        case .community: String(localized: "Communauté")
        case .currentEvents: String(localized: "Actualité")
        case .dating: String(localized: "Rencontres")
        case .education: String(localized: "Études")
        case .family: String(localized: "Famille")
        case .fitness: String(localized: "Forme physique")
        case .friends: String(localized: "Amis")
        case .health: String(localized: "Santé")
        case .hobbies: String(localized: "Loisirs")
        case .identity: String(localized: "Identité")
        case .money: String(localized: "Argent")
        case .partner: String(localized: "Partenaire")
        case .selfCare: String(localized: "Prendre soin de soi")
        case .spirituality: String(localized: "Spiritualité")
        case .tasks: String(localized: "Tâches du quotidien")
        case .travel: String(localized: "Voyages")
        case .weather: String(localized: "Météo")
        case .work: String(localized: "Travail")
        @unknown default: nil
        }
    }
}

import Foundation
#if canImport(UIKit)
import UIKit
#endif
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Service réel de disponibilité Apple Intelligence.
///
/// La logique de détection est centralisée ici afin qu'aucune vue
/// ni aucun ViewModel n'ait à connaître les détails (modèle d'appareil,
/// version d'iOS, framework Foundation Models, etc.).
struct WellbeingAssistantAvailabilityService: WellbeingAssistantAvailabilityProviding {

    /// Permet d'injecter un identifiant de machine pour les tests.
    /// En production, lit `utsname().machine`.
    private let machineIdentifier: String
    private let osVersion: OperatingSystemVersion

    init(
        machineIdentifier: String = WellbeingAssistantAvailabilityService.currentMachineIdentifier(),
        osVersion: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) {
        self.machineIdentifier = machineIdentifier
        self.osVersion = osVersion
    }

    var isAppleIntelligenceSupportedByDevice: Bool {
        AppleIntelligenceCompatibility.isDeviceCompatible(machineIdentifier: machineIdentifier)
            && AppleIntelligenceCompatibility.isOSCompatible(osVersion: osVersion)
    }

    var isAppleIntelligenceAvailable: Bool {
        guard isAppleIntelligenceSupportedByDevice else { return false }
        return AppleIntelligenceCompatibility.systemReportsAvailable()
    }

    // MARK: - Helpers

    static func currentMachineIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }
    }
}

/// Encapsule la règle "cet appareil supporte-t-il Apple Intelligence ?".
/// Isolé pour rester testable et facile à mettre à jour quand de
/// nouveaux modèles deviennent compatibles.
enum AppleIntelligenceCompatibility {

    /// Identifiants `utsname.machine` compatibles avec Apple Intelligence.
    /// Liste évolutive : iPhone 15 Pro / Pro Max + tous les iPhone 16 et plus,
    /// iPad / Mac M1 et plus.
    static let compatibleDevicePrefixes: [String] = [
        // iPhone 15 Pro / 15 Pro Max
        "iPhone16,1", "iPhone16,2",
        // iPhone 16 family (et au-delà : on accepte tout iPhone17+)
        "iPhone17,", "iPhone18,", "iPhone19,", "iPhone20,",
        // iPad / Mac M1+
        "iPad13,", "iPad14,", "iPad15,", "iPad16,", "iPad17,",
        "Mac"
    ]

    static func isDeviceCompatible(machineIdentifier: String) -> Bool {
        guard !machineIdentifier.isEmpty else { return false }
        // Le simulator renvoie "arm64" ou "x86_64" : pas un vrai appareil compatible.
        if machineIdentifier == "arm64" || machineIdentifier == "x86_64" {
            return false
        }
        return compatibleDevicePrefixes.contains { prefix in
            machineIdentifier.hasPrefix(prefix)
        }
    }

    static func isOSCompatible(osVersion: OperatingSystemVersion) -> Bool {
        // Apple Intelligence requiert iOS 18.1+.
        if osVersion.majorVersion > 18 { return true }
        if osVersion.majorVersion == 18 { return osVersion.minorVersion >= 1 }
        return false
    }

    /// Demande au système si Apple Intelligence est utilisable maintenant.
    /// Utilise `FoundationModels.SystemLanguageModel` quand le framework
    /// est disponible (iOS 26+). Sinon, on considère que la fonctionnalité
    /// est compatible mais sans certitude d'usage immédiat.
    static func systemReportsAvailable() -> Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return SystemLanguageModel.default.availability == .available
        }
        #endif
        // Sur iOS 18.1-25.x compatibles, on ne peut pas interroger l'état système
        // directement sans framework dédié : on considère la fonctionnalité utilisable
        // dès que l'appareil est compatible. Les vraies erreurs (région, langue, etc.)
        // seront capturées au moment de l'appel.
        return true
    }
}

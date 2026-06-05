//
//  AppearanceManager.swift
//  Sentinelle
//
//  Created by Sebby on 16/12/2024.
//

import Foundation
import Observation
import SwiftUI

enum Appearance: String, CaseIterable {
    case automatic = "Auto"
    case light = "Clair"
    case dark = "Sombre"
}
extension Appearance {
    var icon: String {
        switch self {
        case .automatic: return "circle.lefthalf.fill"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
}


@MainActor
@Observable
final class AppearanceManager {
    private let defaults: UserDefaults

    var selectedAppearance: Appearance {
        didSet {
            defaults.set(selectedAppearance.rawValue, forKey: "selectedAppearance")
            updateAppearance()
        }
    }
    var selectedAccentColor: String {
        didSet {
            defaults.set(selectedAccentColor, forKey: "selectedAccentColor")
        }
    }
    var themeCustomEnabled: Bool {
        didSet {
            defaults.set(themeCustomEnabled, forKey: "themeCustomEnable")
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let rawAppearance = defaults.string(forKey: "selectedAppearance") ?? Appearance.automatic.rawValue
        selectedAppearance = Appearance(rawValue: rawAppearance) ?? .automatic
        selectedAccentColor = defaults.string(forKey: "selectedAccentColor") ?? "Gray"
        themeCustomEnabled = defaults.bool(forKey: "themeCustomEnable")
        updateAppearance()
    }

    var currentAccentColor: Color { accentColors[selectedAccentColor] ?? .silver }
    var currentPlusButtonColor: Color {
        guard themeCustomEnabled else { return .gold }
        return accentColors[selectedAccentColor] ?? .metallicGold
    }
    var currentTitleColor: Color {
        guard themeCustomEnabled else { return .secondary }
        return accentColors[selectedAccentColor] ?? .customWhite
    }
    let accentColors: [String: Color] = [
        "White": .customWhite, "Blue": .customBlue, "Red": .red, "Green": .green, "Orange": .orange,
        "Yellow": .yellow, "Pink": .pink, "Purple": .purple, "Cyan": .cyan,
        "Indigo": .indigo, "Brown": .brown, "Teal": .teal, "Gray": .silver, "Gold": .gold
    ]
    func setAppearance(_ appearance: Appearance) {
        selectedAppearance = appearance
    }
    
    func updateAccentColor(_ color: String) {
        if accentColors.keys.contains(color) {
            selectedAccentColor = color
        }
    }
    func resetAppearance() {
        selectedAccentColor = "White"
        selectedAppearance = .automatic
        updateAppearance()
    }
    func isSelected(_ appearance: Appearance) -> Bool {
        selectedAppearance == appearance
    }
    private func updateAppearance() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }
        
        switch selectedAppearance {
        case .light:
            window.overrideUserInterfaceStyle = .light
        case .dark:
            window.overrideUserInterfaceStyle = .dark
        default:
            window.overrideUserInterfaceStyle = .unspecified
        }
    }
}

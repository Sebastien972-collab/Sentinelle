//
//  PrivacyPolicyView.swift
//  Sentinelle
//
//  Created by Sebby on 21/11/2024.
//

import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(TelemetryPreferences.self) private var telemetry

    // Couleur adaptative liquide
    private var cardColor: Color {
        Color(uiColor: .systemBackground).opacity(0.85)
    }
    
    var body: some View {
        ZStack {
            // Fond immersif
            SunsetGradientView().ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .center, spacing: 24) {
                    
                    // HEADER : RÉASSURANCE
                    headerSection
                    
                    // HIGHLIGHTS (Résumé rapide pour l'utilisateur pressé)
                    highlightsGrid
                    telemetrySection
                    
                    // CONTENU DÉTAILLÉ
                    VStack(spacing: 20) {
                        privacySection(
                            title: "Données personnelles",
                            icon: "person.badge.shield.fill",
                            content: "Vos entrées de journal sont enregistrées sur votre appareil. La synchronisation iCloud dépend de vos réglages Apple."
                        )
                        
                        privacySection(
                            title: "Sécurité locale",
                            icon: "lock.icloud.fill",
                            content: "Vous pouvez protéger l’accès à votre journal avec Face ID, Touch ID ou un code local."
                        )
                        
                        privacySection(
                            title: "Apple Santé",
                            icon: "heart.fill",
                            content: "Si vous l’autorisez, l’app enregistre votre humeur dans Apple Santé. Vous pouvez écrire dans votre journal sans accorder cette autorisation."
                        )
                        
                        privacySection(
                            title: "Contrôle Total",
                            icon: "slider.horizontal.3",
                            content: "Vous pouvez modifier ou supprimer vos données à tout moment."
                        )
                    }
                    
                    footerSection
                }
                .padding(20)
            }
        }
        .navigationTitle("Confidentialité")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Subviews

    private var telemetrySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Partage facultatif avec Google Firebase")
                .font(.headline)
            Toggle(isOn: Binding(get: { telemetry.sharesUsage }, set: telemetry.setSharesUsage)) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Partager les statistiques d’utilisation")
                    Text("Analytics mesure les ouvertures et la durée d’utilisation avec un identifiant d’installation. Google peut estimer votre région à partir de la connexion.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            Toggle(isOn: Binding(get: { telemetry.sharesCrashes }, set: telemetry.setSharesCrashes)) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Partager les rapports de plantage")
                    Text("À partir du prochain lancement, Crashlytics peut transmettre la trace du plantage, un identifiant d’installation et les versions de l’app et du système pour aider à corriger les erreurs.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Text("Ces choix sont modifiables ici à tout moment. Le contenu du journal, les photos et les données Santé sont exclus du partage. Les données servent uniquement aux statistiques et au diagnostic.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "hand.raised.square.on.square.fill")
                .font(.system(size: 44))
                .foregroundStyle(.white)
                .padding(.bottom, 5)
            
            Text("Votre vie privée avant tout")
                .font(.system(.title2, design: .serif, weight: .bold))
                .foregroundStyle(.white)
            
            Text("Dernière mise à jour : 2 décembre 2026")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(.vertical, 10)
    }

    private var highlightsGrid: some View {
        HStack(spacing: 12) {
            highlightItem(icon: "iphone", text: "Stockage Local")
            highlightItem(icon: "lock.fill", text: "Code local")
            highlightItem(icon: "megaphone.slash", text: "Sans Pub")
        }
    }

    private func highlightItem(icon: String, text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.blue)
            Text(text)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 15)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func privacySection(title: String, icon: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(.blue)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
            
            Text(content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
    
    private var footerSection: some View {
        VStack(spacing: 12) {
            Text("Des questions ?")
                .font(.headline)
                .foregroundStyle(.white)
            
            Text("Sébastien DAGUIN Group s'engage à protéger votre jardin secret numérique. Contactez-nous pour toute précision.")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 30)
            
            Spacer(minLength: 40)
        }
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
            .environment(TelemetryPreferences())
    }
}

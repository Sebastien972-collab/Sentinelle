//
//  SecurityView.swift
//  Sentinelle
//
//  Created by Sebby on 09/11/2024.
//

import SwiftUI

struct SecurityView: View {
    // MARK: - Properties
    @Environment(AppDependencies.self) private var dependencies
    @State private var passcodeSheetMode: PasscodeSetupView.Mode?
    @State private var showDisablePasscodeAlert: Bool = false
    
    private let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    
    // Couleur adaptative liquide pour les cartes
    private var cardColor: Color {
        Color(uiColor: .systemBackground).opacity(0.85)
    }

    var body: some View {
        @Bindable var authentication = dependencies.authenticationManager

        ZStack {
            // Fond immersif cohérent avec le reste de l'app
            SunsetGradientView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    
                    // HEADER : ÉTAT DE LA PROTECTION
                    securityHeader
                    
                    // SECTION : AUTHENTIFICATION
                    VStack(alignment: .leading, spacing: 12) {
                        sectionLabel("Accès à l'application", systemImage: "shield.fill")
                        
                        VStack(spacing: 0) {
                            // Toggle FaceID / TouchID
                            Toggle(
                                isOn: Binding(
                                    get: { authentication.isAuthEnabled },
                                    set: { authentication.setBiometricsEnabled($0) }
                                ).animation(.spring(response: 0.35, dampingFraction: 0.7))
                            ) {
                                Label {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Face ID / Touch ID")
                                            .font(.headline)
                                        Text("Déverrouillage biométrique")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                } icon: {
                                    Image(systemName: "faceid")
                                        .font(.title3)
                                        .foregroundStyle(.blue)
                                }
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 20)
                            
                            Divider().padding(.leading, 60)
                            
                            VStack(spacing: 12) {
                                Toggle(
                                    isOn: Binding(
                                        get: { authentication.isPasscodeEnabled },
                                        set: { isEnabled in
                                            if isEnabled {
                                                passcodeSheetMode = authentication.isPasscodeEnabled ? .update : .create
                                            } else {
                                                showDisablePasscodeAlert = true
                                            }
                                        }
                                    ).animation(.spring(response: 0.35, dampingFraction: 0.7))
                                ) {
                                    Label {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Code numérique")
                                                .font(.headline)
                                            Text(authentication.isPasscodeEnabled ? "Code à 4 chiffres actif" : "Ajoutez un code local à 4 chiffres")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    } icon: {
                                        Image(systemName: "key.fill")
                                            .font(.title3)
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .padding(.top, 16)
                                .padding(.horizontal, 20)

                                if authentication.isPasscodeEnabled {
                                    Button {
                                        passcodeSheetMode = .update
                                    } label: {
                                        HStack {
                                            Text("Modifier le code")
                                                .font(.subheadline.weight(.semibold))
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption2)
                                        }
                                        .foregroundStyle(.blue)
                                        .padding(.horizontal, 20)
                                        .padding(.bottom, 16)
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    Text("Le code numérique sert aussi de secours si Face ID ou Touch ID n'est pas disponible.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 20)
                                        .padding(.bottom, 16)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .background(cardColor)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    
                    // SECTION : LÉGAL & INFOS
                    VStack(alignment: .leading, spacing: 12) {
                        sectionLabel("Confidentialité", systemImage: "hand.raised.fill")
                        
                        VStack(spacing: 0) {
                            NavigationLink {
                                PrivacyPolicyView()
                            } label: {
                                HStack {
                                    Label("Politique de confidentialité", systemImage: "doc.text.fill")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 18)
                                .padding(.horizontal, 20)
                            }
                            .buttonStyle(.plain)
                            
                            Divider().padding(.leading, 60)
                            
                            HStack {
                                Label("Version", systemImage: "app.badge.fill")
                                    .font(.subheadline)
                                Spacer()
                                Text(version ?? "1.0.0")
                                    .font(.subheadline)
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 18)
                            .padding(.horizontal, 20)
                        }
                        .background(cardColor)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding(20)
            }
        }
        .navigationTitle("Sécurité")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $passcodeSheetMode) { mode in
            PasscodeSetupView(authentication: authentication, mode: mode)
                .presentationDetents([.large])
        }
        .alert("Supprimer le code numérique ?", isPresented: $showDisablePasscodeAlert) {
            Button("Supprimer", role: .destructive) {
                authentication.disablePasscode()
            }
            Button("Annuler", role: .cancel) { }
        } message: {
            Text("Vous pourrez toujours réactiver un code plus tard depuis cet écran.")
        }
    }

    // MARK: - Subviews
    @ViewBuilder
    private var securityHeader: some View {
        let isProtected = dependencies.authenticationManager.isProtected

        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isProtected ? Color.green.opacity(0.15) : Color.white.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: isProtected ? "shield.checkered" : "shield.slash.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(isProtected ? .green : .white)
                    // Animation réactive au changement d'état
                    .symbolEffect(.bounce, value: isProtected)
            }
            
            Text(isProtected ? "Journal Sécurisé" : "Protection inactive")
                .font(.system(.title3, design: .serif, weight: .bold))
                .foregroundStyle(.white)
            
            Text(isProtected ? "L'accès à vos pensées est protégé par vos réglages biométriques et votre code local." : "Ajoutez Face ID, Touch ID ou un code numérique pour verrouiller l'app.")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 40)
        }
        .padding(.vertical, 20)
    }

    private func sectionLabel(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.caption)
            .fontWeight(.bold)
            .textCase(.uppercase)
            .foregroundStyle(.white.opacity(0.6))
            .padding(.leading, 8)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        SecurityView()
    }
}

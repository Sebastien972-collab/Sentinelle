//
//  LockView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 02/02/2026.
//


import SwiftUI

struct LockView: View {
    let authentication: LocalAuthenticationManager
    @State private var animateIcon: Bool = false
    
    // Couleur adaptative liquide
    private var cardColor: Color {
        Color(uiColor: .systemBackground).opacity(0.85)
    }

    var body: some View {
        @Bindable var authentication = authentication

        ZStack {
            // Fond immersif (Sunset Gradient)
            SunsetGradientView()
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // HEADER : SYMBOLE DE SÉCURITÉ
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.1))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.white)
                            .symbolEffect(.bounce, value: animateIcon)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Accès Sécurisé")
                            .font(.system(.title, design: .serif, weight: .bold))
                            .foregroundStyle(.white)
                        
                        Text(authentication.shouldShowPasscodeEntry ? "Entrez votre code pour accéder à vos journaux." : "Veuillez déverrouiller pour accéder à vos journaux.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                }
                
                Spacer()
                
                if authentication.shouldShowPasscodeEntry {
                    VStack(spacing: 18) {
                        PasscodePadView(
                            passcodeLength: authentication.passcodeLength,
                            enteredDigits: authentication.enteredPasscode.count,
                            onDigit: authentication.appendPasscodeDigit(_:),
                            onDelete: authentication.removeLastPasscodeDigit
                        )
                        .padding(.horizontal, 24)

                        if authentication.isAuthEnabled {
                            Button {
                                withAnimation {
                                    animateIcon.toggle()
                                    authentication.authenticate()
                                }
                            } label: {
                                Text("Réessayer avec Face ID / Touch ID")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .background(.white.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else {
                    // BOUTON D'ACTION
                    Button {
                        withAnimation {
                            animateIcon.toggle()
                            authentication.authenticate()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "faceid")
                                .font(.title2)
                            Text(authentication.isAuthenticating ? "Déverrouillage..." : "Déverrouiller")
                                .fontWeight(.bold)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                        )
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
                    }
                    .disabled(authentication.isAuthenticating)
                    .padding(.horizontal, 40)

                    if authentication.isPasscodeEnabled {
                        Button {
                            authentication.resetEnteredPasscode()
                            withAnimation {
                                authentication.isShowingPasscodePad = true
                            }
                        } label: {
                            Text("Utiliser le code numérique")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.92))
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // PETITE NOTE DE CONFIDENTIALITÉ
                Label("Vos données sont cryptées localement", systemImage: "checkmark.shield.fill")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.bottom, 20)
            }
        }
        .task {
            if authentication.authenticationState == .loggedOut && !authentication.shouldShowPasscodeEntry {
                try? await Task.sleep(for: .milliseconds(350))
                authentication.authenticate()
            }
        }
        .alert(isPresented: $authentication.showError) {
            Alert(
                title: Text("Authentification"),
                message: Text(authentication.error?.localizedDescription ?? "Échec de la reconnaissance."),
                dismissButton: .default(Text("Réessayer")) {
                    if authentication.shouldShowPasscodeEntry {
                        authentication.resetEnteredPasscode()
                    } else {
                        authentication.authenticate()
                    }
                }
            )
        }
    }
}

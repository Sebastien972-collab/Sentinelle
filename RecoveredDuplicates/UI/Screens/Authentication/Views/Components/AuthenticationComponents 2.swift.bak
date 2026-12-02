//
//  AuthenticationComponents.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import SwiftUI
import UIKit

struct AuthenticationScreenLayout<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            SunsetGradientView()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                content
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 32)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}

struct AuthenticationHeader: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.14))
                    .frame(width: 92, height: 92)
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.24), lineWidth: 1)
                    }

                Image(systemName: icon)
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .shadow(color: .black.opacity(0.12), radius: 18, y: 8)

            VStack(spacing: 8) {
                Text("SENTINELLE")
                    .font(.caption.weight(.bold))
                    .tracking(3)
                    .foregroundStyle(.white.opacity(0.72))

                Text(title)
                    .font(.system(.largeTitle, design: .serif, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct AuthenticationCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(22)
            .background(Color(uiColor: .systemBackground).opacity(0.82))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(.white.opacity(0.28), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.12), radius: 24, y: 12)
    }
}

struct AuthenticationFormField: View {
    let title: String
    let icon: String
    @Binding var text: String
    let isSecure: Bool
    let textContentType: UITextContentType?
    let keyboardType: UIKeyboardType
    let submitLabel: SubmitLabel
    let supportingText: String?
    let hasError: Bool

    @State private var isPasswordVisible = false

    init(
        title: String,
        icon: String,
        text: Binding<String>,
        isSecure: Bool = false,
        textContentType: UITextContentType? = nil,
        keyboardType: UIKeyboardType = .default,
        submitLabel: SubmitLabel = .next,
        supportingText: String? = nil,
        hasError: Bool = false
    ) {
        self.title = title
        self.icon = icon
        _text = text
        self.isSecure = isSecure
        self.textContentType = textContentType
        self.keyboardType = keyboardType
        self.submitLabel = submitLabel
        self.supportingText = supportingText
        self.hasError = hasError
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(hasError ? .red : .purple)
                    .frame(width: 24)

                inputField

                if isSecure {
                    Button {
                        isPasswordVisible.toggle()
                    } label: {
                        Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isPasswordVisible ? "Masquer le mot de passe" : "Afficher le mot de passe")
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 56)
            .background(Color(uiColor: .secondarySystemBackground).opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(hasError ? .red.opacity(0.7) : .primary.opacity(0.08), lineWidth: 1)
            }

            if let supportingText {
                Text(supportingText)
                    .font(.caption)
                    .foregroundStyle(hasError ? .red : .secondary)
                    .padding(.horizontal, 4)
            }
        }
    }

    @ViewBuilder
    private var inputField: some View {
        Group {
            if isSecure && !isPasswordVisible {
                SecureField(title, text: $text)
            } else {
                TextField(title, text: $text)
            }
        }
        .textContentType(textContentType)
        .keyboardType(keyboardType)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .submitLabel(submitLabel)
    }
}

struct AuthenticationPrimaryButton: View {
    let title: String
    let icon: String
    let isLoading: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Label(title, systemImage: icon)
                        .font(.headline)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background {
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .opacity(isEnabled ? 1 : 0.45)
            }
            .clipShape(Capsule())
            .shadow(color: .purple.opacity(isEnabled ? 0.3 : 0), radius: 12, y: 6)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
    }
}

struct AuthenticationBackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.14))
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Retour")
    }
}

struct AuthenticationMessageBanner: View {
    let message: String
    let style: Style

    enum Style {
        case error
        case success

        var icon: String {
            switch self {
            case .error: "exclamationmark.triangle.fill"
            case .success: "checkmark.circle.fill"
            }
        }

        var color: Color {
            switch self {
            case .error: .red
            case .success: .green
            }
        }
    }

    var body: some View {
        Label(message, systemImage: style.icon)
            .font(.footnote.weight(.medium))
            .foregroundStyle(style.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(style.color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

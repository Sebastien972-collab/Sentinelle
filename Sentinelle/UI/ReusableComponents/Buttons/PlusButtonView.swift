//
//  PlusButtonView.swift
//  Sentinelle
//
//  Created by Sebby on 03/11/2024.
//

import SwiftUI

struct PlusButtonView: View {
    @Environment(AppDependencies.self) private var dependencies
    @ScaledMetric(relativeTo: .body) private var diameter: CGFloat = 60

    var action: () -> Void

    var body: some View {
        Button {
            NotificationManager.triggerImpactFeedback()
            action()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: max(60, min(diameter, 80)), height: max(60, min(diameter, 80)))
                .contentShape(Circle())
                .glassEffect(
                    .regular.tint(dependencies.appearanceManager.currentPlusButtonColor).interactive(),
                    in: .circle
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ajouter une entrée")
        .accessibilityHint("Ouvre une nouvelle page de journal.")
    }
}

#Preview {
    ZStack {
        SunsetGradientView()
        PlusButtonView(action: {
            print("Tapped")
        })
    }
    .environment(AppDependencies())
}

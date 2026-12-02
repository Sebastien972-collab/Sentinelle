//
//  ContentView.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import SwiftUI
import SwiftData

struct MainView: View {
    @Environment(AppDependencies.self) private var dependencies
    @AppStorage("isFirstLaunch") private var isFirstLaunch: Bool = true

    var body: some View {
        let authentication = dependencies.authenticationManager

        Group {
            switch authentication.authenticationState {
            case .loggedOut:
                LockView(authentication: authentication)
            case .loggedIn:
                if isFirstLaunch {
                    LandingPageView(isPresented: $isFirstLaunch)
                } else {
                    JournalsView()
                }
            }
        }
        .task {
            dependencies.appearanceManager.setAppearance(dependencies.appearanceManager.selectedAppearance)
        }
    }
}

#Preview {
    MainView()
        .environment(AppDependencies())
}

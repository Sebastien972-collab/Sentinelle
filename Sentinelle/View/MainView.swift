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
        @Bindable var authentication = dependencies.authenticationManager

        switch authentication.authenticationState {
        case .loggedOut:
            LockView(authentication: authentication)
            .task {
                dependencies.appearanceManager.setAppearance(dependencies.appearanceManager.selectedAppearance)
            }
        case .loggedIn:
            if isFirstLaunch {
                LandingPageView(isPresented: $isFirstLaunch)
            } else {
                JournalsView()
            }
        }
    }
}

#Preview {
    MainView()
        .environment(AppDependencies())
}

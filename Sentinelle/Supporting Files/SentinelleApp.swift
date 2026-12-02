//
//  SentinelleApp.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import SwiftUI
import SwiftData

@main
struct SentinelleApp: App {
    @State private var dependencies = AppDependencies()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Journal.self,
            JournalVideo.self,
            TimeCapsule.self,
        ])
        let cloudConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )

        do {
            return try ModelContainer(for: schema, configurations: [cloudConfiguration])
        } catch {
            // Repli local si le conteneur CloudKit est indisponible (compte iCloud absent,
            // conteneur pas encore provisionné…) : l'app doit rester utilisable hors ligne.
            let localConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
            do {
                return try ModelContainer(for: schema, configurations: [localConfiguration])
            } catch {
                fatalError("Could not create ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainView()
                .environment(dependencies)
        }
        .modelContainer(sharedModelContainer)
    }
}

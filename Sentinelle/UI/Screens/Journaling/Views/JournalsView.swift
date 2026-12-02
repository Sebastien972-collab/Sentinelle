//
//  JournalsView.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import SwiftUI
import SwiftData

struct JournalsView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Journal.date, order: .reverse) private var journals: [Journal]

    @State private var searchText: String = ""

    var searchResult: [Journal] {
        if searchText.isEmpty {
            return journals
        } else {
            let filtered = journals.filter { journal in
                journal.title.localizedCaseInsensitiveContains(searchText) ||
                journal.text.localizedCaseInsensitiveContains(searchText) ||
                journal.dailyMood.localizedCaseInsensitiveContains(searchText)
            }
            return filtered
        }
    }

    // MARK: - Body
    var body: some View {
        @Bindable var viewModel = dependencies.journalViewModel

        NavigationStack {
            ZStack {
                if journals.isEmpty {
                    emptyStateView
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 18) {
                            headerInfoView
                            ForEach(searchResult) { journal in
                                JournalRow(
                                    journal: journal,
                                    onEdit: { viewModel.startEditing(journal) },
                                    onDelete: { journalToDelete in
                                        viewModel.deleteJournal(journalToDelete, modelContext: modelContext)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                    }
                    .scrollEdgeEffectHidden(for: .top)
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .background {
                SunsetGradientView().ignoresSafeArea()
            }
            // SwiftUI reserves the button's actual height, including when a toolbar
            // or the search keyboard changes the available safe area.
            .safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 12) {
                addEntryButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
            .navigationTitle("Mon Journal")
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            // Barre de recherche en haut, rétractable au scroll
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .automatic),
                prompt: "Rechercher dans mes pensées..."
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    mainMenu
                }
            }
            .navigationDestination(isPresented: $viewModel.isEditorPresented) {
                // Use the system transition for both creation and editing. It also
                // follows Reduce Motion without zooming an edited row from the +.
                NoteEditorView()
            }
            .task {
                // Met à jour la série d'écriture affichée par le widget (changement de jour, synchro iCloud…).
                viewModel.refreshStreak(modelContext: modelContext)
            }
        }
    }

    // MARK: - Subviews
    
    private var addEntryButton: some View {
        PlusButtonView {
            dependencies.journalViewModel.startCreating()
        }
    }

    private var headerInfoView: some View {
        HStack {
            Text("Entrées : \(searchResult.count)")
                .font(.system(.subheadline, design: .serif, weight: .bold))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 4)
    }

    private var mainMenu: some View {
        Menu {
            // SECTION 1 : Valeur ajoutée et contenu
            Section {
                NavigationLink(destination: TrendsView()) {
                    Label("Tendances", systemImage: "chart.bar.fill")
                }
                NavigationLink(destination: CapsuleListView()) {
                    Label("Capsules", systemImage: "leaf.fill") // Plus poétique pour le concept
                }
            }
            
            // SECTION 2 : Personnalisation et confort
            Section("Préférences") {
                NavigationLink(destination: WellbeingAssistantSettingsView()) {
                    Label("Assistant", systemImage: "sparkles")
                }
                NavigationLink(destination: AppearanceSettingsView()) {
                    Label("Apparence", systemImage: "paintbrush.fill")
                }
                NavigationLink(destination: NotificationSettingsView()) {
                    Label("Notifications", systemImage: "bell.badge.fill")
                }
            }
            
            // SECTION 3 : Sécurité et Légal (Moins fréquent)
            Section {
                NavigationLink(destination: SecurityView()) {
                    Label("Confidentialité", systemImage: "shield.checkered")
                }
                NavigationLink(destination: AboutMeView()) {
                    Label("À propos", systemImage: "info.circle")
                }
            }
        } label: {
            Image(systemName: "ellipsis.circle")
                .symbolRenderingMode(.hierarchical)
                .font(.title2)
                .foregroundStyle(dependencies.appearanceManager.currentTitleColor)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 15) {
            Image(systemName: "pencil.and.scribble")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Appuyez sur le bouton '+' pour commencer votre premier journal.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    JournalsView()
        .environment(AppDependencies())
}

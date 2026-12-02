//
//  JournalsManagerSheetView.swift
//  Sentinelle
//
//  Created by Sebby on 03/11/2024.
//

import SwiftUI
#if canImport(JournalingSuggestions)
import JournalingSuggestions
#endif

struct JournalsManagerSheetView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var viewModel = dependencies.journalViewModel

        NavigationStack {
            ZStack {
                SunsetGradientView()
                VStack {
                    AddJournalButtonView(title: "Ajouter au journal", systemImageName: "square.and.pencil") {
                        viewModel.startCreating()
                    }
                    .navigationDestination(isPresented: $viewModel.isEditorPresented) {
                        JournalEditorView()
                    }
#if canImport(JournalingSuggestions)
                    JournalingSuggestionsPicker {
                        Label("Ajouter un moment", systemImage:"wand.and.sparkles")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                Color.suggestionPurple
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
                            )
                            .padding()
                    } onCompletion: { suggestion in
                        if !viewModel.isEditorPresented { viewModel.startCreating() }
                        await viewModel.importSuggestion(suggestion)
                    }
#endif
                    Spacer()
                    CapsuleTimeButton()
                }
                .padding()
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Annuler") {
                            viewModel.closeEditor()
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    JournalsManagerSheetView()
        .environment(AppDependencies())
}


struct AddJournalButtonView: View {
    let title: LocalizedStringKey
    let systemImageName: String?
    var action: () -> Void
    var body: some View {
        Button {
            NotificationManager.triggerImpactFeedback()
            action()
        } label: {
            Label(title, systemImage: systemImageName ?? "")
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]),
                                   startPoint: .leading,
                                   endPoint: .trailing)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
                )
        }
        .padding()
    }
}

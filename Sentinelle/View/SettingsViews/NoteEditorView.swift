//
//  NoteEditorView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 15/01/2026.
//


import SwiftUI
import PhotosUI
#if canImport(JournalingSuggestions)
import JournalingSuggestions
#endif

struct NoteEditorView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var selectedItems = [PhotosPickerItem]()
    @State private var moodViewIsPresented: Bool = false
    @State private var rephraseSheetEntry: JournalEntrySnapshot?
    @FocusState private var focusedField: Field?

    enum Field {
        case title, text
    }

    private var canRephrase: Bool {
        let prefs = dependencies.wellbeingAssistantService.preferences
        let hasText = !dependencies.journalManager.draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return prefs.isEnabled && prefs.enableRephrasing && hasText
    }

    private func currentDraftSnapshot() -> JournalEntrySnapshot {
        let draft = dependencies.journalManager.draft
        return JournalEntrySnapshot(
            id: UUID().uuidString,
            date: draft.date,
            title: draft.title,
            text: draft.text,
            moodType: draft.dailyMood
        )
    }
    
    var body: some View {
        @Bindable var journalManager = dependencies.journalManager

        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        TextField("Titre", text: $journalManager.draft.title)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.primary)
                            .focused($focusedField, equals: .title)
                        if !journalManager.draft.imageData.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                layoutPhotos()
                            }
                            .frame(height: 110)
                        }
                        
                        TextField("Commencer à écrire...", text: $journalManager.draft.text, axis: .vertical)
                            .foregroundStyle(.primary)
                            .focused($focusedField, equals: .text)
                            .lineLimit(5...)
                    }
                    .padding()
                }
                
                customToolbar
            }
            .background(Color(uiColor: .systemBackground).edgesIgnoringSafeArea(.all))
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    HStack(spacing: 20) {
                        Button(action: {
                            journalManager.closeEditor()
                            dismiss()
                        }) {
                            Image(systemName: "arrow.uturn.backward")
                        }
                        
                        Button(action: {
                            journalManager.saveDraft(modelContext: modelContext)
                            if !journalManager.showError {
                                dismiss()
                            }
                        }) {
                            Image(systemName: "checkmark.circle.fill")
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, .blue)
                                .font(.title3)
                        }
                    }
                    .foregroundColor(.gray)
                }
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .toolbarRole(.editor)
            .alert("Erreur", isPresented: $journalManager.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(journalManager.error.localizedDescription)
            }
        }
    }

    private var customToolbar: some View {
        @Bindable var journalManager = dependencies.journalManager

        return HStack(spacing: 25) {
            Group {
#if canImport(JournalingSuggestions)
                JournalingSuggestionsPicker {
                    Image(systemName: "sparkles")
                } onCompletion: { suggestion in
                    let suggestionJournal = await Journal.convertSuggestionToJournal(suggestion)
                    journalManager.draft = JournalDraft(journal: suggestionJournal)
                }
#endif
                PhotosPicker(selection: $selectedItems,
                             maxSelectionCount: 10,
                             matching: .images) {
                    Image(systemName: "photo")
                }
                .onChange(of: selectedItems) { _, _ in
                    loadSelectedItems()
                }

                Button {
                    moodViewIsPresented.toggle()
                } label: {
                    Text(Mood(type: journalManager.draft.dailyMood).icon)
                }

                if canRephrase {
                    Button {
                        rephraseSheetEntry = currentDraftSnapshot()
                    } label: {
                        Image(systemName: "wand.and.stars")
                    }
                    .accessibilityLabel("Reformuler en plus doux")
                }
            }
            .font(.system(size: 20))
            .foregroundColor(.primary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 25)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 5)
        )
        .padding(.bottom, 10)
        .sheet(isPresented: $moodViewIsPresented) {
            MoodSelector(mood: Binding(
                get: { Mood(type: dependencies.journalManager.draft.dailyMood) },
                set: { newMood in
                    dependencies.journalManager.draft.dailyMood = newMood.type
                }
            ))
                .presentationDragIndicator(.hidden)
                .presentationDetents([.fraction(0.3)])
        }
        .sheet(item: $rephraseSheetEntry) { snapshot in
            EntryRephraseSheet(entry: snapshot) { newText in
                dependencies.journalManager.draft.text = newText
            }
            .environment(dependencies)
        }
    }
    
    @ViewBuilder
    private func layoutPhotos() -> some View {
        HStack(spacing: 12) {
            ForEach(dependencies.journalManager.draft.imageData, id: \.self) { data in
                if let uiImage = UIImage(data: data) {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button(action: { removePhoto(data: data) }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.white, .black.opacity(0.7))
                        }
                        .padding(4)
                    }
                }
            }
        }
    }

    private func loadSelectedItems() {
        Task {
            var newImages = [Data]()
            for item in selectedItems {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    newImages.append(data)
                }
            }
            await MainActor.run {
                dependencies.journalManager.draft.imageData = newImages
            }
        }
    }
    
    private func removePhoto(data: Data) {
        if let index = dependencies.journalManager.draft.imageData.firstIndex(of: data) {
            dependencies.journalManager.draft.imageData.remove(at: index)
            if index < selectedItems.count {
                selectedItems.remove(at: index)
            }
        }
    }
}

#Preview {
    NoteEditorView()
        .environment(AppDependencies())
}

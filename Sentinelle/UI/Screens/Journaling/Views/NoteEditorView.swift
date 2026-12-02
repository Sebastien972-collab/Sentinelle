import SwiftUI
import PhotosUI
#if canImport(JournalingSuggestions)
import JournalingSuggestions
#endif

struct NoteEditorView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.modelContext) private var modelContext
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var isPhotoPickerPresented = false
    @State private var moodViewIsPresented = false
    @State private var rephraseSheetEntry: JournalEntrySnapshot?
    @State private var showRewriteConflict = false
    @FocusState private var focusedField: Field?

    private enum Field { case title, text }

    private var canRephrase: Bool {
        let preferences = dependencies.wellbeingAssistantService.preferences
        return preferences.isEnabled && preferences.enableRephrasing
            && !dependencies.journalViewModel.draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canAddPhotos: Bool {
        let model = dependencies.journalViewModel
        return model.draft.remainingPhotoCapacity > 0 && !model.isImportingPhotos && !model.isImportingSuggestion
    }

    var body: some View {
        @Bindable var viewModel = dependencies.journalViewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                TextField("Titre", text: $viewModel.draft.title)
                    .font(.title2.bold())
                    .focused($focusedField, equals: .title)

                JournalPhotoCarousel(
                    photos: viewModel.draft.photos,
                    onAdd: canAddPhotos ? openPhotos : nil,
                    onRemove: viewModel.removePhoto(id:),
                    onMove: { id, offset in viewModel.draft.movePhoto(id: id, by: offset) },
                    onRetry: viewModel.isImportingPhotos ? nil : viewModel.retryPhoto(id:)
                )

                attachmentStatus

                TextField("Commencer à écrire...", text: $viewModel.draft.text, axis: .vertical)
                    .font(.body)
                    .focused($focusedField, equals: .text)
                    .lineLimit(8...)
                    .accessibilityLabel("Texte du journal")

                JournalMomentsView(moments: viewModel.draft.moments) { id in
                    viewModel.draft.moments.removeAll { $0.id == id }
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(uiColor: .systemBackground))
        .navigationTitle(viewModel.isEditing ? Text("Modifier l’entrée") : Text("Nouvelle entrée"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            editorToolbar
                .padding(.horizontal)
                .padding(.vertical, 8)
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Annuler") { viewModel.closeEditor() }
                    .frame(minHeight: 44)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Enregistrer", systemImage: "checkmark") {
                    focusedField = nil
                    viewModel.saveDraft(modelContext: modelContext)
                }
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .disabled(viewModel.draft.hasUnfinishedPhotos || viewModel.isImportingSuggestion)
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Terminer") { focusedField = nil }
            }
        }
        .photosPicker(
            isPresented: $isPhotoPickerPresented,
            selection: $selectedItems,
            maxSelectionCount: max(1, viewModel.draft.remainingPhotoCapacity),
            selectionBehavior: .ordered,
            matching: .images,
            preferredItemEncoding: .current
        )
        .onChange(of: selectedItems) { _, items in
            guard !items.isEmpty else { return }
            viewModel.importPhotos(items)
            // Picker selections are temporary; the draft owns its attachments.
            selectedItems = []
        }
        .sheet(isPresented: $moodViewIsPresented) {
            MoodSelector(mood: Binding(
                get: { Mood(type: viewModel.draft.dailyMood) },
                set: { viewModel.draft.dailyMood = $0.type }
            ))
            .presentationDragIndicator(.visible)
            .presentationDetents([.medium, .large])
        }
        .sheet(item: $rephraseSheetEntry) { snapshot in
            EntryRephraseSheet(entry: snapshot) { proposedText in
                // iCloud, another edit, or a stale completion must never silently
                // overwrite text that changed after this proposal was requested.
                guard viewModel.draftIdentifier == snapshot.id, viewModel.draft.text == snapshot.text else {
                    showRewriteConflict = true
                    return
                }
                viewModel.draft.text = proposedText
            }
            .environment(dependencies)
        }
        .alert("Erreur", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.error.localizedDescription)
        }
        .alert("Le texte a changé", isPresented: $showRewriteConflict) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Vos modifications ont été conservées. Demandez une nouvelle proposition à partir du texte actuel.")
        }
        .onDisappear {
            if !viewModel.isEditorPresented { viewModel.closeEditor() }
        }
    }

    private var editorToolbar: some View {
        let viewModel = dependencies.journalViewModel
        return HStack(spacing: 8) {
#if canImport(JournalingSuggestions)
            JournalingSuggestionsPicker {
                Label("Ajouter un moment", systemImage: "sparkles")
                    .frame(maxWidth: .infinity, minHeight: 44)
            } onCompletion: { suggestion in
                await viewModel.importSuggestion(suggestion)
            }
            .disabled(viewModel.isImportingSuggestion || viewModel.isImportingPhotos)
#endif
            Button(action: openPhotos) {
                Label("Ajouter des photos", systemImage: "photo.badge.plus")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .disabled(!canAddPhotos)

            Button {
                focusedField = nil
                moodViewIsPresented = true
            } label: {
                Text(Mood(type: viewModel.draft.dailyMood).icon)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .accessibilityLabel("Choisir mon humeur")

            if canRephrase {
                Button {
                    focusedField = nil
                    let draft = viewModel.draft
                    rephraseSheetEntry = JournalEntrySnapshot(
                        id: viewModel.draftIdentifier,
                        date: draft.date,
                        title: draft.title,
                        text: draft.text,
                        moodType: draft.dailyMood
                    )
                } label: {
                    Label("Améliorer mon texte", systemImage: "wand.and.stars")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
        }
        .font(.title3)
        .labelStyle(.iconOnly)
        .buttonStyle(.plain)
        .padding(6)
        .glassEffect(.regular, in: Capsule())
    }

    @ViewBuilder
    private var attachmentStatus: some View {
        let viewModel = dependencies.journalViewModel
        if viewModel.isImportingPhotos {
            VStack(alignment: .leading, spacing: 8) {
                ProgressView(value: Double(viewModel.importedPhotoCount), total: Double(max(1, viewModel.photoImportTotal))) {
                    Text("Importation des photos…")
                }
                Button("Interrompre l’importation") { viewModel.cancelPhotoImport() }
                    .frame(minHeight: 44)
            }
            .font(.footnote)
        }
        if viewModel.isImportingSuggestion {
            ProgressView("Ajout du moment…")
                .font(.footnote)
        }
        if viewModel.draft.hasUnfinishedPhotos && !viewModel.isImportingPhotos {
            Text("Réessayez ou retirez les photos en attente pour enregistrer l’entrée.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        ForEach(Array(viewModel.attachmentNotices.enumerated()), id: \.offset) { _, notice in
            Text(notice)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func openPhotos() {
        guard canAddPhotos else { return }
        focusedField = nil
        isPhotoPickerPresented = true
    }
}

#Preview {
    NavigationStack { NoteEditorView() }
        .environment(AppDependencies())
}

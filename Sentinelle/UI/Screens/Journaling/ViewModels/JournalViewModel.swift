//
//  JournalViewModel.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import Foundation
import Observation
import SwiftData
import PhotosUI
#if canImport(JournalingSuggestions)
import JournalingSuggestions
#endif

@MainActor
@Observable
final class JournalViewModel {
    var isEditorPresented: Bool = false
    var draft: JournalDraft = .empty
    var showError: Bool = false
    var error: JournalError = .unknown
    private(set) var isImportingPhotos = false
    private(set) var importedPhotoCount = 0
    private(set) var photoImportTotal = 0
    private(set) var isImportingSuggestion = false
    var attachmentNotices: [String] = []

    private var editingJournal: Journal?
    var isEditing: Bool { editingJournal != nil }
    var draftIdentifier: String { draftSessionID.uuidString }
    private let healthMoodService: HealthKitMoodService
    private let streakStore: StreakStore
    private let photoLoader: any JournalPhotoLoading
    @ObservationIgnored private var photoImportTask: Task<Void, Never>?
    @ObservationIgnored private var suggestionImportTask: Task<Void, Never>?
    @ObservationIgnored private var photoRequests: [UUID: PhotosPickerItem] = [:]
    @ObservationIgnored private var draftSessionID = UUID()
    @ObservationIgnored private var photoRequestID = UUID()
#if canImport(JournalingSuggestions)
    private let suggestionImporter: any JournalSuggestionImporting = SystemJournalSuggestionImporter()
#endif

    init(
        healthMoodService: HealthKitMoodService = HealthKitMoodService(),
        streakStore: StreakStore = StreakStore(),
        photoLoader: (any JournalPhotoLoading)? = nil
    ) {
        self.healthMoodService = healthMoodService
        self.streakStore = streakStore
        self.photoLoader = photoLoader ?? SystemJournalPhotoLoader()
    }

    func startCreating() {
        resetImports()
        editingJournal = nil
        draft = .empty
        isEditorPresented = true
    }

    func startEditing(_ journal: Journal) {
        resetImports()
        editingJournal = journal
        draft = JournalDraft(journal: journal)
        isEditorPresented = true
    }

    @discardableResult
    func saveDraft(modelContext: ModelContext) -> Bool {
        showError = false
        guard !draft.hasUnfinishedPhotos, !isImportingSuggestion else {
            error = .unfinishedAttachments
            showError = true
            return false
        }
        guard isDraftValid else {
            error = .fieldIsEmpty
            showError = true
            return false
        }

        let previousDraft = editingJournal.map(JournalDraft.init(journal:))
        var insertedJournal: Journal?
        do {
            // Encode before touching a managed object; failures keep the draft.
            let momentsData = try draft.encodedMoments()
            if let editingJournal {
                apply(draft, momentsData: momentsData, to: editingJournal)
            } else {
                let newJournal = Journal(
                    date: draft.date,
                    title: draft.title,
                    text: draft.text,
                    dailyMood: draft.dailyMood,
                    imageData: draft.imageData
                )
                newJournal.momentsData = momentsData
                modelContext.insert(newJournal)
                insertedJournal = newJournal
            }
            try modelContext.save()
            let mood = draft.dailyMood
            let entryDate = draft.date
            Task { [healthMoodService] in
                await healthMoodService.saveDailyMood(mood, for: entryDate)
            }
            refreshStreak(modelContext: modelContext)
            closeEditor()
            return true
        } catch {
            // Undo only this editor's mutation, not unrelated context changes.
            if let insertedJournal { modelContext.delete(insertedJournal) }
            if let editingJournal, let previousDraft {
                apply(previousDraft, momentsData: try? previousDraft.encodedMoments(), to: editingJournal)
            }
            self.error = .unknown
            self.showError = true
            return false
        }
    }

    func deleteJournal(_ journal: Journal, modelContext: ModelContext) {
        modelContext.delete(journal)
        do {
            try modelContext.save()
            refreshStreak(modelContext: modelContext)
        } catch {
            self.error = .unknown
            self.showError = true
        }
    }

    /// Recalcule la série d'écriture et la publie pour le widget.
    func refreshStreak(modelContext: ModelContext) {
        let journals = (try? modelContext.fetch(FetchDescriptor<Journal>())) ?? []
        streakStore.update(entryDates: journals.map(\.date))
    }

    func closeEditor() {
        resetImports()
        isEditorPresented = false
        editingJournal = nil
        draft = .empty
    }

    func importPhotos(_ items: [PhotosPickerItem]) {
        guard !isImportingPhotos, !isImportingSuggestion, !items.isEmpty else { return }
        attachmentNotices = []
        var ids: [UUID] = []
        var skippedDuplicates = false
        for item in items {
            if let sourceID = item.itemIdentifier,
               draft.photos.contains(where: { $0.sourceIdentifier == sourceID }) {
                skippedDuplicates = true
                continue
            }
            guard draft.remainingPhotoCapacity > 0 else {
                attachmentNotices.append(String(localized: "La limite de 20 photos par entrée est atteinte."))
                break
            }
            let photo = JournalPhoto(sourceIdentifier: item.itemIdentifier)
            draft.photos.append(photo)
            photoRequests[photo.id] = item
            ids.append(photo.id)
        }
        if skippedDuplicates {
            attachmentNotices.append(String(localized: "Les photos déjà présentes n’ont pas été ajoutées une seconde fois."))
        }
        loadPhotos(ids: ids)
    }

    func retryPhoto(id: UUID) {
        guard !isImportingPhotos, !isImportingSuggestion, photoRequests[id] != nil else { return }
        loadPhotos(ids: [id])
    }

    func removePhoto(id: UUID) {
        draft.photos.removeAll { $0.id == id }
        photoRequests[id] = nil
    }

    func cancelPhotoImport() {
        photoRequestID = UUID()
        photoImportTask?.cancel()
        photoImportTask = nil
        isImportingPhotos = false
        for index in draft.photos.indices where draft.photos[index].data == nil {
            switch draft.photos[index].state {
            case .loading, .waiting:
                draft.photos[index].state = .failed(String(localized: "Importation interrompue. Réessayez ou retirez cette photo."))
            case .ready, .failed:
                break
            }
        }
    }

    private func loadPhotos(ids: [UUID]) {
        guard !ids.isEmpty else { return }
        let sessionID = draftSessionID
        let requestID = UUID()
        photoRequestID = requestID
        isImportingPhotos = true
        importedPhotoCount = 0
        photoImportTotal = ids.count
        // Sequential imports cap decoding and iCloud requests at one while
        // placeholders make progress visible without changing selection order.
        photoImportTask = Task { [weak self] in
            guard let self else { return }
            for id in ids {
                guard !Task.isCancelled, self.draftSessionID == sessionID,
                      self.photoRequestID == requestID else { return }
                guard let item = self.photoRequests[id],
                      let index = self.draft.photos.firstIndex(where: { $0.id == id }) else { continue }
                self.draft.photos[index].state = .loading
                do {
                    let data = try await self.photoLoader.loadPhoto(from: item)
                    try Task.checkCancellation()
                    guard self.draftSessionID == sessionID, self.photoRequestID == requestID else { return }
                    guard let current = self.draft.photos.firstIndex(where: { $0.id == id }) else { continue }
                    if self.draft.photos.contains(where: { $0.id != id && $0.data == data }) {
                        self.removePhoto(id: id)
                        let notice = String(localized: "Les photos déjà présentes n’ont pas été ajoutées une seconde fois.")
                        if !self.attachmentNotices.contains(notice) { self.attachmentNotices.append(notice) }
                    } else {
                        self.draft.photos[current].data = data
                        self.draft.photos[current].state = .ready
                        self.photoRequests[id] = nil
                    }
                } catch {
                    guard !Task.isCancelled, self.draftSessionID == sessionID,
                          self.photoRequestID == requestID else { return }
                    if let current = self.draft.photos.firstIndex(where: { $0.id == id }) {
                        let message = (error as? JournalPhotoProcessingError)?.localizedDescription
                            ?? String(localized: "Impossible de charger cette photo. Vérifiez la connexion pour une photo iCloud, puis réessayez.")
                        self.draft.photos[current].state = .failed(message)
                    }
                }
                self.importedPhotoCount += 1
            }
            guard self.draftSessionID == sessionID, self.photoRequestID == requestID else { return }
            self.isImportingPhotos = false
            self.photoImportTask = nil
        }
    }

#if canImport(JournalingSuggestions)
    func importSuggestion(_ suggestion: JournalingSuggestion) async {
        guard !isImportingSuggestion, !isImportingPhotos else { return }
        let sessionID = draftSessionID
        isImportingSuggestion = true
        attachmentNotices = []
        let task = Task { [weak self] in
            guard let self else { return }
            do {
                let imported = try await self.suggestionImporter.importSuggestion(suggestion)
                try Task.checkCancellation()
                guard self.draftSessionID == sessionID else { return }
                let skipped = self.draft.merge(imported)
                self.attachmentNotices = imported.warnings
                if skipped > 0 {
                    self.attachmentNotices.append(String(localized: "La limite de 20 photos par entrée est atteinte."))
                }
            } catch {
                guard !Task.isCancelled, self.draftSessionID == sessionID else { return }
                self.attachmentNotices = [String(localized: "Ce moment n’a pas pu être ajouté. Votre entrée est conservée.")]
            }
            guard self.draftSessionID == sessionID else { return }
            self.isImportingSuggestion = false
            self.suggestionImportTask = nil
        }
        suggestionImportTask = task
        await task.value
    }
#endif

    private func resetImports() {
        draftSessionID = UUID()
        cancelPhotoImport()
        suggestionImportTask?.cancel()
        suggestionImportTask = nil
        isImportingSuggestion = false
        photoRequests = [:]
        attachmentNotices = []
        showError = false
    }

    private func apply(_ draft: JournalDraft, momentsData: Data?, to journal: Journal) {
        journal.title = draft.title
        journal.text = draft.text
        journal.dailyMood = draft.dailyMood.rawValue
        journal.imageData = draft.imageData
        journal.date = draft.date
        journal.momentsData = momentsData
    }

    private var isDraftValid: Bool {
        !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        || !draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        || !draft.imageData.isEmpty
        || !draft.moments.isEmpty
    }
}

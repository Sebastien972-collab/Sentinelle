//
//  JournalViewModel.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class JournalViewModel {
    var isEditorPresented: Bool = false
    var draft: JournalDraft = .empty
    var showError: Bool = false
    var error: JournalError = .unknown

    private var editingJournal: Journal?
    private let healthMoodService: HealthKitMoodService
    private let streakStore: StreakStore

    init(
        healthMoodService: HealthKitMoodService = HealthKitMoodService(),
        streakStore: StreakStore = StreakStore()
    ) {
        self.healthMoodService = healthMoodService
        self.streakStore = streakStore
    }

    func startCreating() {
        editingJournal = nil
        draft = .empty
        isEditorPresented = true
    }

    func startEditing(_ journal: Journal) {
        editingJournal = journal
        draft = JournalDraft(journal: journal)
        isEditorPresented = true
    }

    func saveDraft(modelContext: ModelContext) {
        guard isDraftValid else {
            error = .fieldIsEmpty
            showError = true
            return
        }

        if let editingJournal {
            editingJournal.title = draft.title
            editingJournal.text = draft.text
            editingJournal.dailyMood = draft.dailyMood.rawValue
            editingJournal.imageData = draft.imageData
            editingJournal.date = draft.date
        } else {
            let newJournal = Journal(
                date: draft.date,
                title: draft.title,
                text: draft.text,
                dailyMood: draft.dailyMood,
                imageData: draft.imageData
            )
            modelContext.insert(newJournal)
        }

        do {
            try modelContext.save()
            let mood = draft.dailyMood
            let entryDate = draft.date
            Task { [healthMoodService] in
                await healthMoodService.saveDailyMood(mood, for: entryDate)
            }
            refreshStreak(modelContext: modelContext)
            closeEditor()
        } catch {
            self.error = .unknown
            self.showError = true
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
        isEditorPresented = false
        editingJournal = nil
        draft = .empty
    }

    private var isDraftValid: Bool {
        !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        || !draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        || !draft.imageData.isEmpty
    }
}

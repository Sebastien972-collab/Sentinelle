//
//  JournalingSuggestion+Journal.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

#if canImport(JournalingSuggestions)
import Foundation
import JournalingSuggestions
import UIKit

extension Journal {
    static func convertSuggestionToJournal(_ suggestion: JournalingSuggestion) async -> Journal {
        let journal = Journal(
            date: suggestion.date?.start ?? Date(),
            title: suggestion.title,
            text: "",
            dailyMood: .neutral
        )
        let suggestionContent = await suggestion.content(forType: UIImage.self)

        if #available(iOS 18.0, *) {
            if let reflection = await suggestion.content(forType: JournalingSuggestion.Reflection.self).first {
                journal.text = reflection.prompt
            }
            if let stateOfMind = await suggestion.content(forType: JournalingSuggestion.StateOfMind.self).first {
                if stateOfMind.state.valence >= 0.5 {
                    journal.dailyMood = MoodType.happy.rawValue
                } else if stateOfMind.state.valence < -0.5 {
                    journal.dailyMood = MoodType.neutral.rawValue
                } else {
                    journal.dailyMood = MoodType.sad.rawValue
                }
            }
        }

        for suggestion in suggestionContent {
            if let imageData = suggestion.jpegData(compressionQuality: 0.8) {
                journal.imageData.append(imageData)
            }
        }
        return journal
    }
}
#endif

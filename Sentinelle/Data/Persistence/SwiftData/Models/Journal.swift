//
//  Journal.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import Foundation
import SwiftData

@Model
class Journal: Identifiable {
    // CloudKit impose une valeur par défaut (ou un optionnel) sur chaque propriété persistée.
    var id: String = UUID().uuidString
    var date: Date = Date.now
    var title: String = ""
    var text: String = ""
    var dailyMood: String = MoodType.neutral.rawValue
    var imageData: [Data] = []
    // Additive optional attribute: existing stores migrate without replacing
    // entries or changing the image schema; compatible with CloudKit defaults.
    @Attribute(.externalStorage) var momentsData: Data? = nil

    var moments: [JournalMoment] {
        guard let momentsData else { return [] }
        return (try? JSONDecoder().decode([JournalMoment].self, from: momentsData)) ?? []
    }
    
    init(date: Date, title: String, text: String, dailyMood: MoodType) {
        self.date = date
        self.title = title
        self.text = text
        self.dailyMood = dailyMood.rawValue
        self.imageData = []
    }
    
    init(date: Date, title: String, text: String, dailyMood: MoodType, imageData: [Data]) {
        self.date = date
        self.title = title
        self.text = text
        self.dailyMood = dailyMood.rawValue
        self.imageData = imageData
    }
    
    func wordCount () -> Int {
        let words = text.split(separator: " ")
        return words.count
    }
    func dateFormated() -> String {
        date.formatted(.relative(presentation: .named))
    }
    
    static var preview1: Journal = Journal(date: randomDate(),title: "Mon titre du journal", text: "Aujourd'hui, je suis reconnaissant pour : 1. Le café que j'ai partagé avec mon ami ce matin.\n 2. Le soleil qui brillait pendant ma promenade.\n 3. La gentillesse de ma collègue qui m'a aidé avec un projet difficile.", dailyMood: .motivated)
    static var preview2: Journal = Journal(date: randomDate(), title: "", text: "Pratiques de bien:- J'ai médité pendant 10 minutes ce matin.\n - J'ai pris le temps de lire un livre en soirée.\n- J'ai essayé une nouvelle recette saine pour le dîner.", dailyMood: .angry)
    static var preview3: Journal = Journal(date: randomDate(),title: "Mon titre du journal", text: "Aujourd'hui, je suis reconnaissant pour : 1. Le café que j'ai partagé avec mon ami ce matin.\n 2. Le soleil qui brillait pendant ma promenade.\n 3. La gentillesse de ma collègue qui m'a aidé avec un projet difficile.", dailyMood: .calm)
    static var preview4: Journal = Journal(date: randomDate(), title: "", text: "Pratiques de bien:- J'ai médité pendant 10 minutes ce matin.\n - J'ai pris le temps de lire un livre en soirée.\n- J'ai essayé une nouvelle recette saine pour le dîner.", dailyMood: .jubilant)
    static var preview5: Journal = Journal(date: randomDate(),title: "Today's journal", text: "Aujourd'hui, je suis reconnaissant pour : 1. Le café que j'ai partagé avec mon ami ce matin.\n 2. Le soleil qui brillait pendant ma promenade.\n 3. La gentillesse de ma collègue qui m'a aidé avec un projet difficile.", dailyMood: .depressed)
    static var preview6: Journal = Journal(date: randomDate(), title: "Mon titre du journal", text: "Pratiques de bien:- J'ai médité pendant 10 minutes ce matin.\n - J'ai pris le temps de lire un livre en soirée.\n- J'ai essayé une nouvelle recette saine pour le dîner.", dailyMood: .neutral)
    static var preview7: Journal = Journal(date: randomDate(), title: "Mon titre du journal", text: "Pratiques de bien:- J'ai médité pendant 10 minutes ce matin.\n - J'ai pris le temps de lire un livre en soirée.\n- J'ai essayé une nouvelle recette saine pour le dîner.", dailyMood: .neutral)
    
    static private func randomDate() -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd-yyyy" //
        let startDate = formatter.date(from: "01-01-2020")!
        let endDate = formatter.date(from: "12-31-2024")!
        let timeInterval = endDate.timeIntervalSince(startDate)
        let randomTimeInterval = TimeInterval(arc4random_uniform(UInt32(timeInterval)))
        return startDate.addingTimeInterval(randomTimeInterval)
    }
}

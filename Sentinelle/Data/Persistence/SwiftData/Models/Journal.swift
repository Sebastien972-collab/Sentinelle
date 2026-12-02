//
//  Journal.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import Foundation
import CryptoKit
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
    @Relationship(deleteRule: .cascade, inverse: \JournalVideo.journal) var videos: [JournalVideo]?
    // Prefix distinguishes missing iCloud movie records from image slots during sync.
    var mediaOrder: [String]?

    var mediaPhotos: [JournalPhoto] {
        let images = imageData
        let movies = videos ?? []
        let byID = Dictionary(movies.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var imageIndex = 0
        var result: [JournalPhoto] = []
        var usedVideoIDs = Set<UUID>()
        for key in mediaOrder ?? [] {
            guard let uuid = UUID(uuidString: String(key.dropFirst())) else { continue }
            if key.first == "v", let movie = byID[uuid], usedVideoIDs.insert(uuid).inserted {
                result.append(JournalPhoto(video: movie))
            } else if key.first == "p", imageIndex < images.count {
                result.append(JournalPhoto(id: uuid, data: images[imageIndex]))
                imageIndex += 1
            }
        }
        for index in imageIndex..<images.count {
            // Stable between renders for journals created before mediaOrder existed.
            result.append(JournalPhoto(id: legacyMediaID(seed: String(index)), data: images[index]))
        }
        for movie in movies where usedVideoIDs.insert(movie.id).inserted {
            result.append(JournalPhoto(video: movie))
        }
        if mediaOrder == nil {
            for moment in moments where moment.kind == .song {
                guard let cover = moment.artworkData, !cover.isEmpty,
                      !result.contains(where: { !$0.isVideo && $0.data == cover }) else { continue }
                result.append(JournalPhoto(id: legacyMediaID(seed: "cover/\(moment.id)"), data: cover))
            }
        }
        return result
    }

    private func legacyMediaID(seed: String) -> UUID {
        let bytes = Array(SHA256.hash(data: Data("\(id)/\(seed)".utf8)))
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                           bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }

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

//
//  TimeCapsule.swift
//  Sentinelle
//
//  Created by Sebby on 05/12/2024.
//

import Foundation
import SwiftData

@Model
class TimeCapsule: Identifiable {
    // CloudKit ne supporte pas @Attribute(.unique) et impose une valeur par défaut sur chaque propriété.
    var id: UUID = UUID()
    var message: String = ""
    var creationDate: Date = Date.now
    var openDate: Date = Date.now
    var isOpened: Bool = false
    
    init(message: String, openDate: Date) {
        self.id = UUID()
        self.message = message
        self.creationDate = Date.now
        self.openDate = openDate
    }
    
    
}

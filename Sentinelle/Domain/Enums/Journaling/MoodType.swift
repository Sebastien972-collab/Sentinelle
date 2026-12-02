//
//  MoodType.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 31/08/2026.
//

import Foundation

enum MoodType: String, CaseIterable, Hashable, Codable {
    case jubilant = "Très heureux"
    case happy = "Heureux"
    case motivated = "Motivé"
    case calm = "Calme"
    case neutral = "Neutre"
    case stressed = "Stressé"
    case sad = "Triste"
    case depressed = "Déprimé"
    case angry = "Énervé"
    case tired = "Fatigué"
    case confused = "Confus"
}

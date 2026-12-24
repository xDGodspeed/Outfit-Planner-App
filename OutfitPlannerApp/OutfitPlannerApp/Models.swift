//
//  Models.swift
//  OutfitPlannerApp
//
//  Created by iMac-41 on 24/12/26.
//

import Foundation

enum Occasion: String, CaseIterable, Identifiable {
    case casual = "Casual"
    case work = "Work"
    case party = "Party"
    case workout = "Workout"
    case formal = "Formal"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .casual:  return "👕"
        case .work:    return "💼"
        case .party:   return "🎉"
        case .workout: return "🏃"
        case .formal:  return "🤵"
        }
    }
}

struct OutfitItem: Identifiable {
    let id = UUID()
    var title: String
    var occasion: Occasion
    var date: Date
    var isEventDay: Bool      // "Urgent" in the sketch
    var isWorn: Bool = false  // "Complete / incomplete" in the sketch
}

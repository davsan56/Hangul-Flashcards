//
//  Item.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import Foundation
import SwiftData

enum FlashcardCategory: String, Codable, CaseIterable {
    case vowel = "Vowel"
    case consonant = "Consonant"
    case word = "Word"
    case all = "All"
}

@Model
final class Flashcard {
    var id: UUID
    var hangul: String
    var english: String
    var romanization: String?
    var category: String
    var createdAt: Date
    
    init(hangul: String, english: String, romanization: String? = nil, category: FlashcardCategory = .word) {
        self.id = UUID()
        self.hangul = hangul
        self.english = english
        self.romanization = romanization
        self.category = category.rawValue
        self.createdAt = Date()
    }
    
    var categoryEnum: FlashcardCategory {
        FlashcardCategory(rawValue: category) ?? .word
    }
}

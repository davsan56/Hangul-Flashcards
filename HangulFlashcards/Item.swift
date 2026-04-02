//
//  Item.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID
    var name: String
    var createdAt: Date
    var isBuiltIn: Bool // Built-in categories like vowels, consonants
    
    init(name: String, isBuiltIn: Bool = false) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.isBuiltIn = isBuiltIn
    }
    
    // Built-in categories - use shared instances
    private static var _vowels: Category?
    static var vowels: Category {
        if _vowels == nil {
            _vowels = Category(name: "Vowels", isBuiltIn: true)
        }
        return _vowels!
    }
    
    private static var _consonants: Category?
    static var consonants: Category {
        if _consonants == nil {
            _consonants = Category(name: "Consonants", isBuiltIn: true)
        }
        return _consonants!
    }
    
    private static var _words: Category?
    static var words: Category {
        if _words == nil {
            _words = Category(name: "Words", isBuiltIn: true)
        }
        return _words!
    }
}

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
    var categoryString: String // Keep original string field for backward compatibility
    var category: Category? // New relationship-based category
    var createdAt: Date
    
    init(hangul: String, english: String, romanization: String? = nil, category: Category? = nil) {
        self.id = UUID()
        self.hangul = hangul
        self.english = english
        self.romanization = romanization
        self.categoryString = category?.name ?? "Uncategorized"
        self.category = category
        self.createdAt = Date()
    }
    
    // For backward compatibility with sample data
    convenience init(hangul: String, english: String, romanization: String? = nil, category: FlashcardCategory = .word) {
        let cat: Category?
        switch category {
        case .vowel: cat = Category.vowels
        case .consonant: cat = Category.consonants
        case .word: cat = Category.words
        case .all: cat = nil // "All" category doesn't have a specific category
        }
        self.init(hangul: hangul, english: english, romanization: romanization, category: cat)
    }
    
    var categoryName: String {
        category?.name ?? categoryString
    }
    
    var categoryEnum: FlashcardCategory {
        let name = category?.name ?? categoryString
        switch name {
        case "Vowel", "Vowels": return .vowel
        case "Consonant", "Consonants": return .consonant
        case "Word", "Words": return .word
        case "All": return .all
        default: return .word
        }
    }
}

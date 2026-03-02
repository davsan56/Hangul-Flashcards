//
//  FlashcardManager.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import Foundation
import SwiftUI

struct ManagerState: Codable {
    var currentIndex: Int
    var shuffledCardIDs: [UUID]
    var correctCardIDs: [UUID]
    var incorrectCardIDs: [UUID]
    var isComplete: Bool
}

@Observable
class FlashcardManager {
    var currentIndex: Int = 0
    var shuffledCards: [Flashcard] = []
    var allCards: [Flashcard] = []
    var correctCards: Set<UUID> = []
    var incorrectCards: Set<UUID> = []
    var isComplete: Bool = false
    
    private var category: FlashcardCategory
    
    init(category: FlashcardCategory = .all) {
        self.category = category
        loadState()
    }
    
    private var stateKey: String {
        "FlashcardManager_\(category.rawValue)"
    }
    
    private func saveState() {
        let state = ManagerState(
            currentIndex: currentIndex,
            shuffledCardIDs: shuffledCards.map { $0.id },
            correctCardIDs: Array(correctCards),
            incorrectCardIDs: Array(incorrectCards),
            isComplete: isComplete
        )
        
        if let encoded = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(encoded, forKey: stateKey)
        }
    }
    
    private func loadState() {
        guard let data = UserDefaults.standard.data(forKey: stateKey),
              let state = try? JSONDecoder().decode(ManagerState.self, from: data) else {
            return
        }
        
        currentIndex = state.currentIndex
        correctCards = Set(state.correctCardIDs)
        incorrectCards = Set(state.incorrectCardIDs)
        isComplete = state.isComplete
    }
    
    func loadCards(_ cards: [Flashcard]) {
        allCards = cards
        
        // Try to restore previous shuffle order
        if let data = UserDefaults.standard.data(forKey: stateKey),
           let state = try? JSONDecoder().decode(ManagerState.self, from: data) {
            
            // Rebuild shuffled cards from saved IDs
            let cardDict = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0) })
            let restoredCards = state.shuffledCardIDs.compactMap { cardDict[$0] }
            
            // Only restore if the card count matches (no cards added/removed)
            if restoredCards.count == cards.count {
                shuffledCards = restoredCards
                return
            }
        }
        
        // First time or cards changed, create new shuffle
        if shuffledCards.isEmpty || shuffledCards.count != cards.count {
            reshuffleCards()
        }
    }
    
    func reshuffleCards(incorrectOnly: Bool = false) {
        if incorrectOnly {
            let incorrect = allCards.filter { incorrectCards.contains($0.id) }
            shuffledCards = incorrect.shuffled()
        } else {
            shuffledCards = allCards.shuffled()
        }
        currentIndex = 0
        correctCards.removeAll()
        incorrectCards.removeAll()
        isComplete = false
        saveState()
    }
    
    func markCorrect() {
        guard let currentCard = currentCard else { return }
        correctCards.insert(currentCard.id)
        incorrectCards.remove(currentCard.id)
        nextCard()
    }
    
    func markIncorrect() {
        guard let currentCard = currentCard else { return }
        incorrectCards.insert(currentCard.id)
        correctCards.remove(currentCard.id)
        nextCard()
    }
    
    private func nextCard() {
        if currentIndex < shuffledCards.count - 1 {
            currentIndex += 1
        } else {
            // Reached the end
            isComplete = true
        }
        saveState()
    }
    
    var currentCard: Flashcard? {
        guard !shuffledCards.isEmpty, currentIndex < shuffledCards.count else {
            return nil
        }
        return shuffledCards[currentIndex]
    }
    
    var progress: String {
        guard !shuffledCards.isEmpty else { return "0/0" }
        return "\(currentIndex + 1)/\(shuffledCards.count)"
    }
    
    var correctCount: Int {
        correctCards.count
    }
    
    var incorrectCount: Int {
        incorrectCards.count
    }
    
    var totalAnswered: Int {
        correctCards.count + incorrectCards.count
    }
    
    var accuracy: Double {
        guard totalAnswered > 0 else { return 0 }
        return Double(correctCount) / Double(totalAnswered) * 100
    }
}

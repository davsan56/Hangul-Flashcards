//
//  AddEditWordView.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import SwiftData
import Translation

struct AddEditWordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var flashcard: Flashcard?
    
    @State private var hangulText: String = ""
    @State private var englishText: String = ""
    @State private var romanizationText: String = ""
    @State private var selectedCategory: FlashcardCategory = .word
    @State private var translationConfig: TranslationSession.Configuration?
    
    var isEditing: Bool {
        flashcard != nil
    }
    
    init(flashcard: Flashcard? = nil) {
        self.flashcard = flashcard
        _hangulText = State(initialValue: flashcard?.hangul ?? "")
        _englishText = State(initialValue: flashcard?.english ?? "")
        _romanizationText = State(initialValue: flashcard?.romanization ?? "")
        _selectedCategory = State(initialValue: flashcard?.categoryEnum ?? .word)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("English")) {
                    TextField("Enter English word", text: $englishText)
                        .font(.title2)
                    
                    if !englishText.isEmpty && !isEditing {
                        Button(action: {
                            translationConfig = TranslationSession.Configuration(
                                source: Locale.Language(identifier: "en"),
                                target: Locale.Language(identifier: "ko")
                            )
                        }) {
                            HStack {
                                Image(systemName: "character.bubble")
                                Text("Auto-translate to Korean")
                            }
                        }
                    }
                }
                
                Section(header: Text("Korean (한글)")) {
                    TextField("Enter Korean word", text: $hangulText)
                        .font(.title2)
                        .onChange(of: hangulText) { oldValue, newValue in
                            // Auto-generate romanization when hangul changes
                            if !newValue.isEmpty {
                                romanizationText = hangulToRomanization(newValue)
                            }
                        }
                }
                
                Section(header: Text("Romanization (Auto-generated)")) {
                    TextField("e.g., annyeonghaseyo", text: $romanizationText)
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle(isEditing ? "Edit Word" : "Add Word")
            .navigationBarTitleDisplayMode(.inline)
            .translationTask(translationConfig) { session in
                guard !englishText.isEmpty else { return }
                
                let response = try? await session.translate(englishText)
                
                if let translatedText = response?.targetText {
                    hangulText = translatedText
                }
                
                // Invalidate config so it can be triggered again
                translationConfig = nil
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveCard()
                    }
                    .disabled(hangulText.isEmpty || englishText.isEmpty)
                }
            }
        }
    }
    
    private func saveCard() {
        if let flashcard = flashcard {
            // Edit existing card
            flashcard.hangul = hangulText
            flashcard.english = englishText
            flashcard.romanization = romanizationText.isEmpty ? nil : romanizationText
            flashcard.category = selectedCategory.rawValue
        } else {
            // Create new card (always as .word category)
            let rom = romanizationText.isEmpty ? nil : romanizationText
            let newCard = Flashcard(hangul: hangulText, english: englishText, romanization: rom, category: .word)
            modelContext.insert(newCard)
        }
        
        dismiss()
    }
    
    private func hangulToRomanization(_ hangul: String) -> String {
        // Basic romanization using Foundation's string transform
        let mutableString = NSMutableString(string: hangul)
        CFStringTransform(mutableString, nil, "Latin-Hangul" as CFString, true)
        
        // Clean up and format
        var romanized = mutableString as String
        romanized = romanized.lowercased()
        romanized = romanized.replacingOccurrences(of: " ", with: "")
        
        return romanized
    }
}

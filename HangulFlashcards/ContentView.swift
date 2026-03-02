//
//  ContentView.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Flashcard.createdAt) private var flashcards: [Flashcard]
    @State private var managers: [FlashcardCategory: FlashcardManager] = [
        .all: FlashcardManager(category: .all),
        .vowel: FlashcardManager(category: .vowel),
        .consonant: FlashcardManager(category: .consonant),
        .word: FlashcardManager(category: .word)
    ]
    @State private var showingWordList = false
    @State private var showingAddSheet = false
    @State private var selectedMode: FlashcardCategory = .all
    
    var currentManager: FlashcardManager {
        managers[selectedMode] ?? FlashcardManager(category: selectedMode)
    }
    
    var filteredFlashcards: [Flashcard] {
        if selectedMode == .all {
            return flashcards
        }
        return flashcards.filter { $0.category == selectedMode.rawValue }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.purple.opacity(0.3), .blue.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header with title and word list button
                HStack {
                    Text("한글 Flashcards")
                        .font(.largeTitle)
                        .bold()
                    
                    Spacer()
                    
                    Button(action: { showingWordList = true }) {
                        Image(systemName: "list.bullet")
                            .font(.title2)
                            .padding()
                            .background(Color.white.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
                .padding()
                .padding(.top)
                
                // Mode selector
                Picker("Mode", selection: $selectedMode) {
                    ForEach(FlashcardCategory.allCases, id: \.self) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                Spacer()
                
                if currentManager.isComplete {
                    // Results page
                    ResultsView(
                        manager: currentManager,
                        onPracticeIncorrect: {
                            currentManager.reshuffleCards(incorrectOnly: true)
                        },
                        onPracticeAll: {
                            currentManager.reshuffleCards()
                        }
                    )
                } else if let currentCard = currentManager.currentCard {
                    // Main flashcard display
                    FlashcardView(flashcard: currentCard)
                        .id(currentCard.id)
                    
                    // Progress indicator
                    Text(currentManager.progress)
                        .font(.headline)
                        .padding()
                    
                    // Correct/Wrong buttons
                    HStack(spacing: 40) {
                        Button(action: {
                            currentManager.markIncorrect()
                        }) {
                            VStack(spacing: 5) {
                                Image(systemName: "x.circle.fill")
                                    .font(.system(size: 50))
                                Text("Wrong")
                                    .font(.headline)
                            }
                            .foregroundColor(.red)
                        }
                        
                        Button(action: {
                            currentManager.markCorrect()
                        }) {
                            VStack(spacing: 5) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 50))
                                Text("Correct")
                                    .font(.headline)
                            }
                            .foregroundColor(.green)
                        }
                    }
                    .padding()
                } else {
                    // Empty state
                    VStack(spacing: 20) {
                        Image(systemName: "square.stack.3d.up.slash")
                            .font(.system(size: 80))
                            .foregroundColor(.gray)
                        
                        Text("No flashcards yet")
                            .font(.title)
                            .foregroundColor(.gray)
                        
                        Button(action: { showingAddSheet = true }) {
                            Label("Add Your First Word", systemImage: "plus.circle.fill")
                                .font(.headline)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                }
                
                Spacer()
            }
        }
        .sheet(isPresented: $showingWordList) {
            WordListView()
        }
        .sheet(isPresented: $showingAddSheet) {
            AddEditWordView()
        }
        .onChange(of: flashcards) { oldValue, newValue in
            // Update all managers when flashcards change
            for category in FlashcardCategory.allCases {
                let filtered = category == .all ? flashcards : flashcards.filter { $0.category == category.rawValue }
                managers[category]?.loadCards(filtered)
            }
        }
        .onChange(of: selectedMode) { oldValue, newValue in
            // Load cards for the newly selected mode if not already loaded
            if let manager = managers[selectedMode] {
                manager.loadCards(filteredFlashcards)
            }
        }
        .onAppear {
            // Load initial cards and add sample data if empty
            if flashcards.isEmpty {
                addSampleData()
            }
            // Initialize all managers
            for category in FlashcardCategory.allCases {
                let filtered = category == .all ? flashcards : flashcards.filter { $0.category == category.rawValue }
                managers[category]?.loadCards(filtered)
            }
        }
    }
    
    private func addSampleData() {
        for (hangul, english, romanization, category) in SampleData.flashcards {
            let card = Flashcard(hangul: hangul, english: english, romanization: romanization, category: category)
            modelContext.insert(card)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Flashcard.self, inMemory: true)
}

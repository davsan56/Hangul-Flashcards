//
//  WordListView.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import SwiftData

struct WordListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Flashcard.createdAt, order: .reverse) private var flashcards: [Flashcard]
    @State private var showingAddSheet = false
    @State private var editingCard: Flashcard?
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(flashcards) { card in
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(card.hangul)
                                .font(.title2)
                                .bold()
                            HStack(spacing: 8) {
                                Text(card.english)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("•")
                                    .foregroundColor(.secondary)
                                Text(card.categoryEnum.rawValue)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(categoryColor(for: card.categoryEnum))
                                    .foregroundColor(.white)
                                    .cornerRadius(4)
                            }
                        }
                        Spacer()
                        Button(action: {
                            editingCard = card
                        }) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 5)
                }
                .onDelete(perform: deleteCards)
            }
            .navigationTitle("Word List")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Label("Add Word", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditWordView()
            }
            .sheet(item: $editingCard) { card in
                AddEditWordView(flashcard: card)
            }
        }
    }
    
    private func deleteCards(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(flashcards[index])
        }
    }
    
    private func categoryColor(for category: FlashcardCategory) -> Color {
        switch category {
        case .vowel:
            return .green
        case .consonant:
            return .orange
        case .word:
            return .blue
        case .all:
            return .gray
        }
    }
}

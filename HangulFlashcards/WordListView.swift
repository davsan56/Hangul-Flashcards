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
    @Query(sort: \Category.name) private var categories: [Category]
    @State private var showingAddSheet = false
    @State private var editingCard: Flashcard?
    @State private var selectedCategoryFilter: String = "All"
    
    var filteredFlashcards: [Flashcard] {
        if selectedCategoryFilter == "All" {
            return flashcards
        } else {
            return flashcards.filter { $0.categoryName == selectedCategoryFilter }
        }
    }
    
    var availableCategories: [String] {
        var cats = ["All"]
        cats.append(contentsOf: categories.map { $0.name })
        // Add any categories that exist in flashcards but not in the categories list
        let flashcardCategories = Set(flashcards.compactMap { $0.categoryName })
        for category in flashcardCategories where !cats.contains(category) {
            cats.append(category)
        }
        return cats.sorted()
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                // Category filter picker
                HStack {
                    Text("Filter by Category:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Picker("Category", selection: $selectedCategoryFilter) {
                        ForEach(availableCategories, id: \.self) { categoryName in
                            Text(categoryName).tag(categoryName)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Spacer()
                    
                    Text("\(filteredFlashcards.count) words")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top)
                
                List {
                    ForEach(filteredFlashcards) { card in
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
                                Text(card.categoryName)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(categoryColor(for: card.category))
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
    }
    
    private func deleteCards(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredFlashcards[index])
        }
    }
    
    private func categoryColor(for category: Category?) -> Color {
        guard let category = category else {
            return .gray // Uncategorizeed
        }
        
        switch category.name {
        case "Vowels":
            return .green
        case "Consonants":
            return .orange
        case "Words":
            return .blue
        default:
            return .purple // Custom categories
        }
    }
}

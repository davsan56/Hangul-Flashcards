////
////  CategoryManagerView.swift
////  HangulFlashcards
////
////  Created by David San Antonio on 2/24/26.
////
//
import SwiftUI
import SwiftData
import Foundation

struct CategoryManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.name) private var categories: [Category]
    @State private var showingAddCategory = false
    @State private var newCategoryName = ""
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Built-in Categories")) {
                    ForEach(categories.filter { $0.isBuiltIn }) { category in
                        HStack {
                            Text(category.name)
                            Spacer()
                            Image(systemName: "lock.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Custom Categories")) {
                    ForEach(categories.filter { !$0.isBuiltIn }) { category in
                        HStack {
                            Text(category.name)
                            Spacer()
                            Button(action: {
                                deleteCategory(category)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    if categories.filter({ !$0.isBuiltIn }).isEmpty {
                        Text("No custom categories yet")
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
            .navigationTitle("Manage Categories")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddCategory = true }) {
                        Label("Add Category", systemImage: "plus")
                    }
                }
            }
            .alert("Add Category", isPresented: $showingAddCategory) {
                TextField("Category Name", text: $newCategoryName)
                Button("Cancel", role: .cancel) {
                    newCategoryName = ""
                }
                Button("Add") {
                    addCategory()
                }
                .disabled(newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty)
            } message: {
                Text("Enter a name for the new category")
            }
        }
    }
    
    private func addCategory() {
        let trimmedName = newCategoryName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }
        
        // Check if category already exists
        if categories.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) {
            // Could show an error, but for now just ignore
            newCategoryName = ""
            return
        }
        
        let newCategory = Category(name: trimmedName, isBuiltIn: false)
        modelContext.insert(newCategory)
        newCategoryName = ""
    }
    
    private func deleteCategory(_ category: Category) {
        // Check if any flashcards use this category
        do {
            let flashcardsToUpdate = try modelContext.fetch(FetchDescriptor<Flashcard>())
            let flashcardsInCategory = flashcardsToUpdate.filter { $0.category?.id == category.id }
            
            if !flashcardsInCategory.isEmpty {
                // Move flashcards to "Words" category or uncategorized
                if let wordsCategory = categories.first(where: { $0.name == "Words" }) {
                    flashcardsInCategory.forEach { $0.category = wordsCategory }
                } else {
                    flashcardsInCategory.forEach { $0.category = nil }
                }
            }
        } catch {
            // If fetch fails, just proceed with deletion
            print("Error fetching flashcards: \(error)")
        }
        
        modelContext.delete(category)
    }
}

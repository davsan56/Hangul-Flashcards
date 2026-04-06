//
//  ContentView.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Flashcard.createdAt) private var flashcards: [Flashcard]
    @Query(sort: \Category.name) private var categories: [Category]
    @State private var managers: [String: FlashcardManager] = [:] // Key is category name
    @State private var showingWordList = false
    @State private var showingAddSheet = false
    @State private var showingCategoryManager = false
    @State private var showingDataManagement = false
    @AppStorage("selectedCategoryName") private var selectedCategoryName: String = "All"
    
    var selectedCategory: Category? {
        categories.first { $0.name == selectedCategoryName } ?? (selectedCategoryName == "All" ? nil : nil)
    }
    
    var currentManager: FlashcardManager {
        managers[selectedCategoryName] ?? FlashcardManager(categoryName: selectedCategoryName)
    }
    
    var filteredFlashcards: [Flashcard] {
        if selectedCategoryName == "All" {
            return flashcards
        } else if let category = selectedCategory {
            return flashcards.filter { $0.category?.id == category.id }
        } else {
            // Fallback to string-based filtering for backward compatibility
            return flashcards.filter { $0.categoryString == selectedCategoryName }
        }
    }
    
    var availableCategories: [String] {
        var cats = ["All"]
        cats.append(contentsOf: categories.map { $0.name })
        return cats
    }

    @ViewBuilder
    private var sessionContent: some View {
        if currentManager.isComplete {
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
            FlashcardView(flashcard: currentCard)
                .id(currentCard.id)

            Text(currentManager.progress)
                .font(.headline)
                .padding()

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
                // Header with title and buttons
                HStack {
                    Text("한글 Flashcards")
                        .font(.largeTitle)
                        .bold()
                    
                    Spacer()
                    
                    Button(action: { showingDataManagement = true }) {
                        Image(systemName: "arrow.up.arrow.down.circle")
                            .font(.title2)
                            .padding()
                            .background(Color.white.opacity(0.3))
                            .clipShape(Circle())
                    }
                    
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
                HStack {
                    Picker("Category", selection: $selectedCategoryName) {
                        ForEach(availableCategories, id: \.self) { categoryName in
                            Text(categoryName).tag(categoryName)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Button(action: { showingCategoryManager = true }) {
                        Image(systemName: "folder.badge.plus")
                            .font(.title3)
                            .padding(8)
                            .background(Color.white.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                
                Spacer()

                sessionContent
                
                Spacer()
            }
        }
        .sheet(isPresented: $showingWordList) {
            WordListView()
        }
        .sheet(isPresented: $showingAddSheet) {
            AddEditWordView()
        }
        .sheet(isPresented: $showingCategoryManager) {
            CategoryManagerView()
        }
        .sheet(isPresented: $showingDataManagement) {
            DataManagementView()
        }
        .onChange(of: flashcards) { oldValue, newValue in
            // Update all managers when flashcards change
            updateManagers()
        }
        .onChange(of: selectedCategoryName) { oldValue, newValue in
            // Load cards for the newly selected category if not already loaded
            if let manager = managers[selectedCategoryName] {
                manager.loadCards(filteredFlashcards)
            }
        }
        .onChange(of: categories) { oldValue, newValue in
            // Ensure built-in categories exist
            ensureBuiltInCategories()
            updateManagers()
        }
        .onAppear {
            // Load initial cards and add sample data if empty
            if flashcards.isEmpty {
                addSampleData()
            }
            // Clean up duplicate categories
            cleanupDuplicateCategories()
            // Ensure built-in categories exist
            ensureBuiltInCategories()
            // Migrate existing data if needed
            migrateExistingData()
            // Initialize all managers
            updateManagers()
        }
    }
    
    private func addSampleData() {
        // Ensure built-in categories exist first
        ensureBuiltInCategories()
        
        for (hangul, english, romanization, category) in SampleData.flashcards {
            let card = Flashcard(hangul: hangul, english: english, romanization: romanization, category: category)
            modelContext.insert(card)
        }
    }
    
    private func cleanupDuplicateCategories() {
        // Group categories by name
        let categoryGroups = Dictionary(grouping: categories, by: { $0.name })
        
        for (name, categoryList) in categoryGroups {
            if categoryList.count > 1 {
                // We have duplicates - keep the appropriate one
                let sortedCategories = categoryList.sorted(by: { $0.createdAt < $1.createdAt })
                let categoryToKeep: Category
                
                // For built-in categories, prefer the one marked as built-in
                if name == "Vowels" || name == "Consonants" || name == "Words" {
                    categoryToKeep = sortedCategories.first(where: { $0.isBuiltIn }) ?? sortedCategories.first!
                    categoryToKeep.isBuiltIn = true // Ensure it's marked as built-in
                } else {
                    // For custom categories, keep the oldest one
                    categoryToKeep = sortedCategories.first!
                }
                
                // Update all flashcards that reference the duplicate categories
                for duplicateCategory in sortedCategories where duplicateCategory.id != categoryToKeep.id {
                    // Find flashcards using this duplicate category
                    let flashcardsToUpdate = flashcards.filter { $0.category?.id == duplicateCategory.id }
                    for flashcard in flashcardsToUpdate {
                        flashcard.category = categoryToKeep
                    }
                    // Delete the duplicate category
                    modelContext.delete(duplicateCategory)
                }
            }
        }
        
        // Also handle categories with similar names (Vowel vs Vowels, Consonant vs Consonants)
        let nameMappings = [
            "Vowel": "Vowels",
            "Consonant": "Consonants", 
            "Word": "Words"
        ]
        
        for (singularName, pluralName) in nameMappings {
            if let singularCategory = categories.first(where: { $0.name == singularName }),
               let pluralCategory = categories.first(where: { $0.name == pluralName }) {
                // Move flashcards from singular to plural category
                let flashcardsToUpdate = flashcards.filter { $0.category?.id == singularCategory.id }
                for flashcard in flashcardsToUpdate {
                    flashcard.category = pluralCategory
                }
                // Delete the singular category
                modelContext.delete(singularCategory)
            } else if let singularCategory = categories.first(where: { $0.name == singularName }) {
                // No plural category exists, just delete the singular one if it's empty
                let flashcardsInCategory = flashcards.filter { $0.category?.id == singularCategory.id }
                if flashcardsInCategory.isEmpty {
                    modelContext.delete(singularCategory)
                }
            }
        }
    }
    
    private func ensureBuiltInCategories() {
        let builtInCategoryNames = ["Vowels", "Consonants", "Words"]
        
        for name in builtInCategoryNames {
            if !categories.contains(where: { $0.name == name }) {
                let category: Category
                switch name {
                case "Vowels": category = Category.vowels
                case "Consonants": category = Category.consonants
                case "Words": category = Category.words
                default: continue
                }
                modelContext.insert(category)
            }
        }
    }
    
    private func migrateExistingData() {
        // Migrate flashcards that have categoryString but no Category relationship
        for flashcard in flashcards {
            if flashcard.category == nil && !flashcard.categoryString.isEmpty {
                // Find or create the appropriate Category
                let categoryName = flashcard.categoryString
                if let existingCategory = categories.first(where: { $0.name == categoryName }) {
                    flashcard.category = existingCategory
                } else if categoryName != "All" && categoryName != "Uncategorized" {
                    // Create a new category for custom categories
                    let newCategory = Category(name: categoryName, isBuiltIn: false)
                    modelContext.insert(newCategory)
                    flashcard.category = newCategory
                }
            }
        }
    }
    
    private func updateManagers() {
        // Create managers for all categories
        for categoryName in availableCategories {
            if managers[categoryName] == nil {
                managers[categoryName] = FlashcardManager(categoryName: categoryName)
            }
            
            let filtered: [Flashcard]
            if categoryName == "All" {
                filtered = flashcards
            } else if let category = categories.first(where: { $0.name == categoryName }) {
                filtered = flashcards.filter { $0.category?.id == category.id }
            } else {
                // Fallback to string-based filtering for backward compatibility
                filtered = flashcards.filter { $0.categoryString == categoryName }
            }
            
            managers[categoryName]?.loadCards(filtered)
        }
    }
}

struct DataManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Flashcard.createdAt) private var flashcards: [Flashcard]
    @State private var statusMessage: String?
    @State private var statusIsError = false
    @State private var showingFilePicker = false
    @State private var showingFileExporter = false
    @State private var exportDocument = FlashcardsJSONDocument(data: Data())
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Data Management")
                    .font(.title)
                    .padding()
                
                Button(action: prepareExport) {
                    Label("Export Flashcards", systemImage: "square.and.arrow.up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                Button(action: { showingFilePicker = true }) {
                    Label("Import Flashcards", systemImage: "square.and.arrow.down")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                if let statusMessage {
                    Text(statusMessage)
                        .foregroundColor(statusIsError ? .red : .green)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                Spacer()
            }
            .padding()
            .navigationBarItems(trailing: Button("Done") { dismiss() })
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        importFromFile(url)
                    }
                case .failure(let error):
                    statusIsError = true
                    statusMessage = "Import failed: \(error.localizedDescription)"
                }
            }
            .fileExporter(
                isPresented: $showingFileExporter,
                document: exportDocument,
                contentType: .json,
                defaultFilename: exportFilename
            ) { result in
                switch result {
                case .success:
                    statusIsError = false
                    statusMessage = "Export completed successfully!"
                case .failure(let error):
                    statusIsError = true
                    statusMessage = "Export failed: \(error.localizedDescription)"
                }
            }
        }
    }

    private var exportFilename: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "hangul-flashcards-\(formatter.string(from: Date()))"
    }

    private func prepareExport() {
        guard let data = DataExportImport.exportFlashcards(flashcards) else {
            statusIsError = true
            statusMessage = "Export failed: Could not generate JSON file."
            return
        }

        exportDocument = FlashcardsJSONDocument(data: data)
        showingFileExporter = true
    }
    
    private func importFromFile(_ url: URL) {
        // Start accessing the security-scoped resource
        let didStartAccessing = url.startAccessingSecurityScopedResource()
        
        defer {
            // Always stop accessing when done
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        
        do {
            let data = try Data(contentsOf: url)
            if DataExportImport.importFlashcards(from: data, context: modelContext) {
                statusIsError = false
                statusMessage = "Import completed successfully!"
            } else {
                statusIsError = true
                statusMessage = "Import failed: Invalid file format"
            }
        } catch {
            statusIsError = true
            statusMessage = "Import failed: \(error.localizedDescription)"
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Flashcard.self, Category.self], inMemory: true)
}

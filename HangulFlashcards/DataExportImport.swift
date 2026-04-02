//
//  DataExportImport.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct DataExportImport {
    static func exportFlashcards(_ flashcards: [Flashcard]) -> Data? {
        let exportData = flashcards.map { flashcard in
            [
                "hangul": flashcard.hangul,
                "english": flashcard.english,
                "romanization": flashcard.romanization ?? "",
                "category": flashcard.categoryName,
                "createdAt": flashcard.createdAt.ISO8601Format()
            ]
        }
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted)
            return jsonData
        } catch {
            print("Failed to export flashcards: \(error)")
            return nil
        }
    }
    
    static func importFlashcards(from data: Data, context: ModelContext) -> Bool {
        do {
            let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]]
            
            for item in jsonArray ?? [] {
                guard let hangul = item["hangul"] as? String,
                      let english = item["english"] as? String else { continue }
                
                let romanization = item["romanization"] as? String
                let categoryName = item["category"] as? String ?? "Words"
                
                // Find or create category
                var category: Category?
                if categoryName != "All" {
                    category = try? context.fetch(FetchDescriptor<Category>(predicate: #Predicate { $0.name == categoryName })).first
                    
                    if category == nil {
                        // Create new category
                        let newCategory = Category(name: categoryName, isBuiltIn: false)
                        context.insert(newCategory)
                        category = newCategory
                    }
                }
                
                // Create flashcard
                let flashcard = Flashcard(hangul: hangul, english: english, romanization: romanization, category: category)
                context.insert(flashcard)
            }
            
            try context.save()
            return true
        } catch {
            print("Failed to import flashcards: \(error)")
            return false
        }
    }
}

struct FlashcardsJSONDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
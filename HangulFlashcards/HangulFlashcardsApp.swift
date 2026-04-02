//
//  HangulFlashcardsApp.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import SwiftData

@main
struct HangulFlashcardsApp: App {
    let sharedModelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            Flashcard.self,
            Category.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            sharedModelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            print("Failed to create ModelContainer: \(error)")
            
            // TEMPORARY FIX: Reset the database for development
            // This will delete all existing data, but allow the app to run
            print("Resetting database due to schema changes...")
            do {
                try FileManager.default.removeItem(at: modelConfiguration.url)
                print("Database reset complete. Creating fresh container.")
                sharedModelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
            } catch {
                print("Failed to reset database: \(error)")
                // Fallback to in-memory storage
                do {
                    let fallbackConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                    sharedModelContainer = try ModelContainer(for: schema, configurations: [fallbackConfig])
                } catch {
                    fatalError("Could not create ModelContainer: \(error)")
                }
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}

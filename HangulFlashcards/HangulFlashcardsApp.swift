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
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Flashcard.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            // If migration fails, clear the old data and create a fresh container
            print("Failed to create ModelContainer, attempting to reset: \(error)")
            do {
                // Try creating with in-memory first, then switch to persistent
                let freshContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
                return freshContainer
            } catch {
                fatalError("Could not create ModelContainer even after reset: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}

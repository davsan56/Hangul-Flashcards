//
//  ResultsView.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI

struct ResultsView: View {
    let manager: FlashcardManager
    let onPracticeIncorrect: () -> Void
    let onPracticeAll: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            // Trophy/Results Icon
            Image(systemName: manager.incorrectCount == 0 ? "trophy.fill" : "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(manager.incorrectCount == 0 ? .yellow : .green)
                .padding()
            
            Text("Session Complete!")
                .font(.largeTitle)
                .bold()
            
            // Statistics
            VStack(spacing: 15) {
                StatRow(label: "Total Cards", value: "\(manager.shuffledCards.count)")
                StatRow(label: "Correct", value: "\(manager.correctCount)", color: .green)
                StatRow(label: "Incorrect", value: "\(manager.incorrectCount)", color: .red)
                StatRow(label: "Accuracy", value: String(format: "%.0f%%", manager.accuracy), color: .blue)
            }
            .padding()
            .background(Color.white.opacity(0.2))
            .cornerRadius(15)
            .padding(.horizontal)
            
            Spacer()
            
            // Action buttons
            VStack(spacing: 15) {
                if manager.incorrectCount > 0 {
                    Button(action: onPracticeIncorrect) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Practice Incorrect (\(manager.incorrectCount))")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                
                Button(action: onPracticeAll) {
                    HStack {
                        Image(systemName: "shuffle")
                        Text("Practice All Again")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct StatRow: View {
    let label: String
    let value: String
    var color: Color = .primary
    
    var body: some View {
        HStack {
            Text(label)
                .font(.headline)
            Spacer()
            Text(value)
                .font(.title2)
                .bold()
                .foregroundColor(color)
        }
        .padding(.horizontal)
    }
}

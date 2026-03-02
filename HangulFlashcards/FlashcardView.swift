//
//  FlashcardView.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import SwiftUI
import AVFoundation

struct FlashcardView: View {
    let flashcard: Flashcard
    @State private var isFlipped = false
    @State private var rotation: Double = 0
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    var body: some View {
        VStack(spacing: 30) {
            // Card
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.blue.gradient)
                    .shadow(radius: 10)
                
                VStack(spacing: 20) {
                    if isFlipped {
                        VStack(spacing: 10) {
                            if let romanization = flashcard.romanization, !romanization.isEmpty {
                                Text(romanization)
                                    .font(.system(size: 40, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                                    .italic()
                            }
                            Text(flashcard.english)
                                .font(.system(size: 60, weight: .bold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                    } else {
                        Text(flashcard.hangul)
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                }
                .scaleEffect(x: isFlipped ? -1 : 1, y: 1)
            }
            .frame(height: 400)
            .rotation3DEffect(
                .degrees(rotation),
                axis: (x: 0, y: 1, z: 0)
            )
            .onTapGesture {
                flipCard()
            }
            
            // Controls
            HStack(spacing: 20) {
                // Flip button
                Button(action: flipCard) {
                    Label("Flip", systemImage: "arrow.2.squarepath")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                // Speak button
                Button(action: speakAnswer) {
                    Label("Speak", systemImage: "speaker.wave.2.fill")
                        .font(.headline)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
        }
        .padding()
    }
    
    private func flipCard() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            rotation += 180
        }
        
        // Delay the text change to sync with the middle of the flip
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isFlipped.toggle()
        }
    }
    
    private func speakAnswer() {
        let utterance = AVSpeechUtterance(string: flashcard.hangul)
        utterance.voice = AVSpeechSynthesisVoice(language: "ko-KR")
        utterance.rate = 0.4
        
        speechSynthesizer.speak(utterance)
    }
}

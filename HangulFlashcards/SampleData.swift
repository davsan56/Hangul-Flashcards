//
//  SampleData.swift
//  HangulFlashcards
//
//  Created by David San Antonio on 2/24/26.
//

import Foundation

struct SampleData {
    static let flashcards: [(hangul: String, english: String, romanization: String?, category: FlashcardCategory)] = [
        // Basic Vowels (모음)
        ("ㅏ", "a", nil, .vowel),
        ("ㅑ", "ya", nil, .vowel),
        ("ㅓ", "eo", nil, .vowel),
        ("ㅕ", "yeo", nil, .vowel),
        ("ㅗ", "o", nil, .vowel),
        ("ㅛ", "yo", nil, .vowel),
        ("ㅜ", "u", nil, .vowel),
        ("ㅠ", "yu", nil, .vowel),
        ("ㅡ", "eu", nil, .vowel),
        ("ㅣ", "i", nil, .vowel),
        ("ㅐ", "ae", nil, .vowel),
        ("ㅒ", "yae", nil, .vowel),
        ("ㅔ", "e", nil, .vowel),
        ("ㅖ", "ye", nil, .vowel),
        ("ㅘ", "wa", nil, .vowel),
        ("ㅙ", "wae", nil, .vowel),
        ("ㅚ", "oe", nil, .vowel),
        ("ㅝ", "wo", nil, .vowel),
        ("ㅞ", "we", nil, .vowel),
        ("ㅟ", "wi", nil, .vowel),
        ("ㅢ", "ui", nil, .vowel),
        
        // Basic Consonants (자음)
        ("ㄱ", "g/k", nil, .consonant),
        ("ㄴ", "n", nil, .consonant),
        ("ㄷ", "d/t", nil, .consonant),
        ("ㄹ", "r/l", nil, .consonant),
        ("ㅁ", "m", nil, .consonant),
        ("ㅂ", "b/p", nil, .consonant),
        ("ㅅ", "s", nil, .consonant),
        ("ㅇ", "ng/silent", nil, .consonant),
        ("ㅈ", "j", nil, .consonant),
        ("ㅊ", "ch", nil, .consonant),
        ("ㅋ", "k", nil, .consonant),
        ("ㅌ", "t", nil, .consonant),
        ("ㅍ", "p", nil, .consonant),
        ("ㅎ", "h", nil, .consonant),
        
        // Double Consonants (쌍자음)
        ("ㄲ", "kk", nil, .consonant),
        ("ㄸ", "tt", nil, .consonant),
        ("ㅃ", "pp", nil, .consonant),
        ("ㅆ", "ss", nil, .consonant),
        ("ㅉ", "jj", nil, .consonant),
        
        // Common Words
        ("안녕하세요", "Hello", "annyeonghaseyo", .word),
        ("감사합니다", "Thank you", "gamsahamnida", .word),
        ("주세요", "Please", "juseyo", .word),
        ("물", "Water", "mul", .word),
        ("빵", "Bread", "bbang", .word),
        ("차", "Tea", "cha", .word),
        ("커피", "Coffee", "keopi", .word),
        ("케이크", "Cake", "keikeu", .word),
        ("빙수", "Bingsu", "bingsu", .word),
        ("샌드위치", "Sandwich", "saendeuwichi", .word)
    ]
}

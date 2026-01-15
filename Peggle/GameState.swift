//
//  GameState.swift
//  Peggle
//
//  Created by Jacob Kappler on 1/10/26.
//

import Foundation
import SwiftUI

@MainActor
class GameState: ObservableObject {
    @Published var score: Int = 0
    @Published var level: String = "Regular"
    @Published var highScore: Int = 0
    @Published var gameOver: Bool = false
    @Published var playerName: String = ""
    func endGame() {
        gameOver = true
    }
    
    func startGame() {
        score = 0
        gameOver = false
    }
}

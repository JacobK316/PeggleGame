//
//  ContentView.swift
//  Peggle
//
//  Created by Jacob Kappler on 1/10/26.
//

import SpriteKit
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) var modelContext
    @StateObject private var gameState = GameState()
    let levels = ["Regular", "Few Balls", "Many Balls", "Little Bounce"]
    
    @Query(sort: \Player.score, order: .reverse) var players: [Player]
    var body: some View {
        NavigationStack {
            Form {
                VStack {
                    NavigationLink("Play") {
                        GameView(gameState: gameState)
                    }
                    .clipShape(.capsule)
                    .background(.green)
                    .foregroundStyle(.white)
                    .padding()
                }
                
                ForEach(players) { player in
                    HStack {
                        Text(player.name)
                        Spacer()
                        Text("\(player.score)")
                    }
                }
                
                VStack {
                    Picker("Choose a level", selection: $gameState.level) {
                        ForEach(levels, id: \.self) { level in
                            Text(level)
                        }
                    }
                }
                
                VStack {
                    Text("High Score: \(gameState.highScore)")
                }
            }
            .onChange(of: gameState.gameOver, saveData)
        }
    }
    
    func saveData() {
        let player = Player(name: "Wow", score: gameState.score)
        modelContext.insert(player)
    }
}

#Preview {
    ContentView()
}

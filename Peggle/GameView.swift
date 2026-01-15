//
//  GameView.swift
//  Peggle
//
//  Created by Jacob Kappler on 1/10/26.
//

import SpriteKit
import SwiftUI

struct GameView: View {
    @ObservedObject var gameState: GameState
    
    var scene: SKScene {
        let scene = GameScene(size: CGSize(width: 1024, height: 768), gameState: gameState)
        return scene
    }
    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()
        }
    }
}

#Preview {
    GameView(gameState: GameState())
}

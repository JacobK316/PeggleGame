//
//  Player.swift
//  Peggle
//
//  Created by Jacob Kappler on 1/10/26.
//

import Foundation
import SwiftData

@Model
class Player: Identifiable {
    var id = UUID()
    var name: String
    var score: Int
    
    init(name: String, score: Int) {
        self.name = name
        self.score = score
    }
}

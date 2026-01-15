//
//  PeggleApp.swift
//  Peggle
//
//  Created by Jacob Kappler on 1/10/26.
//

import SwiftData
import SwiftUI

@main
struct PeggleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Player.self)
    }
}

//
//  FrisbooApp.swift
//  Frisboo
//

import SwiftUI

@main
struct FrisbeeApp: App {

    @StateObject var bleManager = BLEManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(bleManager)
                .environmentObject(GameManager(bleManager: bleManager))
        }
    }
}

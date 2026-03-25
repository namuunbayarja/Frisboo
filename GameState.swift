import Foundation
import Combine
import SwiftUI

enum GameState {
    case startScreen
    case playing
    case gameOver
}

class GameManager: ObservableObject {

    @Published var state: GameState = .startScreen
    @Published var timer: Float = 30
    @Published var enemyHP: Float = 100
    @Published var score: Float = 0

    var bleManager: BLEManager

    private let gameDuration: Float = 30
    private let damagePerThrow: Float = 10

    private var lastSuccessfulThrows: Float = 0

    init(bleManager: BLEManager) {
        self.bleManager = bleManager
    }

    func startGame() {
        timer = gameDuration
        enemyHP = 100
        score = 0
        lastSuccessfulThrows = bleManager.successfulThrows
        state = .playing
    }

    func updateGame() {
        guard state == .playing else { return }

        // Timer runterzählen
        if timer > 0 {
            timer -= 0.1
        } else {
            timer = 0
            state = .gameOver
        }

        // Neue erfolgreiche Würfe berechnen
        let newThrows = bleManager.successfulThrows - lastSuccessfulThrows

        if newThrows > 0 {
            // Enemy Schaden
            enemyHP -= damagePerThrow * newThrows
            if enemyHP < 0 { enemyHP = 0 }

            // Score addieren
            score += bleManager.score

            // letzte erfolgreiche Würfe merken
            lastSuccessfulThrows = bleManager.successfulThrows
        }

        // Game Over, wenn Enemy besiegt
        if enemyHP <= 0 {
            enemyHP = 0
            state = .gameOver
        }
    }

    func resetGame() {
        startGame()
    }
}

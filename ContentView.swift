import SwiftUI
import Combine

struct ContentView: View {

    @EnvironmentObject var bleManager: BLEManager
    @EnvironmentObject var gameManager: GameManager

    var body: some View {

        VStack(spacing: 20) {

            Text("Smart Frisbee Stats")
                .font(.largeTitle)
                .bold()

            Text("Flight Time: \(bleManager.flightTime, specifier: "%.2f") s")

            Text("Spin: \(bleManager.spin, specifier: "%.2f") °/s")

            Text("Score: \(bleManager.score, specifier: "%.2f")")

            Text("Highscore: \(bleManager.maxScore, specifier: "%.2f")")

            Text("Total Throws: \(bleManager.totalThrows, specifier: "%.0f")")

            Text("Successful Throws: \(bleManager.successfulThrows, specifier: "%.0f")")

            Text("Misses: \(bleManager.misses, specifier: "%.0f")")

        }
        .padding()
    }
}

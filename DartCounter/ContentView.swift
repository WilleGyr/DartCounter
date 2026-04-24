import SwiftUI

struct ContentView: View {
    @StateObject private var game = GameState()
    @State private var isGameStarted = false

    var body: some View {
        ZStack {
            if !isGameStarted {
                SetupView { names, type in
                    game.startGame(names: names, type: type)
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isGameStarted = true
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity,
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            } else if let winner = game.winner {
                WinnerView(
                    winner: winner,
                    gameType: game.gameType,
                    onPlayAgain: { game.restartGame() },
                    onNewGame: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isGameStarted = false
                        }
                    }
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .opacity
                ))
            } else {
                GameView(game: game) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isGameStarted = false
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isGameStarted)
        .animation(.easeInOut(duration: 0.3), value: game.winnerIndex)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}

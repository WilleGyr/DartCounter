import SwiftUI

struct WinnerView: View {
    let winner: PlayerState
    let gameType: GameType
    let onPlayAgain: () -> Void
    let onNewGame: () -> Void

    private var roundsPlayed: Int { winner.rounds.count }
    private var totalDarts: Int { winner.totalDarts }
    private var avgPerRound: Int {
        roundsPlayed > 0 ? gameType.rawValue / roundsPlayed : 0
    }

    var body: some View {
        ZStack {
            Color.dartBg.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 28) {
                    ZStack {
                        Circle()
                            .fill(Color.dartAccent.opacity(0.08))
                            .frame(width: 130, height: 130)
                        Circle()
                            .stroke(Color.dartAccent.opacity(0.18), lineWidth: 1.5)
                            .frame(width: 130, height: 130)
                        Text("🎯")
                            .font(.system(size: 68))
                    }

                    VStack(spacing: 8) {
                        Text("W I N N E R")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.dartAccent)
                            .tracking(5)

                        Text(winner.name)
                            .font(.system(size: 46, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }

                    HStack(spacing: 12) {
                        StatBadge(value: "\(roundsPlayed)", label: "Rounds")
                        StatBadge(value: "\(totalDarts)", label: "Darts")
                        StatBadge(value: "~\(avgPerRound)", label: "Avg/Round")
                    }
                }

                Spacer()

                VStack(spacing: 10) {
                    Button(action: onPlayAgain) {
                        Text("Play Again")
                            .font(.system(size: 19, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(Color.dartAccent)
                            .foregroundStyle(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)

                    Button(action: onNewGame) {
                        Text("New Game")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.dartSurface)
                            .foregroundStyle(.white.opacity(0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

struct StatBadge: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.38))
        }
        .frame(minWidth: 72)
        .padding(.vertical, 14)
        .padding(.horizontal, 14)
        .background(Color.dartSurface)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    var player = PlayerState(name: "William", startScore: 501)
    player.rounds = [[DartThrow(multiplier: .triple, segment: 20)]]
    return WinnerView(winner: player, gameType: .x501) {} onNewGame: {}
}

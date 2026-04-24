import SwiftUI

struct GameView: View {
    @ObservedObject var game: GameState
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Color.dartBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .semibold))
                            Text("New Game")
                                .font(.system(size: 14))
                        }
                        .foregroundStyle(.white.opacity(0.4))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(game.gameType.label)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.25))
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 12)

                // Player scores
                HStack(spacing: 8) {
                    ForEach(Array(game.players.enumerated()), id: \.element.id) { index, player in
                        PlayerScoreCard(
                            player: player,
                            color: .playerColors[index % 4],
                            isCurrent: index == game.currentPlayerIndex
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)

                Divider()
                    .background(Color.white.opacity(0.06))

                // Current turn
                CurrentTurnView(game: game)

                Spacer(minLength: 4)

                // Keyboard
                DartKeyboard(isDisabled: game.isBusted || game.currentDarts.count >= 3) { dart in
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                        game.throwDart(dart)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 10)
            }

            if game.isBusted {
                BustOverlay()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: game.isBusted)
    }
}

// MARK: - Player Score Card

struct PlayerScoreCard: View {
    let player: PlayerState
    let color: Color
    let isCurrent: Bool

    var body: some View {
        VStack(spacing: 3) {
            Text(player.name)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isCurrent ? color : .white.opacity(0.35))
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text("\(player.score)")
                .font(.system(size: isCurrent ? 36 : 28, weight: .black, design: .rounded))
                .foregroundStyle(isCurrent ? .white : .white.opacity(0.3))
                .contentTransition(.numericText(countsDown: true))
                .animation(.spring(response: 0.35), value: player.score)

            Group {
                if let last = player.lastRoundScore {
                    Text("-\(last)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.22))
                } else {
                    Color.clear.frame(height: 14)
                }
            }
            .frame(height: 14)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isCurrent ? Color.dartSurface : Color.black.opacity(0.18))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isCurrent ? color.opacity(0.55) : Color.clear, lineWidth: 1.5)
        )
        .animation(.spring(response: 0.3), value: isCurrent)
    }
}

// MARK: - Current Turn

struct CurrentTurnView: View {
    @ObservedObject var game: GameState

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(game.currentPlayer?.name ?? "")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()

                if game.turnScore > 0 {
                    Text("+\(game.turnScore)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.dartAccent)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.2), value: game.turnScore)
                }
            }
            .padding(.horizontal, 20)

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { i in
                    DartSlot(
                        dart: i < game.currentDarts.count ? game.currentDarts[i] : nil,
                        isBusted: game.isBusted
                    )
                }
            }
            .padding(.horizontal, 20)

            HStack(spacing: 8) {
                Button {
                    withAnimation(.spring(response: 0.2)) {
                        game.undoLastDart()
                    }
                } label: {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white.opacity(0.65))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.dartSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(game.currentDarts.isEmpty || game.isBusted)
                .opacity(game.currentDarts.isEmpty || game.isBusted ? 0.35 : 1)

                Button {
                    withAnimation(.spring(response: 0.2)) {
                        game.endTurnEarly()
                    }
                } label: {
                    Label("Next Player", systemImage: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.dartAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(game.currentDarts.isEmpty || game.isBusted)
                .opacity(game.currentDarts.isEmpty || game.isBusted ? 0.35 : 1)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
    }
}

// MARK: - Dart Slot

struct DartSlot: View {
    let dart: DartThrow?
    let isBusted: Bool

    var body: some View {
        VStack(spacing: 3) {
            if let dart = dart {
                Text(dart.displayLabel)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(isBusted ? Color.dartBust : .white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))

                Text("\(dart.value)")
                    .font(.system(size: 11))
                    .foregroundStyle(isBusted ? Color.dartBust.opacity(0.6) : .white.opacity(0.4))
            } else {
                Image(systemName: "circle.dotted")
                    .font(.system(size: 18))
                    .foregroundStyle(.white.opacity(0.12))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(dart != nil ? Color.dartSurface : Color.dartSurface.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isBusted && dart != nil ? Color.dartBust.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: dart?.id)
    }
}

// MARK: - Bust Overlay

struct BustOverlay: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            Text("BUST!")
                .font(.system(size: 78, weight: .black, design: .rounded))
                .foregroundStyle(Color.dartBust)
                .shadow(color: Color.dartBust.opacity(0.55), radius: 28, x: 0, y: 0)
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

#Preview {
    let game = GameState()
    game.startGame(names: ["William", "Alice"], type: .x501)
    return GameView(game: game) {}
}

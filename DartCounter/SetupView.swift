import SwiftUI

struct SetupView: View {
    let onStart: ([String], GameType) -> Void

    @State private var playerCount = 2
    @State private var playerNames = ["Player 1", "Player 2", "Player 3", "Player 4"]
    @State private var gameType: GameType = .x501
    @FocusState private var focusedField: Int?

    var body: some View {
        ZStack {
            Color.dartBg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 8) {
                        Text("🎯")
                            .font(.system(size: 64))
                        Text("DartCounter")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 56)

                    sectionGroup("GAME TYPE") {
                        HStack(spacing: 10) {
                            ForEach(GameType.allCases, id: \.self) { type in
                                SelectableButton(
                                    label: type.label,
                                    isSelected: gameType == type
                                ) { gameType = type }
                            }
                        }
                    }

                    sectionGroup("PLAYERS") {
                        HStack(spacing: 10) {
                            ForEach(1...4, id: \.self) { count in
                                SelectableButton(
                                    label: "\(count)",
                                    isSelected: playerCount == count
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        playerCount = count
                                    }
                                }
                            }
                        }
                    }

                    sectionGroup("NAMES") {
                        VStack(spacing: 8) {
                            ForEach(0..<playerCount, id: \.self) { index in
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.playerColors[index].opacity(0.15))
                                            .frame(width: 36, height: 36)
                                        Circle()
                                            .stroke(Color.playerColors[index], lineWidth: 2)
                                            .frame(width: 36, height: 36)
                                        Text("\(index + 1)")
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundStyle(Color.playerColors[index])
                                    }

                                    TextField("Player \(index + 1)", text: $playerNames[index])
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundStyle(.white)
                                        .focused($focusedField, equals: index)
                                        .submitLabel(index < playerCount - 1 ? .next : .done)
                                        .onSubmit {
                                            focusedField = index < playerCount - 1 ? index + 1 : nil
                                        }
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 54)
                                .background(Color.dartSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(
                                            focusedField == index
                                                ? Color.playerColors[index]
                                                : Color.clear,
                                            lineWidth: 1.5
                                        )
                                )
                            }
                        }
                    }

                    Button(action: startGame) {
                        Text("Start Game")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(Color.dartAccent)
                            .foregroundStyle(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 48)
                }
            }
            .onTapGesture { focusedField = nil }
        }
    }

    @ViewBuilder
    private func sectionGroup<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(0.35))
                .tracking(2.5)
                .padding(.horizontal, 20)
            content()
                .padding(.horizontal, 20)
        }
    }

    private func startGame() {
        let names = (0..<playerCount).map { i -> String in
            let name = playerNames[i].trimmingCharacters(in: .whitespaces)
            return name.isEmpty ? "Player \(i + 1)" : name
        }
        onStart(names, gameType)
    }
}

struct SelectableButton: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(isSelected ? Color.dartAccent : Color.dartSurface)
                .foregroundStyle(isSelected ? .black : .white.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SetupView { _, _ in }
}

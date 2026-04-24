import Foundation
import SwiftUI

enum GameType: Int, CaseIterable {
    case x301 = 301
    case x501 = 501
    var label: String { "\(rawValue)" }
}

enum Multiplier: Int, CaseIterable {
    case single = 1
    case double = 2
    case triple = 3

    var shortLabel: String {
        switch self {
        case .single: return "S"
        case .double: return "D"
        case .triple: return "T"
        }
    }

    var fullLabel: String {
        switch self {
        case .single: return "Single"
        case .double: return "Double"
        case .triple: return "Triple"
        }
    }
}

struct DartThrow: Identifiable {
    let id = UUID()
    let multiplier: Multiplier
    let segment: Int // 0=miss, 1-20, 25=bull, 50=bullseye

    var value: Int {
        switch segment {
        case 0: return 0
        case 25, 50: return segment
        default: return multiplier.rawValue * segment
        }
    }

    var displayLabel: String {
        switch segment {
        case 0: return "Miss"
        case 25: return "Bull"
        case 50: return "Bull's Eye"
        default:
            if multiplier == .single { return "\(segment)" }
            return "\(multiplier.shortLabel)\(segment)"
        }
    }
}

struct PlayerState: Identifiable {
    let id: UUID
    let name: String
    var score: Int
    var rounds: [[DartThrow]]

    init(name: String, startScore: Int) {
        self.id = UUID()
        self.name = name
        self.score = startScore
        self.rounds = []
    }

    var lastRoundScore: Int? {
        rounds.last.map { $0.reduce(0) { $0 + $1.value } }
    }

    var totalDarts: Int {
        rounds.reduce(0) { $0 + $1.count }
    }
}

class GameState: ObservableObject {
    @Published var players: [PlayerState] = []
    @Published var currentPlayerIndex: Int = 0
    @Published var currentDarts: [DartThrow] = []
    @Published var isBusted: Bool = false
    @Published var winnerIndex: Int? = nil

    private(set) var gameType: GameType = .x501

    var currentPlayer: PlayerState? {
        players.indices.contains(currentPlayerIndex) ? players[currentPlayerIndex] : nil
    }

    var winner: PlayerState? {
        guard let idx = winnerIndex, players.indices.contains(idx) else { return nil }
        return players[idx]
    }

    var isGameOver: Bool { winnerIndex != nil }

    var turnScore: Int { currentDarts.reduce(0) { $0 + $1.value } }

    func startGame(names: [String], type: GameType) {
        gameType = type
        players = names.map { PlayerState(name: $0, startScore: type.rawValue) }
        currentPlayerIndex = 0
        currentDarts = []
        isBusted = false
        winnerIndex = nil
    }

    func throwDart(_ dart: DartThrow) {
        guard !isGameOver, !isBusted else { return }
        guard currentDarts.count < 3 else { return }
        guard players.indices.contains(currentPlayerIndex) else { return }

        let remaining = players[currentPlayerIndex].score - turnScore - dart.value

        currentDarts.append(dart)

        if remaining == 0 {
            players[currentPlayerIndex].score = 0
            players[currentPlayerIndex].rounds.append(currentDarts)
            winnerIndex = currentPlayerIndex
            currentDarts = []
            return
        }

        if remaining < 0 {
            isBusted = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
                guard let self, self.isBusted else { return }
                self.advanceTurn(busted: true)
            }
            return
        }

        if currentDarts.count == 3 {
            advanceTurn(busted: false)
        }
    }

    func undoLastDart() {
        guard !currentDarts.isEmpty, !isBusted else { return }
        currentDarts.removeLast()
    }

    func endTurnEarly() {
        guard !isGameOver, !isBusted, !currentDarts.isEmpty else { return }
        advanceTurn(busted: false)
    }

    private func advanceTurn(busted: Bool) {
        guard players.indices.contains(currentPlayerIndex) else { return }
        if !busted {
            players[currentPlayerIndex].score -= turnScore
        }
        players[currentPlayerIndex].rounds.append(currentDarts)
        currentDarts = []
        isBusted = false
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
    }

    func restartGame() {
        let names = players.map { $0.name }
        startGame(names: names, type: gameType)
    }
}

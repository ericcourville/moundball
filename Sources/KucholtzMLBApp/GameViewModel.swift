import Foundation
import Combine

final class GameViewModel: ObservableObject {
    @Published var players: [String] = ["Greg", "Player 2", "Player 3"]
    @Published var newPlayerName: String = ""
    @Published var ante: Double = 1
    @Published var pot: Double = 3
    @Published var currentIndex: Int = 0
    @Published var inning: Int = 1
    @Published var half: String = "Top"
    @Published var gameNumber: Int = 1
    @Published var history: [HistoryEntry] = [
        HistoryEntry(label: "Game started", amount: 3, winner: nil, detail: "$1 ante x 3 players")
    ]
    @Published var seasonStats: [String: SeasonStat] = [
        "Greg": SeasonStat(games: 1, wins: 0, winnings: 0),
        "Player 2": SeasonStat(games: 1, wins: 0, winnings: 0),
        "Player 3": SeasonStat(games: 1, wins: 0, winnings: 0),
    ]

    var currentPlayer: String {
        players.indices.contains(currentIndex) ? players[currentIndex] : "No player"
    }

    var gameWinnings: [String: Double] {
        var totals = Dictionary(uniqueKeysWithValues: players.map { ($0, 0.0) })
        for h in history {
            if let w = h.winner, totals[w] != nil {
                totals[w]! += h.amount
            }
        }
        return totals
    }

    var leaderboard: [(name: String, stats: SeasonStat)] {
        seasonStats.map { ($0.key, $0.value) }
            .sorted {
                if $0.stats.winnings != $1.stats.winnings { return $0.stats.winnings > $1.stats.winnings }
                if $0.stats.wins != $1.stats.wins { return $0.stats.wins > $1.stats.wins }
                return $0.name < $1.name
            }
    }

    private func ensurePlayerInSeason(_ name: String) {
        if seasonStats[name] == nil {
            seasonStats[name] = SeasonStat(games: 1, wins: 0, winnings: 0)
        }
    }

    func addPlayer() {
        let name = newPlayerName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        players.append(name)
        pot += ante
        ensurePlayerInSeason(name)
        history.insert(
            HistoryEntry(
                label: "\(name) joined",
                amount: ante,
                winner: nil,
                detail: "Added \(fmt(ante)) to pot"
            ), at: 0)
        newPlayerName = ""
    }

    func removePlayer(at idx: Int) {
        guard players.count > 1, players.indices.contains(idx) else { return }
        let removed = players[idx]
        players.remove(at: idx)
        currentIndex = min(currentIndex, players.count - 1)
        history.insert(
            HistoryEntry(
                label: "\(removed) removed",
                amount: 0,
                winner: nil,
                detail: "Player removed from current game only"
            ), at: 0)
    }

    private func advanceHalfInning() {
        if half == "Top" {
            half = "Bottom"
        } else {
            half = "Top"
            inning += 1
        }
    }

    func noWinner() {
        guard !players.isEmpty else { return }
        let addAmount = Double(players.count) * ante
        pot += addAmount
        history.insert(
            HistoryEntry(
                label: "\(half) \(inning): Off the mound",
                amount: addAmount,
                winner: nil,
                detail: "No winner. Added \(fmt(addAmount)) to pot."
            ), at: 0)
        currentIndex = (currentIndex + 1) % players.count
        advanceHalfInning()
    }

    func winnerAction() {
        guard !players.isEmpty else { return }
        let won = pot
        let current = currentPlayer

        history.insert(
            HistoryEntry(
                label: "\(half) \(inning): On the mound",
                amount: won,
                winner: current,
                detail: "\(current) won the pot."
            ), at: 0)

        var stat = seasonStats[current] ?? SeasonStat(games: 1, wins: 0, winnings: 0)
        stat.wins += 1
        stat.winnings += won
        seasonStats[current] = stat

        pot = Double(players.count) * ante
        currentIndex = (currentIndex + 1) % players.count
        advanceHalfInning()
    }

    func resetCurrentGame() {
        let startingPot = Double(players.count) * ante
        pot = startingPot
        currentIndex = 0
        inning = 1
        half = "Top"
        history = [
            HistoryEntry(
                label: "Game reset",
                amount: startingPot,
                winner: nil,
                detail: "\(fmt(ante)) ante x \(players.count) players"
            )
        ]
    }

    func startNewGame() {
        let startingPot = Double(players.count) * ante
        gameNumber += 1
        pot = startingPot
        currentIndex = 0
        inning = 1
        half = "Top"
        for p in players {
            var stat = seasonStats[p] ?? SeasonStat(games: 0, wins: 0, winnings: 0)
            stat.games += 1
            seasonStats[p] = stat
        }
        history = [
            HistoryEntry(
                label: "Game \(gameNumber) started",
                amount: startingPot,
                winner: nil,
                detail: "Season leaderboard preserved. Starting pot is \(fmt(startingPot))."
            )
        ]
    }

    func resetSeason() {
        var fresh: [String: SeasonStat] = [:]
        for p in players {
            fresh[p] = SeasonStat(games: 1, wins: 0, winnings: 0)
        }
        seasonStats = fresh
        gameNumber = 1
        resetCurrentGame()
    }

    func fmt(_ value: Double) -> String {
        String(format: "%.2f", value)
    }
}

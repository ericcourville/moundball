import Foundation

struct HistoryEntry: Identifiable {
    let id = UUID()
    let label: String
    let amount: Double
    let winner: String?
    let detail: String
}

struct SeasonStat {
    var games: Int
    var wins: Int
    var winnings: Double
}

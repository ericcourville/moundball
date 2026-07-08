import SwiftUI

extension Color {
    static let appBackground = Color(red: 0.02, green: 0.04, blue: 0.09) // slate-950
    static let cardBackground = Color(red: 0.06, green: 0.09, blue: 0.16) // slate-900
    static let cardBorder = Color(red: 0.12, green: 0.16, blue: 0.22) // slate-800
    static let innerBackground = Color(red: 0.02, green: 0.04, blue: 0.09) // slate-950
    static let potGreenStart = Color(red: 0.02, green: 0.59, blue: 0.41) // emerald-600
    static let potGreenEnd = Color(red: 0.02, green: 0.31, blue: 0.16) // green-800
}

struct ContentView: View {
    @StateObject private var vm = GameViewModel()

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    header
                    potCard
                    actionButtons
                    setupCard
                    turnOrderCard
                    leaderboardCard
                    historyCard
                    bottomButtons
                }
                .padding(16)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Kucholtz MLB App")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("Ballpark pot tracker")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                badge("\(vm.half) \(vm.inning)", color: .green)
                badge("Game \(vm.gameNumber)", color: .blue)
            }
        }
    }

    private func badge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption.bold())
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Capsule().fill(color))
    }

    // MARK: - Pot card

    private var potCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current pot")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.85))
                    HStack(spacing: 2) {
                        Image(systemName: "dollarsign")
                            .font(.system(size: 26, weight: .heavy))
                        Text(vm.fmt(vm.pot))
                            .font(.system(size: 42, weight: .black))
                    }
                    .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(.white.opacity(0.15))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Who is up?")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.yellow)
                        Text(vm.currentPlayer)
                            .font(.title3.bold())
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.2)))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: [.potGreenStart, .potGreenEnd], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
    }

    // MARK: - Action buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: vm.winnerAction) {
                Text("On Mound\nWinner")
                    .multilineTextAlignment(.center)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, minHeight: 64)
            }
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.yellow))

            Button(action: vm.noWinner) {
                Text("Off Mound\nNo Winner")
                    .multilineTextAlignment(.center)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 64)
            }
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.cardBorder))
        }
    }

    // MARK: - Setup card (ante / players / add player)

    private var setupCard: some View {
        cardContainer {
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Ante per player")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        TextField("", value: $vm.ante, format: .number)
                            .keyboardType(.decimalPad)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.innerBackground))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Players")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        HStack(spacing: 6) {
                            Image(systemName: "person.2.fill")
                                .foregroundColor(.white.opacity(0.6))
                            Text("\(vm.players.count)")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.innerBackground))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Add player")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    HStack(spacing: 8) {
                        TextField("Name", text: $vm.newPlayerName)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.innerBackground))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder))
                            .foregroundColor(.white)
                        Button(action: vm.addPlayer) {
                            Image(systemName: "plus")
                                .foregroundColor(.white)
                                .padding(10)
                        }
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.blue))
                    }
                }
            }
        }
    }

    // MARK: - Turn order card

    private var turnOrderCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader(icon: "person.3.fill", iconColor: .blue, title: "Turn order & game winnings")
                VStack(spacing: 8) {
                    ForEach(Array(vm.players.enumerated()), id: \.offset) { idx, p in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text((idx == vm.currentIndex ? "▶ " : "") + p)
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                Text("This game: $\(vm.fmt(vm.gameWinnings[p] ?? 0))")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            Spacer()
                            Button {
                                vm.removePlayer(at: idx)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(idx == vm.currentIndex ? Color.green.opacity(0.2) : Color.innerBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(idx == vm.currentIndex ? Color.green.opacity(0.4) : Color.clear)
                        )
                    }
                }
            }
        }
    }

    // MARK: - Leaderboard card

    private var leaderboardCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    sectionHeader(icon: "medal.fill", iconColor: .yellow, title: "Season leaderboard")
                    Spacer()
                    Text("All games")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.cardBorder))
                }
                VStack(spacing: 8) {
                    ForEach(Array(vm.leaderboard.enumerated()), id: \.element.name) { idx, row in
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(rankColor(idx))
                                    .frame(width: 32, height: 32)
                                Text("\(idx + 1)")
                                    .font(.subheadline.bold())
                                    .foregroundColor(idx < 2 ? .black : .white)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(row.name)
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                Text("\(row.stats.wins) wins · \(row.stats.games) games")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("$\(vm.fmt(row.stats.winnings))")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.green)
                                Text("season")
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.4))
                            }
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.innerBackground))
                    }
                }
            }
        }
    }

    private func rankColor(_ idx: Int) -> Color {
        switch idx {
        case 0: return .yellow
        case 1: return Color(red: 0.75, green: 0.75, blue: 0.75)
        case 2: return Color(red: 0.6, green: 0.4, blue: 0.2)
        default: return .cardBorder
        }
    }

    // MARK: - History card

    private var historyCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader(icon: "clock.arrow.circlepath", iconColor: .purple, title: "Recent activity")
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(vm.history) { h in
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(h.label)
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                    Spacer()
                                    if h.winner != nil {
                                        Text("$\(vm.fmt(h.amount))")
                                            .font(.caption.bold())
                                            .foregroundColor(.black)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(Color.yellow))
                                    }
                                }
                                Text(h.detail)
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.innerBackground))
                        }
                    }
                }
                .frame(maxHeight: 200)
            }
        }
    }

    // MARK: - Bottom buttons

    private var bottomButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button(action: vm.startNewGame) {
                    Label("New game", systemImage: "calendar")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .background(RoundedRectangle(cornerRadius: 18).fill(Color.blue))

                Button(action: vm.resetCurrentGame) {
                    Label("Reset game", systemImage: "arrow.clockwise")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .background(RoundedRectangle(cornerRadius: 18).fill(Color.cardBackground))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.cardBorder))
            }

            Button(action: vm.resetSeason) {
                Label("Reset season leaderboard", systemImage: "tray.and.arrow.down")
                    .font(.subheadline.bold())
                    .foregroundColor(Color(red: 1, green: 0.85, blue: 0.85))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .background(RoundedRectangle(cornerRadius: 18).fill(Color(red: 0.25, green: 0.03, blue: 0.03)))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(red: 0.4, green: 0.05, blue: 0.05)))
        }
    }

    // MARK: - Shared helpers

    private func sectionHeader(icon: String, iconColor: Color, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
        }
    }

    private func cardContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color.cardBackground))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.cardBorder))
    }
}

#Preview {
    ContentView()
}

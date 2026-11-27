import SwiftUI
import UIKit

struct PuzzleView: View {
    @StateObject private var game: PuzzleGame
    @StateObject private var countdownTimer = CountdownTimer(300)
    @State private var showGuide = false
    @State private var isVisible = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let columns: Int
    let timed: Bool

    init(columns: Int, timed: Bool) {
        self.columns = columns
        self.timed = timed
        _game = StateObject(wrappedValue: PuzzleGame(columns: columns, timed: timed))
    }

    private var expired: Bool { timed && countdownTimer.isComplete }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                stats
                board
                    .aspectRatio(1, contentMode: .fit)
                if game.hasWon {
                    Label("Puzzle solved!", systemImage: "checkmark.seal.fill")
                        .font(.title2.bold())
                        .foregroundStyle(PuzzlePalette.accent)
                        .accessibilityAddTraits(.isHeader)
                } else if expired {
                    Label("Time’s up", systemImage: "timer")
                        .font(.headline)
                } else if game.moves == 0 {
                    Text("Tap a tile next to the empty space.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                }

                Button {
                    game.shuffleTiles()
                    countdownTimer.reset()
                    updateClock()
                } label: {
                    Label("New game", systemImage: "shuffle")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)

                if !Constants.isAdsRemoved {
                    NavigationLink(destination: PurchaseView()) {
                        Text("removeAds")
                            .font(.footnote)
                    }
                    if game.moves > 0 || expired {
                        BannerAdView()
                            .frame(height: 60)
                    }
                }
            }
            .frame(maxWidth: 460)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(PuzzlePalette.background.ignoresSafeArea())
        .foregroundStyle(PuzzlePalette.ink)
        .navigationTitle(Text("\(columns) × \(columns)"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showGuide = true
                } label: {
                    Label("guideTitle", systemImage: "questionmark.circle")
                }
            }
        }
        .alert("guideTitle", isPresented: $showGuide) {
            Button("gotIt", role: .cancel) {}
        } message: {
            Text("Slide tiles next to the empty space. Arrange the numbers in order from left to right, top to bottom, with the empty space at the bottom right.")
        }
        .onAppear {
            isVisible = true
            updateClock()
        }
        .onDisappear {
            isVisible = false
            countdownTimer.pause()
        }
        .onChange(of: scenePhase) { _ in updateClock() }
        .onChange(of: showGuide) { _ in updateClock() }
    }

    private var stats: some View {
        HStack(alignment: .top, spacing: 8) {
            stat("Moves", value: String(game.moves))
            stat("Best", value: game.bestMoves.map { String($0) } ?? "–")
            if timed {
                let seconds = Int(ceil(countdownTimer.timeLeft))
                stat("Time left", value: String(format: "%d:%02d", seconds / 60, seconds % 60))
            } else {
                stat("points", value: String(game.points))
            }
        }
    }

    private func stat(_ title: LocalizedStringKey, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.center)
            Text(value)
                .font(.title3.bold().monospacedDigit())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    private var board: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 5
            let inset: CGFloat = 9
            let size = max(0, (geometry.size.width - inset * 2 - spacing * CGFloat(columns - 1)) / CGFloat(columns))
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 18)
                    .fill(PuzzlePalette.ink)
                    .shadow(color: PuzzlePalette.ink.opacity(0.2), radius: 8, y: 5)

                ForEach(game.tiles) { tile in
                    if let index = game.tiles.firstIndex(where: { $0.id == tile.id }) {
                        Group {
                            if tile.value == 0 {
                                PuzzleTileFace(value: 0)
                                    .accessibilityHidden(true)
                            } else {
                                Button {
                                    move(tile)
                                } label: {
                                    PuzzleTileFace(value: tile.value)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Text("\(tile.value)"))
                            }
                        }
                        .frame(width: size, height: size)
                        .offset(x: inset + CGFloat(index % columns) * (size + spacing),
                                y: inset + CGFloat(index / columns) * (size + spacing))
                        .zIndex(tile.value == 0 ? 0 : 1)
                        .accessibilitySortPriority(Double(game.tiles.count - index))
                    }
                }
            }
        }
        .disabled(game.hasWon || expired)
    }

    private func move(_ tile: Tile) {
        guard !expired else { return }
        let moved = withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
            game.moveTile(tile)
        }
        guard moved else { return }
        if game.hasWon {
            countdownTimer.pause()
            SoundManager.shared.playSound(named: "win_sound")
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            SoundManager.shared.playSound(named: "tick_tok")
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    private func updateClock() {
        if timed && isVisible && scenePhase == .active && !showGuide && !game.hasWon {
            countdownTimer.resumeTimer()
        } else {
            countdownTimer.pause()
        }
    }
}

#Preview {
    PuzzleView(columns: 3, timed: false)
}

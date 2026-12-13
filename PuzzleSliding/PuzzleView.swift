import SwiftUI
import UIKit

struct PuzzleView: View {
    @StateObject private var game: PuzzleGame
    @StateObject private var interstitial = InterstitialViewModel()
    @StateObject private var countdownTimer = CountdownTimer(300)
    @AppStorage(Constants.AppKey.AdRemoves) private var premium = false
    @AppStorage(PuzzleGame.tipsKey) private var used = 0
    @State private var tipping = false
    @State private var selected: Int?
    @State private var offer = false
    @State private var checkout = false
    @State private var showGuide = false
    @State private var isVisible = false
    @State private var shuffleCount = 0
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
    private var revealTransition: AnyTransition {
        reduceMotion ? .identity : .scale(scale: 0.94).combined(with: .opacity)
    }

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
                        .transition(revealTransition)
                } else if expired {
                    Label("Time’s up", systemImage: "timer")
                        .font(.headline)
                } else if tipping {
                    Text(LocalizedStringKey(selected == nil ? "tipStart" : "tipTarget"))
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                } else if game.moves == 0 {
                    Text("Tap a tile next to the empty space.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                }

                if !game.hasWon && !expired {
                    Button {
                        if tipping {
                            cancelTip()
                        } else if premium || used < PuzzleGame.freeTips {
                            tipping = true
                        } else {
                            offer = true
                        }
                    } label: {
                        HStack {
                            Label(LocalizedStringKey(tipping ? "tipCancel" : "tip"), systemImage: tipping ? "xmark.circle" : "lightbulb.fill")
                            if !tipping {
                                Text(verbatim: premium ? "∞" : "\(max(0, PuzzleGame.freeTips - used))/\(PuzzleGame.freeTips)")
                                    .monospacedDigit()
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                    .tint(PuzzlePalette.accent)
                }

                Button {
                    cancelTip()
                    countdownTimer.pause()
                    interstitial.beforeNewGame(moves: game.moves, finished: game.hasWon || expired) {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.24)) {
                            game.shuffleTiles()
                            shuffleCount += 1
                        }
                        interstitial.loadAd()
                        countdownTimer.reset()
                        updateClock()
                    }
                } label: {
                    Label {
                        Text("New game")
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                    } icon: {
                        Image(systemName: "shuffle")
                            .foregroundStyle(.yellow)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)

                if !premium {
                    NavigationLink(destination: PurchaseView()) {
                        Text("removeAds")
                            .font(.footnote)
                    }
                    if game.moves > 0 || expired {
                        BannerAdView()
                    }
                }
            }
            .frame(maxWidth: columns >= 7 ? 620 : 460)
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
        .navigationDestination(isPresented: $checkout) { PurchaseView() }
        .alert("tipEmpty", isPresented: $offer) {
            Button("tipBuy") { checkout = true }
            Button("later", role: .cancel) {}
        } message: {
            Text("tipBenefits")
        }
        .onChange(of: offer) { _ in updateClock() }
        .onChange(of: checkout) { _ in updateClock() }
        .alert("guideTitle", isPresented: $showGuide) {
            Button("gotIt", role: .cancel) {}
        } message: {
            Text("Slide tiles next to the empty space. Arrange the numbers in order from left to right, top to bottom, with the empty space at the bottom right.") + Text("\n\n") + Text("tipGuide")
        }
        .onAppear {
            isVisible = true
            interstitial.loadAd()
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

                ZStack(alignment: .topLeading) {
                    ForEach(Array(game.tiles.enumerated()), id: \.element.id) { index, tile in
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
                                .overlay {
                                    if selected == tile.value {
                                        RoundedRectangle(cornerRadius: 8).strokeBorder(.yellow, lineWidth: 4)
                                    }
                                }
                                .opacity(isTarget(tile) ? 1 : 0.4)
                                .disabled(!isTarget(tile))
                                .buttonStyle(TilePressStyle(reduceMotion: reduceMotion))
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
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .id(shuffleCount)
                .transition(revealTransition)

                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(PuzzlePalette.accent, lineWidth: 4)
                    .opacity(game.hasWon ? 1 : 0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .disabled(game.hasWon || expired)
    }

    private func isTarget(_ tile: Tile) -> Bool {
        guard let selected else { return true }
        return selected == tile.value || game.canSwap(selected, tile.value)
    }

    private func cancelTip() {
        tipping = false
        selected = nil
    }

    private func move(_ tile: Tile) {
        guard !expired else { return }
        if tipping && (selected == nil || selected == tile.value) {
            selected = selected == nil ? tile.value : nil
            return
        }
        let moved = withAnimation(reduceMotion ? nil : .spring(response: 0.26, dampingFraction: 0.82)) {
            if let selected {
                let swapped = game.swapNumbers(selected, tile.value)
                cancelTip()
                if !swapped && !premium && used >= PuzzleGame.freeTips { offer = true }
                return swapped
            }
            return game.moveTile(tile)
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
        if timed && isVisible && scenePhase == .active && !showGuide && !offer && !checkout && !game.hasWon {
            countdownTimer.resumeTimer()
        } else {
            countdownTimer.pause()
        }
    }
}

private struct TilePressStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.94 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

#Preview {
    PuzzleView(columns: 3, timed: false)
}

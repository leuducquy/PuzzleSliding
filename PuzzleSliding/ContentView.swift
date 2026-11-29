import SwiftUI
import UIKit

enum PuzzlePalette {
    static let background = Color(red: 0.98, green: 0.94, blue: 0.87)
    static let ink = Color(red: 0.22, green: 0.14, blue: 0.09)
    static let wood = Color(red: 0.82, green: 0.59, blue: 0.36)
    static let accent = Color(red: 0.22, green: 0.34, blue: 0.25)
}

struct ContentView: View {
    @State private var timed = false
    private var supportsExtraLargeBoards: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Sliding Puzzle")
                        .font(.system(.largeTitle, design: .serif).bold())
                        .accessibilityAddTraits(.isHeader)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 3), spacing: 5) {
                        ForEach([1, 2, 3, 4, 5, 6, 7, 0, 8], id: \.self) { value in
                            PuzzleTileFace(value: value)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                    .padding(8)
                    .background(PuzzlePalette.ink, in: RoundedRectangle(cornerRadius: 17))
                    .rotationEffect(.degrees(-5))
                    .frame(width: 172)
                    .accessibilityHidden(true)

                    Picker("Game mode", selection: $timed) {
                        Text("Relaxed").tag(false)
                        Text("Timed").tag(true)
                    }
                    .pickerStyle(.segmented)

                    NavigationLink {
                        PuzzleView(columns: 3, timed: timed)
                    } label: {
                      
                        Label {
                            Text("Play 3 × 3")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "shuffle")
                                .foregroundStyle(.yellow)
                        }
                            
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)

                    VStack(spacing: 12) {
                        Text("Choose a larger board")
                            .font(.subheadline.weight(.semibold))
                        boardSizeRow(4...6)
                        if supportsExtraLargeBoards {
                            boardSizeRow(7...9)
                        }
                    }
                }
                .frame(maxWidth: 420)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .background(PuzzlePalette.background.ignoresSafeArea())
            .foregroundStyle(PuzzlePalette.ink)
            .tint(PuzzlePalette.accent)
            .environment(\.colorScheme, .light)
        }
    }

    private func boardSizeRow(_ sizes: ClosedRange<Int>) -> some View {
        HStack {
            ForEach(sizes, id: \.self) { size in
                NavigationLink {
                    PuzzleView(columns: size, timed: timed)
                } label: {
                    Text("\(size) × \(size)")
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

struct PuzzleTileFace: View {
    let value: Int

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(value == 0 ? PuzzlePalette.ink.opacity(0.8) : PuzzlePalette.wood)
            .overlay {
                if value != 0 {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.linearGradient(colors: [.white.opacity(0.32), .clear, .black.opacity(0.11)],
                                              startPoint: .topLeading, endPoint: .bottomTrailing))
                    Text("\(value)")
                        .font(.system(.title2, design: .serif).weight(.bold).monospacedDigit())
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .foregroundStyle(PuzzlePalette.ink)
                        .padding(3)
                }
            }
    }
}

#Preview {
    ContentView()
}

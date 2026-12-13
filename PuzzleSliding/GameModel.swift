import SwiftUI

struct Tile: Identifiable {
    let value: Int
    var id: Int { value }
}

final class PuzzleGame: ObservableObject {
    @Published private(set) var tiles: [Tile] = []
    @Published private(set) var moves = 0
    @Published private(set) var points: Int
    @Published private(set) var bestMoves: Int?
    @Published private(set) var hasWon = false

    static let freeTips = 3
    static let tipsKey = "tipsUsed"
    private var oddSwaps = false

    let columns: Int
    private let defaults: UserDefaults
    private let recordsKey: String

    init(columns: Int, timed: Bool, defaults: UserDefaults = .standard) {
        self.columns = columns
        self.defaults = defaults
        recordsKey = "bestMoves.\(columns).\(timed ? "timed" : "relaxed")"
        points = defaults.integer(forKey: "points")
        bestMoves = defaults.object(forKey: recordsKey) as? Int
        shuffleTiles()
    }

    func shuffleTiles() {
        let count = columns * columns
        let solved = (1..<count).map { Tile(value: $0) } + [Tile(value: 0)]
        var board = solved
        var empty = count - 1
        var previous: Int?

        for _ in 0..<(count * (columns == 3 ? 2 : 5)) {
            let candidates = neighbors(of: empty).filter { $0 != previous }
            guard let next = candidates.randomElement() else { break }
            board.swapAt(empty, next)
            previous = empty
            empty = next
        }
        if board.last?.value == 0 && board.dropLast().enumerated().allSatisfy({ $0.element.value == $0.offset + 1 }),
           let next = neighbors(of: empty).first {
            board.swapAt(empty, next)
        }

        tiles = board
        oddSwaps = false
        moves = 0
        hasWon = false
    }

    @discardableResult
    func moveTile(_ tile: Tile) -> Bool {
        guard !hasWon,
              let index = tiles.firstIndex(where: { $0.id == tile.id }),
              let empty = tiles.firstIndex(where: { $0.value == 0 }),
              neighbors(of: empty).contains(index) else { return false }

        tiles.swapAt(empty, index)
        return finishMove()
    }

    func canSwap(_ first: Int, _ second: Int) -> Bool {
        guard first != second, first != 0, second != 0,
              let a = tiles.firstIndex(where: { $0.value == first }),
              let b = tiles.firstIndex(where: { $0.value == second }) else { return false }
        let dx = abs(a % columns - b % columns)
        let dy = abs(a / columns - b / columns)
        return dx == 0 || dy == 0 || dx == dy
    }

    func swapNumbers(_ first: Int, _ second: Int) -> Bool {
        let used = defaults.integer(forKey: Self.tipsKey)
        let unlimited = defaults.bool(forKey: Constants.AppKey.AdRemoves)
        guard !hasWon, unlimited || used < Self.freeTips, canSwap(first, second),
              let a = tiles.firstIndex(where: { $0.value == first }),
              let b = tiles.firstIndex(where: { $0.value == second }) else { return false }
        if !unlimited { defaults.set(used + 1, forKey: Self.tipsKey) }
        tiles.swapAt(a, b)
        oddSwaps.toggle()
        return finishMove()
    }

    private func finishMove() -> Bool {
        moves += 1
        // An odd number of transpositions makes the normal goal unreachable by sliding.
        if oddSwaps && tiles.last?.value == 0 {
            let wrong = tiles.indices.dropLast().filter { tiles[$0].value != $0 + 1 }
            if wrong.count == 2 { tiles.swapAt(wrong[0], wrong[1]) }
        }
        if tiles.last?.value == 0 && tiles.dropLast().enumerated().allSatisfy({ $0.element.value == $0.offset + 1 }) {
            hasWon = true
            points += columns - 2
            defaults.set(points, forKey: "points")
            if moves < (bestMoves ?? .max) {
                bestMoves = moves
                defaults.set(moves, forKey: recordsKey)
            }
        }
        return true
    }

    func neighbors(of index: Int) -> [Int] {
        let row = index / columns
        let column = index % columns
        return [(row - 1, column), (row + 1, column), (row, column - 1), (row, column + 1)]
            .filter { (0..<columns).contains($0.0) && (0..<columns).contains($0.1) }
            .map { $0.0 * columns + $0.1 }
    }
}

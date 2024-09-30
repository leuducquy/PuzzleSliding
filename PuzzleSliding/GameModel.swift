//
//  GameModel.swift
//  PuzzleSliding
//
//  Created by leu ducquy on 9/16/24.
//

import SwiftUI

struct Tile: Identifiable {
    let id: Int
    var value: Int
    func generateTiles(for level: String) -> [Tile] {
        let tileCount: Int
        switch level {
        case "3x3":
            tileCount = 9
        case "4x4":
            tileCount = 16
        case "5x5":
            tileCount = 25
        default:
            tileCount = 16 // Default to 4x4
        }
        
        var tiles = [Tile]()
        for i in 0..<tileCount {
            tiles.append(Tile(id: i, value: i))
        }
        return tiles
    }
}

import SwiftUI

class PuzzleGame: ObservableObject {
    @Published var tiles: [Tile]
    private var emptyTileIndex: Int
    @Published var points: Int
    
    private let pointsKey = "points"
    
    init() {
        tiles = (1...15).map { Tile(id: $0, value: $0) } + [Tile(id: 16, value: 0)]
        emptyTileIndex = 15
        points = UserDefaults.standard.integer(forKey: pointsKey)
        shuffleTiles()
    }
    
    func resetToSolvedState() {
        tiles = (1...15).map { Tile(id: $0, value: $0) } + [Tile(id: 16, value: 0)]
        emptyTileIndex = 15
    }
    
    func shuffleTiles() {
        tiles.shuffle()
        emptyTileIndex = tiles.firstIndex(where: { $0.value == 0 }) ?? 15
    }
    
    func moveTile(at index: Int) {
        let distance = abs(emptyTileIndex - index)
        if distance == 1 || distance == 4 {  // Move only if adjacent
            tiles.swapAt(emptyTileIndex, index)
            emptyTileIndex = index
        }
    }
    
    func isSolved() -> Bool {
        return tiles.dropLast().enumerated().allSatisfy { $0.element.value == $0.offset + 1 }
    }
    
    func checkSolution() -> Bool {
        if isSolved() {
            points += 1
            UserDefaults.standard.set(points, forKey: pointsKey)
            return true
        }
        return false
    }
}



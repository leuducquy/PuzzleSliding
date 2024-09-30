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
}

class PuzzleGame: ObservableObject {
    @Published var tiles: [Tile] = []
    private var emptyTileIndex: Int = 0
    @Published var points: Int = 0
    
    private let pointsKey = "points"
   
    
    init(level: String) {
        // Determine grid size based on level
        self.tiles = self.generateTiles(for: level)
        emptyTileIndex = self.tiles.firstIndex(where: { $0.value == 0 }) ?? self.tiles.count - 1
               points = UserDefaults.standard.integer(forKey: pointsKey)
        self.shuffleTiles()
    }
    
    // Function to generate the tiles based on the grid size
    func generateTiles(for level: String) -> [Tile] {
       
            let tileCount: Int
            switch level {
            case "3x3":
                tileCount = 9
            case "4x4":
                tileCount = 16
            case "5x5":
                tileCount = 25
            case "6x6":
                tileCount = 36
            default:
                tileCount = 16 // Default to 4x4
            }
            
            var tiles = [Tile]()
            for i in 0..<tileCount - 1 {
                tiles.append(Tile(id: i, value: i + 1)) // Adjust tile values as needed
            }
            tiles.append(Tile(id: tileCount - 1, value: 0)) // Add the empty tile at the end

            return tiles
        }
    
    func shuffleTiles() {
           tiles.shuffle()
           emptyTileIndex = tiles.firstIndex(where: { $0.value == 0 }) ?? tiles.count - 1
       }

       func moveTile(at index: Int) {
           let distance = abs(emptyTileIndex - index)
           let columns = Int(sqrt(Double(tiles.count)))
           
           if distance == 1 || distance == columns {  // Move only if adjacent
               self.tiles.swapAt(emptyTileIndex, index)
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



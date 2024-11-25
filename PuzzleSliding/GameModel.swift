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
    var isMoving: Bool = false
}

class PuzzleGame: ObservableObject {
    @Published var tiles: [Tile] = []
    private var emptyTileIndex: Int = 0
    @Published var points: Int = 0
    
    private let pointsKey = "points"
   
    
    init(level: String) {
    
        self.tiles = self.generateTiles(for: level)
      
        emptyTileIndex = self.tiles.firstIndex(where: { $0.value == 0 }) ?? self.tiles.count - 1
               points = UserDefaults.standard.integer(forKey: pointsKey)
        self.shuffleTiles()

    }
    // test corect
    private func setupTiles(level: String) {
           var tileCount: Int = 0
           
           switch level {
           case "3x3":
               tileCount = 9
               // Initialize tiles in correct order
               tiles = (1..<tileCount).map { Tile(id: $0, value: $0) }
           case "4x4":
               tileCount = 16
               tiles = (0..<tileCount).map { Tile(id: $0, value: $0) }
           case "5x5":
               tileCount = 25
               tiles = (0..<tileCount).map { Tile(id: $0, value: $0) }
           case "6x6":
               tileCount = 36
               tiles = (0..<tileCount).map { Tile(id: $0, value: $0) }
           case "7x7":
               tileCount = 49
               tiles = (0..<tileCount).map { Tile(id: $0, value: $0) }
           case "8x8":
               tileCount = 64
               tiles = (0..<tileCount).map { Tile(id: $0, value: $0) }
           default:
               tileCount = 9 // Default to 3x3
               tiles = (0..<tileCount).map { Tile(id: $0, value: $0) }
               tiles[8].value = 0 // Set the last tile as the empty one
           }

      
          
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
           let movingTileID = tiles[index].id
              if let movingTileIndex = tiles.firstIndex(where: { $0.id == movingTileID }) {
                  tiles[movingTileIndex].isMoving = true
              }
           withAnimation(.spring(response: 0.7, dampingFraction: 0.5, blendDuration: 0.5)) {
               if distance == 1 || distance == columns {  // Move only if adjacent
                   self.tiles.swapAt(self.emptyTileIndex, index)
                   self.emptyTileIndex = index
               }
               if let movingTileIndex = self.tiles.firstIndex(where: { $0.id == movingTileID }) {
                          self.tiles[movingTileIndex].isMoving = false
                      }
           }
       }

       func isSolved() -> Bool {
           return tiles.dropLast().enumerated().allSatisfy { $0.element.value == $0.offset + 1 }
       }

       func checkSolution() -> Bool {
           if isSolved() {
             
               switch tiles.count {
               case 9:
                   points += 1
               case 16:
                   points += 2
               case 25:
                   points += 3
               case 36:
                   points += 4
               default:
                   points += 1
               }
               UserDefaults.standard.set(points, forKey: pointsKey)
               return true
           }
           return false
       }
}



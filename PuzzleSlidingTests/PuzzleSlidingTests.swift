//
//  PuzzleSlidingTests.swift
//  PuzzleSlidingTests
//
//  Created by leu ducquy on 9/16/24.
//

import XCTest
@testable import PuzzleSliding

final class PuzzleSlidingTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

}

extension PuzzleSlidingTests {
    func testSwapAccessAcrossBoards() {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        for turn in 0..<7 {
            let size = 3 + turn % 7
            let game = PuzzleGame(columns: size, timed: turn.isMultiple(of: 2), defaults: defaults)
            let values = game.tiles.map(\.value)
            let row = values.prefix(size).contains(0) ? size : 0
            let first = values[row]
            let destination = row + size + 2
            let last = values[destination]
            XCTAssertFalse(game.swapNumbers(0, first))
            XCTAssertFalse(game.swapNumbers(first, first))
            let grid = SwapGrid(columns: size, size: 40, spacing: 5, inset: 9)
            for index in values.indices {
                let point = CGPoint(x: 29 + 45 * (index % size), y: 29 + 45 * (index / size))
                XCTAssertEqual(grid.index(at: point), index)
            }
            XCTAssertNil(grid.index(at: .zero))
            XCTAssertNil(grid.index(at: CGPoint(x: 29, y: 9 + size * 45)))
            XCTAssertTrue(game.swapNumbers(first, last))
            if !game.hasWon {
                XCTAssertEqual(game.tiles[row].value, last)
                XCTAssertEqual(game.tiles[destination].value, first)
            }
        }
    }

    func testUnlimitedSwapsWithExhaustedLegacyCounters() {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(3, forKey: "tipsUsed") // Legacy per-move counter must not block play.

        for size in 3...9 {
            defaults.set(3, forKey: "swapWins.\(size)")
            for win in 0..<8 {
                let game = PuzzleGame(columns: size, timed: win.isMultiple(of: 2), defaults: defaults)
                // Keep the blank at the top left to prevent an accidental win.
                if game.tiles[0].value != 0 {
                    XCTAssertTrue(game.swapNumbers(game.tiles[0].value, 0))
                }
                for _ in 0..<8 { XCTAssertTrue(game.swapNumbers(2, 3)) }
                game.shuffleTiles()
                for index in game.tiles.indices.dropLast() where !game.hasWon {
                    if game.tiles[index].value != index + 1 {
                        XCTAssertTrue(game.swapNumbers(index + 1, game.tiles[index].value))
                    }
                }
                XCTAssertTrue(game.hasWon)
                XCTAssertFalse(game.swapNumbers(1, 2))
            }
        }
    }

    func testRegularWinAfterRestart() {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        // A 2x2 puzzle can be solved by cycling the blank around the four corners.
        let game = PuzzleGame(columns: 2, timed: false, defaults: defaults)
        if game.tiles[0].value != 0 {
            XCTAssertTrue(game.swapNumbers(game.tiles[0].value, 0))
        }
        XCTAssertTrue(game.swapNumbers(1, 2))
        game.shuffleTiles()
        for _ in 0..<12 where !game.hasWon {
            let empty = game.tiles.firstIndex { $0.value == 0 }!
            XCTAssertTrue(game.moveTile(game.tiles[[1, 3, 0, 2][empty]]))
        }
        XCTAssertTrue(game.hasWon)
    }
}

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

        for turn in 0..<14 {
            let size = 3 + turn % 7
            let game = PuzzleGame(columns: size, timed: turn.isMultiple(of: 2), defaults: defaults)
            let values = game.tiles.map(\.value)
            let row = values.prefix(size).contains(0) ? size : 0
            let first = values[row]
            let last = values[row + size - 1]
            XCTAssertFalse(game.swapNumbers(first, 0))
            XCTAssertFalse(game.swapNumbers(first, first))
            XCTAssertFalse(game.swapNumbers(first, values[row + size + 2]))
            XCTAssertTrue(game.canSwap(first, last))
            for index in values.indices where values[index] != 0 && index != row {
                let dy = abs(index / size - row / size)
                let dx = index % size
                XCTAssertEqual(game.canSwap(first, values[index]), dx == 0 || dy == 0 || dx == dy)
            }
            if turn == 4 { defaults.set(true, forKey: Constants.AppKey.AdRemoves) }
            XCTAssertEqual(game.swapNumbers(first, last), turn != 3)
            XCTAssertEqual(game.moves, turn == 3 ? 0 : 1)
            XCTAssertEqual(defaults.integer(forKey: PuzzleGame.tipsKey), min(turn + 1, 3))
            if !game.hasWon && turn != 3 {
                XCTAssertEqual(game.tiles[row].value, last)
                XCTAssertEqual(game.tiles[row + size - 1].value, first)
            }
        }
    }
}

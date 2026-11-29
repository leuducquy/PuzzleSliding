//
//  PuzzleSlidingUITests.swift
//  PuzzleSlidingUITests
//
//  Created by leu ducquy on 9/16/24.
//

import XCTest

final class PuzzleSlidingUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    func testLargerBoardsAreAvailableOnlyOnIPad() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)"]
        app.launch()

        let trackingAlert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts
            .containing(.button, identifier: "Ask App Not to Track").firstMatch
        if trackingAlert.waitForExistence(timeout: 3) {
            trackingAlert.buttons["Ask App Not to Track"].firstMatch.tap()
        }

        XCTAssertTrue(app.buttons["6 × 6"].waitForExistence(timeout: 5))
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        for size in 7...9 {
            let title = "\(size) × \(size)"
            let option = app.buttons[title]
            XCTAssertEqual(option.exists, isIPad, title)
            if isIPad {
                option.tap()
                let navigationBar = app.navigationBars[title]
                XCTAssertTrue(navigationBar.waitForExistence(timeout: 5))
                XCTAssertTrue(app.buttons["\(size * size - 1)"].exists)
                navigationBar.buttons.firstMatch.tap()
            }
        }
    }

    func testIPadPuzzleSurvivesRotation() throws {
        guard UIDevice.current.userInterfaceIdiom == .pad else {
            throw XCTSkip("This test requires an iPad.")
        }

        let device = XCUIDevice.shared
        device.orientation = .portrait
        defer { device.orientation = .portrait }

        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)"]
        app.launch()

        let play = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Play 3")).firstMatch
        let trackingAlert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts
            .containing(.button, identifier: "Ask App Not to Track").firstMatch
        if trackingAlert.waitForExistence(timeout: 5) {
            trackingAlert.buttons["Ask App Not to Track"].firstMatch.tap()
        }
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()

        let puzzle = app.navigationBars["3 × 3"]
        XCTAssertTrue(puzzle.waitForExistence(timeout: 5))
        XCTAssertLessThan(app.frame.width, app.frame.height)

        device.orientation = .landscapeLeft
        let landscape = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in app.frame.width > app.frame.height },
            object: app
        )
        wait(for: [landscape], timeout: 5)
        XCTAssertTrue(puzzle.exists)
        XCTAssertTrue(app.buttons["8"].isHittable)
    }

    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}

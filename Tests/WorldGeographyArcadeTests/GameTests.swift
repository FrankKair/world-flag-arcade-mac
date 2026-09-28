import XCTest
@testable import WorldGeographyArcade

final class GameTests: XCTestCase {
    func testEveryCountryIsAskedOnceAndGameFinishes() throws {
        let game = Game()
        var answers: Set<String> = []

        for expectedScore in 1...game.totalCountries {
            let round = try XCTUnwrap(game.currentRound)
            XCTAssertTrue(answers.insert(round.answer.code).inserted)
            XCTAssertEqual(round.options.count, 4)
            XCTAssertEqual(Set(round.options.map(\.code)).count, 4)
            XCTAssertTrue(round.options.contains(round.answer))
            game.submit(code: round.answer.code)
            XCTAssertEqual(game.score, expectedScore)
            game.nextRound()
        }

        XCTAssertTrue(game.isComplete)
        XCTAssertNil(game.currentRound)
        XCTAssertEqual(game.highScore, game.totalCountries)
        game.nextRound()
        XCTAssertNil(game.currentRound)

        game.restart()
        XCTAssertFalse(game.isComplete)
        XCTAssertEqual(game.score, 0)
        XCTAssertEqual(game.highScore, game.totalCountries)
        XCTAssertNotNil(game.currentRound)
    }

    func testWrongAnswerResetsRunAndDuplicateSubmissionsAreIgnored() throws {
        let game = Game()
        let first = try XCTUnwrap(game.currentRound)
        game.submit(code: first.answer.code)
        game.submit(code: first.answer.code)
        XCTAssertEqual(game.score, 1)

        game.nextRound()
        let second = try XCTUnwrap(game.currentRound)
        let wrong = try XCTUnwrap(second.options.first { $0.code != second.answer.code })
        game.submit(code: wrong.code)
        XCTAssertEqual(game.score, 0)
        XCTAssertEqual(game.highScore, 1)
        game.nextRound()

        for _ in 0..<game.totalCountries {
            let round = try XCTUnwrap(game.currentRound)
            game.submit(code: round.answer.code)
            game.nextRound()
        }
        XCTAssertTrue(game.isComplete)
        XCTAssertEqual(game.score, game.totalCountries)
    }
}

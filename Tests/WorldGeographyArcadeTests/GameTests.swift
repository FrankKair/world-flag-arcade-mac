import Foundation
import XCTest
@testable import WorldGeographyArcade

final class GameTests: XCTestCase {
    func testHighScoreIsSharedAndSurvivesRelaunch() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = HighScoreStore(defaults: defaults)
        let game = Game(highScores: store)
        let otherWindow = Game(highScores: store)
        for _ in 0..<2 {
            let answer = try XCTUnwrap(game.currentRound?.answer)
            game.submit(code: answer.code)
            game.submit(capital: answer.capital)
            game.nextRound()
        }
        XCTAssertEqual(otherWindow.highScore, 2)
        XCTAssertEqual(otherWindow.score, 0)

        let answer = try XCTUnwrap(otherWindow.currentRound?.answer)
        otherWindow.submit(code: answer.code)
        otherWindow.submit(capital: answer.capital)
        let freshGame = Game(highScores: HighScoreStore(defaults: defaults))
        XCTAssertEqual(freshGame.highScore, 2)
        XCTAssertEqual(freshGame.score, 0)
    }

    func testEveryCountryIsAskedOnceAndGameFinishes() throws {
        let game = Game(highScores: HighScoreStore())
        var answers: Set<String> = []

        for expectedScore in 1...game.totalCountries {
            let round = try XCTUnwrap(game.currentRound)
            XCTAssertTrue(answers.insert(round.answer.code).inserted)
            XCTAssertEqual(round.options.count, 4)
            XCTAssertEqual(Set(round.options.map(\.code)).count, 4)
            XCTAssertTrue(round.options.contains(round.answer))
            game.submit(code: round.answer.code)
            XCTAssertEqual(game.stage, .capital)
            XCTAssertEqual(game.score, expectedScore - 1)
            game.nextRound()
            XCTAssertEqual(game.currentRound?.answer.code, round.answer.code)
            game.submit(capital: round.answer.capital)
            XCTAssertEqual(game.stage, .finished)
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
        let game = Game(highScores: HighScoreStore())
        let first = try XCTUnwrap(game.currentRound)
        game.submit(code: first.answer.code)
        game.submit(code: first.answer.code)
        XCTAssertEqual(game.stage, .capital)
        XCTAssertEqual(game.score, 0)
        game.submit(capital: first.answer.capital)
        game.submit(capital: first.answer.capital)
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
            game.submit(capital: round.answer.capital)
            game.nextRound()
        }
        XCTAssertTrue(game.isComplete)
        XCTAssertEqual(game.score, game.totalCountries)
    }

    func testWrongCapitalResetsRun() throws {
        let game = Game(highScores: HighScoreStore())
        let first = try XCTUnwrap(game.currentRound)
        game.submit(code: first.answer.code)
        game.submit(capital: first.answer.capital)
        game.nextRound()

        let second = try XCTUnwrap(game.currentRound)
        game.submit(code: second.answer.code)
        game.submit(capital: "   ")
        XCTAssertEqual(game.stage, .capital)
        game.submit(capital: "definitely not a capital")
        XCTAssertEqual(game.stage, .finished)
        XCTAssertEqual(game.lastResult, .wrong)
        XCTAssertEqual(game.score, 0)
        XCTAssertEqual(game.highScore, 1)
    }

    func testCapitalAnswerAcceptsSpellingVariantsButNotDifferentCities() {
        let antigua = Country(name: "Antigua and Barbuda", capital: "Saint John's", code: "ag", capitalAliases: ["St John's"])
        XCTAssertTrue(CapitalAnswer.isCorrect("st johns", for: antigua))
        XCTAssertTrue(CapitalAnswer.isCorrect("  ST. JOHN'S  ", for: antigua))
        XCTAssertFalse(CapitalAnswer.isCorrect("st georges", for: antigua))

        let brazil = Country(name: "Brazil", capital: "Brasília", code: "br")
        XCTAssertTrue(CapitalAnswer.isCorrect("brasilia", for: brazil))
        XCTAssertFalse(CapitalAnswer.isCorrect("rio de janeiro", for: brazil))
    }

    func testCapitalDatasetAndCuratedAnswers() throws {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "countries", withExtension: "json"))
        let countries = try JSONDecoder().decode([Country].self, from: Data(contentsOf: url))

        XCTAssertEqual(countries.count, 197)
        XCTAssertEqual(Set(countries.map(\.code)).count, 197)

        for country in countries {
            XCTAssertTrue(CapitalAnswer.isCorrect(country.capital, for: country), country.name)
            for alias in country.capitalAliases ?? [] {
                XCTAssertFalse(alias.isEmpty, country.name)
                XCTAssertTrue(CapitalAnswer.isCorrect(alias, for: country), "\(country.name): \(alias)")
            }
        }

        let byCode = Dictionary(uniqueKeysWithValues: countries.map { ($0.code, $0) })
        for (code, rejected) in [
            ("br", "Rio de Janeiro"), ("gq", "Malabo"),
            ("id", "Nusantara"), ("my", "Putrajaya"),
            ("nl", "The Hague"), ("za", "Johannesburg")
        ] {
            let country = try XCTUnwrap(byCode[code])
            XCTAssertFalse(CapitalAnswer.isCorrect(rejected, for: country), "\(country.name): \(rejected)")
        }

        XCTAssertEqual(byCode["bo"]?.capital, "La Paz")
        XCTAssertEqual(byCode["mm"]?.capital, "Naypyidaw")
        XCTAssertEqual(byCode["gq"]?.capital, "Ciudad de la Paz")
        XCTAssertEqual(byCode["ps"]?.capital, "Jerusalem")
    }

    func testAcceptedAlternativeCompletesCapitalRound() throws {
        let game = Game(highScores: HighScoreStore())
        for _ in 0..<game.totalCountries {
            let round = try XCTUnwrap(game.currentRound)
            game.submit(code: round.answer.code)
            let answer = round.answer.capitalAliases?.first ?? round.answer.capital
            game.submit(capital: answer)
            XCTAssertEqual(game.lastResult, .correct)
            XCTAssertEqual(game.lastAcceptedCapital, answer)
            game.nextRound()
        }
        XCTAssertTrue(game.isComplete)
    }
}

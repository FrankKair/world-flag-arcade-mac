import Foundation
import Observation

enum AnswerResult {
    case correct, wrong, none
}

enum RoundStage {
    case flag, capital, finished
}

struct Round {
    let options: [Country]
    let answer: Country
}

@Observable
final class HighScoreStore {
    static let shared = HighScoreStore(defaults: .standard)

    private let defaults: UserDefaults?
    private let key = "highScore"
    private(set) var best: Int

    init(defaults: UserDefaults? = nil) {
        self.defaults = defaults
        best = defaults?.integer(forKey: key) ?? 0
    }

    func record(_ score: Int) {
        guard score > best else { return }
        best = score
        defaults?.set(score, forKey: key)
    }
}

@Observable
final class Game {
    private let countries: [Country]
    private var seen: Set<String> = []
    private(set) var score = 0
    private let highScores: HighScoreStore
    var highScore: Int { highScores.best }
    private(set) var currentRound: Round?
    private(set) var stage: RoundStage = .finished
    private(set) var lastResult: AnswerResult = .none
    private(set) var lastAcceptedCapital: String?
    private(set) var isComplete = false

    var totalCountries: Int { countries.count }

    init(highScores: HighScoreStore = .shared) {
        self.highScores = highScores
        countries = Self.loadCountries()
        nextRound()
    }

    private static func loadCountries() -> [Country] {
        guard let url = Bundle.module.url(forResource: "countries", withExtension: "json") else {
            fatalError("Missing countries.json in \(Bundle.module.bundlePath)")
        }
        do {
            let data = try Data(contentsOf: url)
            let countries = try JSONDecoder().decode([Country].self, from: data)
            guard countries.count >= 4 else {
                fatalError("Expected at least 4 countries in \(url.path), found \(countries.count)")
            }
            return countries
        } catch {
            fatalError("Failed to load \(url.path): \(error)")
        }
    }

    func nextRound() {
        guard !isComplete, stage == .finished else { return }
        let available = countries.filter { !seen.contains($0.code) }
        guard let answer = available.randomElement() else {
            isComplete = true
            currentRound = nil
            lastResult = .none
            stage = .finished
            return
        }

        let distractors = countries.filter { $0.code != answer.code }.shuffled().prefix(3)
        let options = ([answer] + distractors).shuffled()

        currentRound = Round(options: options, answer: answer)
        lastResult = .none
        lastAcceptedCapital = nil
        stage = .flag
    }

    func submit(code: String) {
        guard stage == .flag, let round = currentRound else { return }
        if code == round.answer.code {
            stage = .capital
        } else {
            score = 0
            seen.removeAll()
            lastResult = .wrong
            stage = .finished
        }
    }

    func submit(capital: String) {
        guard stage == .capital, let round = currentRound,
              !capital.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        if CapitalAnswer.isCorrect(capital, for: round.answer) {
            lastAcceptedCapital = capital.trimmingCharacters(in: .whitespacesAndNewlines)
            seen.insert(round.answer.code)
            score += 1
            highScores.record(score)
            lastResult = .correct
        } else {
            score = 0
            seen.removeAll()
            lastResult = .wrong
        }
        stage = .finished
    }

    func restart() {
        score = 0
        seen.removeAll()
        isComplete = false
        stage = .finished
        nextRound()
    }
}

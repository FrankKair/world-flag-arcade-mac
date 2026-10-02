import Foundation

struct Country: Codable, Hashable, Identifiable {
    let name: String
    let capital: String
    let code: String
    let capitalAliases: [String]?

    init(name: String, capital: String, code: String, capitalAliases: [String]? = nil) {
        self.name = name
        self.capital = capital
        self.code = code
        self.capitalAliases = capitalAliases
    }
    var id: String { code }
    var flag: String {
        code
            .uppercased()
            .unicodeScalars
            .compactMap { Unicode.Scalar(127_397 + $0.value) }
            .map(String.init)
            .joined()
    }
}

enum CapitalAnswer {
    static func isCorrect(_ answer: String, for country: Country) -> Bool {
        let accepted = [country.capital] + (country.capitalAliases ?? [])
        let normalizedAnswer = normalize(answer)
        return accepted.contains { normalize($0) == normalizedAnswer }
    }

    private static func normalize(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .unicodeScalars
            .filter { CharacterSet.alphanumerics.contains($0) }
            .map(String.init)
            .joined()
    }
}

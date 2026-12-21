import Foundation

enum ChanceLanguage: String, CaseIterable, Sendable {
    case ru, en

    var name: String { pick("Русский", "English") }

    func pick(_ russian: String, _ english: String) -> String {
        self == .ru ? russian : english
    }
}

enum RollMode: String, CaseIterable, Sendable {
    case ball, coin, die, roulette

    var title: String { title(in: .ru) }
    var outcomes: [String] { outcomes(in: .ru) }

    func title(in language: ChanceLanguage) -> String {
        switch self {
        case .ball: language.pick("Шар", "Ball")
        case .coin: language.pick("Монета", "Coin")
        case .die: language.pick("Кубик", "Cube")
        case .roulette: language.pick("Рулетка", "Roulette")
        }
    }

    func outcomes(in language: ChanceLanguage) -> [String] {
        switch self {
        case .ball: Self.ballAnswers.map { language.pick($0.ru, $0.en) }
        case .coin: [language.pick("Орёл", "Heads"), language.pick("Решка", "Tails")]
        case .die: ["1", "2", "3", "4", "5", "6"]
        case .roulette: [language.pick("Да", "Yes"), language.pick("Нет", "No")]
        }
    }

    // The classical die: ten affirmative, five uncertain, five negative faces.
    private static let ballAnswers: [(ru: String, en: String)] = [
        ("Бесспорно", "It is certain"),
        ("Именно так", "It is decidedly so"),
        ("Без сомнений", "Without a doubt"),
        ("Определённо да", "Yes, definitely"),
        ("Можешь на это рассчитывать", "You may rely on it"),
        ("По-моему, да", "As I see it, yes"),
        ("Скорее всего", "Most likely"),
        ("Перспективы хорошие", "Outlook good"),
        ("Да", "Yes"),
        ("Все признаки указывают на «да»", "Signs point to yes"),
        ("Ответ неясен, попробуй ещё раз", "Reply hazy, try again"),
        ("Спроси позже", "Ask again later"),
        ("Лучше пока не говорить", "Better not tell you now"),
        ("Пока не могу предсказать", "Cannot predict now"),
        ("Сосредоточься и спроси снова", "Concentrate and ask again"),
        ("Не рассчитывай на это", "Don't count on it"),
        ("Мой ответ — нет", "My reply is no"),
        ("Мои источники говорят «нет»", "My sources say no"),
        ("Перспективы не очень хорошие", "Outlook not so good"),
        ("Весьма сомнительно", "Very doubtful")
    ]

    func buttonTitle(in language: ChanceLanguage) -> String {
        switch self {
        case .ball: language.pick("Спросить шар", "Ask the ball")
        case .coin: language.pick("Подбросить монету", "Flip the coin")
        case .die: language.pick("Бросить кубик", "Roll the die")
        case .roulette: language.pick("Крутить рулетку", "Spin the wheel")
        }
    }

    var initialSymbol: String {
        switch self {
        case .ball: "sparkles"
        case .coin: "circle.circle"
        case .die: "die.face.5"
        case .roulette: "circle.lefthalf.filled"
        }
    }

    func symbol(for index: Int) -> String {
        guard outcomes.indices.contains(index) else { return initialSymbol }
        switch self {
        case .ball:
            if index < 10 { return "checkmark" }
            return index < 15 ? "questionmark" : "xmark"
        case .coin: return index == 0 ? "bird.fill" : "star.fill"
        case .die: return "die.face.\(index + 1)"
        case .roulette: return index == 0 ? "checkmark" : "xmark"
        }
    }

    func randomIndex() -> Int {
        Int.random(in: outcomes.indices)
    }

    func randomIndex<R: RandomNumberGenerator>(using generator: inout R) -> Int {
        Int.random(in: outcomes.indices, using: &generator)
    }
}

extension RollMode {
    func wheelStop(after angle: Double, index: Int) -> Double {
        (angle / 360).rounded(.up) * 360 + 720 + (index == 0 ? 0 : 315)
    }

    static func wheelPosition(from: Double, to: Double, phase: Double) -> Double {
        let p = min(1, max(0, (phase - 0.15) / 0.85))
        return from + (to - from) * (1 - pow(1 - p, 3))
    }

    static func diePips(_ face: Int) -> [(Int, Int)] {
        var dots: [(Int, Int)] = face.isMultiple(of: 2) ? [] : [(0, 0)]
        if face >= 2 { dots += [(-1, 1), (1, -1)] }
        if face >= 4 { dots += [(1, 1), (-1, -1)] }
        if face == 6 { dots += [(-1, 0), (1, 0)] }
        return dots
    }
}

extension RollMode {
    func widgetArtworkName(index: Int?, language: ChanceLanguage = .ru) -> String {
        let suffix = self != .die && language == .en ? "-en" : ""
        return "roll-\(rawValue)-\(index.map(String.init) ?? "idle")\(suffix)"
    }
}

struct SavedRoll: Codable {
    let index: Int
    let revision: UUID
    var wheelAngle: Double? = nil
    var wheelStreak: Int? = nil  // Read legacy roulette results.
    var streak: Int? = nil
    var expiresAt: Date? = nil
    var motionStep: Int? = nil

    static func make(mode: RollMode, candidate: Int, previous: SavedRoll?, now: Date,
                     alternate: Int = 0) -> Self {
        let priorStreak = previous?.streak ?? previous?.wheelStreak ?? (previous == nil ? 0 : 1)
        let forced = previous?.index == candidate && priorStreak >= 3
        let index = forced ? (alternate < candidate ? alternate : alternate + 1) : candidate
        var roll = Self(index: index, revision: UUID(),
                        streak: previous?.index == index ? priorStreak + 1 : 1,
                        expiresAt: now.addingTimeInterval(15),
                        motionStep: (previous?.motionStep ?? 0) + 1)
        if mode == .roulette {
            let from = previous?.wheelAngle ?? (previous?.index == 1 ? 315.0 : 0.0)
            roll.wheelAngle = mode.wheelStop(after: from, index: index)
        }
        return roll
    }

    func visible(at date: Date) -> Bool {
        expiresAt.map { date < $0 } ?? true
    }
}

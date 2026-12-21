import Foundation

@main
struct LocalizationChecks {
    static func main() {
        precondition(ChanceLanguage.ru.pick("Язык", "Language") == "Язык")
        precondition(ChanceLanguage.en.pick("Язык", "Language") == "Language")
        let ballEnglish = RollMode.ball.outcomes(in: .en)
        let ballRussian = RollMode.ball.outcomes(in: .ru)
        precondition(ballEnglish.count == 20, "Expected all twenty ball answers")
        precondition(Set(ballEnglish).count == 20 && Set(ballRussian).count == 20)
        precondition(ballRussian.allSatisfy { $0.range(of: "[А-Яа-яЁё]", options: .regularExpression) != nil })
        precondition(ballEnglish[0] == "It is certain")
        precondition(ballEnglish[10] == "Reply hazy, try again")
        precondition(ballEnglish[19] == "Very doubtful")
        for index in ballEnglish.indices {
            let previous = SavedRoll(index: index, revision: UUID(), streak: 3)
            let alternates = (0..<19).map {
                SavedRoll.make(mode: .ball, candidate: index, previous: previous, now: Date(), alternate: $0).index
            }
            precondition(Set(alternates) == Set(ballEnglish.indices).subtracting([index]))
        }
        precondition(RollMode.coin.outcomes(in: .en) == ["Heads", "Tails"])
        precondition(RollMode.roulette.outcomes(in: .en) == ["Yes", "No"])
        for mode in RollMode.allCases {
            precondition(mode.outcomes(in: .en).indices == mode.outcomes.indices)
            precondition(mode.title(in: .en) != mode.title(in: .ru))
            precondition(mode.buttonTitle(in: .en) != mode.buttonTitle(in: .ru))
        }
        precondition(RollMode.die.outcomes(in: .en) == RollMode.die.outcomes(in: .ru))
        precondition(RollMode.die.widgetArtworkName(index: 3, language: .en) == "roll-die-3")
        precondition(RollMode.coin.widgetArtworkName(index: 0, language: .en) == "roll-coin-0-en")
        precondition(RollMode.roulette.wheelStop(after: 0, index: 1).truncatingRemainder(dividingBy: 360) == 315)
        print("Russian and English labels, outcome order and shared die artwork verified.")
    }
}

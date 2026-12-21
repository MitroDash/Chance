import Foundation

@main
struct WidgetAllModesChecks {
    static func main() {
        let start = Date(timeIntervalSince1970: 10_000)
        for mode in RollMode.allCases {
            for candidate in mode.outcomes.indices {
                for offset in 0..<(mode.outcomes.count - 1) {
                    var previous: SavedRoll?
                    for sequence in 1...9 {
                        let roll = SavedRoll.make(mode: mode, candidate: candidate, previous: previous,
                                                  now: start, alternate: offset)
                        precondition(roll.visible(at: start.addingTimeInterval(14.999)))
                        precondition(!roll.visible(at: start.addingTimeInterval(15)))
                        precondition(roll.motionStep == sequence)
                        if sequence.isMultiple(of: 4) {
                            precondition(roll.index == (offset < candidate ? offset : offset + 1))
                        } else {
                            precondition(roll.index == candidate)
                        }
                        precondition((roll.streak ?? 0) <= 3)
                        previous = roll
                    }
                }
            }
        }
        print("All widget modes: forced alternatives, expiry, and motion on every roll passed.")
    }
}

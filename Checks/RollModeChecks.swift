import Foundation

@main
struct RollModeChecks {
    static func main() {
        let sizes = [20, 2, 6, 2]
        let rng = SystemRandomNumberGenerator()
        var generator = rng
        for (mode, size) in zip(RollMode.allCases, sizes) {
            precondition(mode.outcomes.count == size)
            precondition(Set(mode.outcomes).count == size)
            precondition(mode.symbol(for: -1) == mode.initialSymbol)
            precondition(mode.symbol(for: size) == mode.initialSymbol)
            for _ in 0..<2_000 {
                let index = mode.randomIndex(using: &generator)
                precondition(mode.outcomes.indices.contains(index))
                precondition(!mode.symbol(for: index).isEmpty)
            }
        }
        for initial in [0.0, 11.0, 360.0, 1970.0] {
            for index in 0..<2 {
                let stop = RollMode.roulette.wheelStop(after: initial, index: index)
                precondition(stop >= initial + 720)
                precondition(Int((360 - stop.truncatingRemainder(dividingBy: 360)) / 45) % 2 == index)
            }
        }
        precondition(RollMode.wheelPosition(from: 315, to: 1080, phase: 0.14) == 315)
        precondition(RollMode.wheelPosition(from: 315, to: 1080, phase: 1) == 1080)
        precondition(RollMode.wheelPosition(from: 315, to: 1080, phase: 0.5) > 315)
        for face in 1...6 {
            precondition(RollMode.diePips(face).count == face)
        }
        print("All four modes: outcome counts, symbol fallback, and draw bounds passed.")
    }
}

import Foundation

@main
struct WidgetRouletteChecks {
    static func main() throws {
        let t = Date(timeIntervalSince1970: 10_000)
        for candidate in 0..<2 {
            var previous: SavedRoll?
            for count in 0..<8 {
                let next = SavedRoll.make(mode: .roulette, candidate: candidate,
                                          previous: previous, now: t.addingTimeInterval(Double(count)))
                precondition(next.index == ([3, 7].contains(count) ? 1 - candidate : candidate))
                precondition((next.streak ?? 0) <= 3)
                let angle = next.wheelAngle!
                let sector = Int((360 - angle.truncatingRemainder(dividingBy: 360)) / 45) % 2
                precondition(sector == next.index)
                precondition(next.visible(at: t.addingTimeInterval(Double(count) + 14.999)))
                precondition(!next.visible(at: t.addingTimeInterval(Double(count) + 15)))
                previous = try JSONDecoder().decode(SavedRoll.self, from: JSONEncoder().encode(next))
            }
        }
        let old = Data("""
        {"index":1,"revision":"4ADB0746-B501-409C-B79F-9ABBAB3C6513","wheelAngle":315}
        """.utf8)
        let migrated = try JSONDecoder().decode(SavedRoll.self, from: old)
        precondition(SavedRoll.make(mode: .roulette, candidate: 1, previous: migrated, now: t).streak == 2)
        let coin = SavedRoll.make(mode: .coin, candidate: 1, previous: nil, now: t)
        precondition(coin.index == 1 && !coin.visible(at: t.addingTimeInterval(300)))
        print("Both sectors, three-repeat cap, 15-second expiry, legacy decode and other modes passed.")
    }
}

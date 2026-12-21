import AppIntents
import Foundation

extension RollMode {
    var widgetKind: String { "Zhrebi.Widget.\(rawValue)" }
}

struct WidgetRollIntent: AppIntent {
    static let title: LocalizedStringResource = "Бросить / Roll"
    static let openAppWhenRun = false
    static let isDiscoverable = false
    @available(iOS 26, macOS 26, *)
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Режим / Mode") var modeID: String

    init() {}
    init(mode: RollMode) { modeID = mode.rawValue }

    @MainActor func perform() async throws -> some IntentResult {
        guard let mode = RollMode(rawValue: modeID) else { return .result() }
        let defaults = UserDefaults.standard
        let previous = defaults.data(forKey: mode.widgetKind)
            .flatMap { try? JSONDecoder().decode(SavedRoll.self, from: $0) }
        let roll = SavedRoll.make(mode: mode, candidate: mode.randomIndex(),
                                 previous: previous, now: .now,
                                 alternate: Int.random(in: 0..<(mode.outcomes.count - 1)))
        let data = try JSONEncoder().encode(roll)
        defaults.set(data, forKey: mode.widgetKind)
        return .result()
    }
}

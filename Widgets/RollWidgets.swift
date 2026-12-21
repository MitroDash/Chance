import AppIntents
import Foundation
import SwiftUI
import WidgetKit

extension ChanceLanguage: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Язык / Language" }
    static var caseDisplayRepresentations: [Self: DisplayRepresentation] {
        [.ru: "Русский", .en: "English"]
    }
}

struct ChanceWidgetOptions: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Chance"
    @Parameter(title: "Язык / Language", default: .ru)
    var language: ChanceLanguage
}

private struct RollEntry: TimelineEntry {
    let date: Date
    var roll: SavedRoll? = nil
    var language: ChanceLanguage = .ru
}

private struct RollProvider: AppIntentTimelineProvider {
    let mode: RollMode

    func placeholder(in context: Context) -> RollEntry { .init(date: .now, language: SharedLanguagePreference.read() ?? .ru) }

    private func current(language: ChanceLanguage) -> RollEntry {
        guard let data = UserDefaults.standard.data(forKey: mode.widgetKind),
              let roll = try? JSONDecoder().decode(SavedRoll.self, from: data),
              mode.outcomes.indices.contains(roll.index)
        else { return .init(date: .now, language: language) }
        return .init(date: .now, roll: roll, language: language)
    }

    func snapshot(for configuration: ChanceWidgetOptions, in context: Context) async -> RollEntry {
        let language = SharedLanguagePreference.read() ?? configuration.language
        return context.isPreview
            ? .init(date: .now, roll: SavedRoll(index: 0, revision: UUID()), language: language)
            : current(language: language)
    }

    func timeline(for configuration: ChanceWidgetOptions, in context: Context) async -> Timeline<RollEntry> {
        let language = SharedLanguagePreference.read() ?? configuration.language
        let now = current(language: language)
        var entries = [now]
        if let roll = now.roll, let expiresAt = roll.expiresAt, expiresAt > now.date {
            entries.append(.init(date: expiresAt, roll: roll, language: language))
        }
        return Timeline(entries: entries, policy: .never)
    }
}

private struct RollWidgetView: View {
    let mode: RollMode
    let entry: RollEntry
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var index: Int? {
        guard let roll = entry.roll, roll.visible(at: entry.date) else { return nil }
        return roll.index
    }
    private var result: String? { index.map { mode.outcomes(in: entry.language)[$0] } }

    var body: some View {
        VStack(spacing: 5) {
            Text(mode.title(in: entry.language))
                .font(.caption.weight(.semibold))
            artwork
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .invalidatableContent()
            Text(result ?? " ")
                .font(.subheadline.weight(.semibold))
                .lineLimit(mode == .ball ? 2 : 1)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.80)
                .contentTransition(mode == .die && !reduceMotion ? .numericText() : .opacity)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
        .overlay {
            Button(intent: WidgetRollIntent(mode: mode)) {
                Rectangle()
                    .fill(Color.white.opacity(0.035))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(Text(result.map { "\(mode.title(in: entry.language)), \($0)" } ?? mode.title(in: entry.language)))
            .accessibilityHint(Text(entry.language.pick("Получить новый результат", "Get a new result")))
        }
        .containerBackground(for: .widget) { Color.clear }
    }
    private func fullColor(_ name: String) -> some View {
        let image = Image(name).resizable()
        return Group {
            if #available(iOS 18, *) {
                image.widgetAccentedRenderingMode(.fullColor)
            } else {
                image
            }
        }
    }

    @ViewBuilder private var artwork: some View {
        if mode == .roulette {
            let stop = entry.roll?.wheelAngle ?? (index == 1 ? 315.0 : 0.0)
            ZStack {
                fullColor("wheel-lever")
                    .id(entry.roll?.revision)
                    .transition(.asymmetric(
                        insertion: motion(angle: 44, anchor: UnitPoint(x: 0.85, y: 0.64)),
                        removal: .opacity))
                    .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.63),
                               value: entry.roll?.revision)
                fullColor("wheel-frame")
                fullColor(entry.language.pick("wheel-rotor", "wheel-rotor-en"))
                    .rotationEffect(.degrees(stop), anchor: UnitPoint(x: 0.46, y: 0.525))
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.86).delay(0.10), value: stop)
                fullColor("wheel-pointer").opacity(index == nil ? 0 : 1)
            }
            .aspectRatio(1, contentMode: .fit)
        } else {
            let step = entry.roll?.motionStep ?? 0
            let side = step == 0 ? 0.0 : (step.isMultiple(of: 2) ? -1.0 : 1.0)
            let tilt = mode == .ball ? 8 * side : (mode == .coin ? 8 * side : 720 * Double(step))
            let shift = mode == .ball ? 4.0 * side : 0
            fullColor(mode.widgetArtworkName(index: index, language: entry.language))
                .aspectRatio(1, contentMode: .fit)
                .rotation3DEffect(.degrees(reduceMotion || mode != .coin ? 0 : 1080 * Double(step)),
                                  axis: (x: 1, y: 0, z: 0))
                .rotationEffect(.degrees(reduceMotion ? 0 : tilt))
                .offset(x: reduceMotion ? 0 : shift)
                .animation(reduceMotion ? nil : rollAnimation, value: step)
        }
    }

    private var rollAnimation: Animation {
        switch mode {
        case .ball: .spring(response: 0.33, dampingFraction: 0.25)
        case .coin: .easeOut(duration: 0.70)
        case .die: .easeOut(duration: 0.62)
        case .roulette: .easeOut(duration: 0.86)
        }
    }

    private func motion(angle: Double, lift: CGFloat = 0, anchor: UnitPoint = .center) -> AnyTransition {
        .modifier(active: ObjectMotion(angle: angle, lift: lift, anchor: anchor),
                  identity: ObjectMotion(anchor: anchor))
    }
}

private struct ObjectMotion: ViewModifier {
    var angle = 0.0
    var yaw = 0.0
    var lift: CGFloat = 0
    var anchor: UnitPoint = .center

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(yaw), axis: (x: 0, y: 1, z: 0))
            .rotationEffect(.degrees(angle), anchor: anchor)
            .offset(y: lift)
    }
}

private protocol WidgetMode {
    static var value: RollMode { get }
}
private enum BallMode: WidgetMode { static let value: RollMode = .ball }
private enum CoinMode: WidgetMode { static let value: RollMode = .coin }
private enum DieMode: WidgetMode { static let value: RollMode = .die }
private enum RouletteMode: WidgetMode { static let value: RollMode = .roulette }

private struct RollWidget<Mode: WidgetMode>: Widget {
    private var mode: RollMode { Mode.value }

    var body: some WidgetConfiguration {
        let gallery: ChanceLanguage = Locale.preferredLanguages.first?.hasPrefix("ru") == true ? .ru : .en
        return AppIntentConfiguration(kind: mode.widgetKind, intent: ChanceWidgetOptions.self,
                                      provider: RollProvider(mode: mode)) { entry in
            RollWidgetView(mode: mode, entry: entry)
        }
        .configurationDisplayName(Text(mode.title(in: gallery)))
        .description(Text(gallery.pick("Случайный результат по нажатию.", "Tap for a random result.")))
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

@main
struct RollWidgetBundle: WidgetBundle {
    var body: some Widget {
        RollWidget<BallMode>()
        RollWidget<CoinMode>()
        RollWidget<DieMode>()
        RollWidget<RouletteMode>()
    }
}

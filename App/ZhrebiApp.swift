import SwiftUI
import UIKit
import WidgetKit

@main
struct ZhrebiApp: App {
    var body: some Scene {
        WindowGroup { RollScreen() }
    }
}

private struct RollScreen: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("chance.language") private var language: ChanceLanguage = .ru
    @State private var mode: RollMode = .coin
    @State private var shown: Int?
    @State private var turns = 0.0
    @State private var progress = 1.0
    @State private var wheelStart = 0.0
    @State private var previous: Int?
    @State private var pending: Int?
    @State private var moving = false
    @State private var languageSyncFailed = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 6) {
                    Text("Chance").font(.system(.largeTitle, design: .serif, weight: .bold))
                    Text(language.pick("Когда оба варианта хороши", "When either choice is good")).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                Picker(language.pick("Что бросаем", "Decision tool"), selection: $mode) {
                    ForEach(RollMode.allCases, id: \.self) {
                        Text($0.title(in: language)).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .disabled(moving)
                .onChange(of: mode) { _, _ in
                    shown = nil
                    turns = 0
                    wheelStart = 0
                    progress = 1
                    previous = nil
                    pending = nil
                }

                Button(action: roll) {
                    RollArt(mode: mode, index: pending ?? shown,
                            previous: moving ? previous : shown,
                            progress: progress, wheelAngle: turns, wheelStart: wheelStart, language: language)
                        .frame(width: 192, height: 192)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(buttonTitle)
                .padding(.vertical, 8)

                VStack(spacing: 7) {
                    Text(shown.map { mode.outcomes(in: language)[$0] } ?? language.pick("Доверься случаю", "Leave it to Chance"))
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .multilineTextAlignment(.center)
                        .contentTransition(.numericText())
                        .accessibilityAddTraits(.updatesFrequently)
                    if mode == .coin, let shown {
                        Text(shown == 0 ? language.pick("Чётное", "Even") : language.pick("Нечётное", "Odd"))
                            .foregroundStyle(.secondary)
                    }
                    if mode == .ball {
                        Text(language.pick("Нажми или встряхни iPhone", "Tap or shake your iPhone"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Button(action: roll) {
                    Label(moving ? language.pick("Крутим…", "Rolling…") : buttonTitle, systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(Color(red: 0.36, green: 0.21, blue: 0.66))
                .disabled(moving)

                VStack(alignment: .leading, spacing: 7) {
                    Label(language.pick("Язык", "Language"), systemImage: "globe")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Picker(language.pick("Язык", "Language"), selection: $language) {
                        ForEach(ChanceLanguage.allCases, id: \.self) {
                            Text($0.name).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    if languageSyncFailed {
                        Text(language.pick("Не удалось обновить язык виджетов.",
                                           "Could not update the widget language."))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(25)
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity)
        }
        .onAppear { syncWidgetLanguage() }
        .onChange(of: language) { _, _ in syncWidgetLanguage() }
        .background {
            RadialGradient(colors: [.purple.opacity(0.20), .clear],
                           center: .topTrailing, startRadius: 1, endRadius: 450)
                .ignoresSafeArea()
        }
        .background {
            ShakeListener(enabled: mode == .ball) { roll() }
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }

    private func syncWidgetLanguage() {
        guard SharedLanguagePreference.read() != language else {
            languageSyncFailed = false
            return
        }
        let status = SharedLanguagePreference.write(language)
        languageSyncFailed = status != 0
        if status == 0 { WidgetCenter.shared.reloadAllTimelines() }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--chance-check-language-sync") {
            print("CHANCE_LANGUAGE_SYNC_STATUS=\(status)")
        }
        #endif
    }

    private var buttonTitle: String { mode.buttonTitle(in: language) }

    private func roll() {
        guard !moving else { return }
        let next = mode.randomIndex()
        let stop = mode == .roulette ? mode.wheelStop(after: turns, index: next) : 0
        if reduceMotion {
            wheelStart = stop
            turns = stop
            shown = next
            return
        }

        previous = shown ?? 0
        pending = next
        progress = 0
        wheelStart = turns
        turns = stop
        moving = true
        let duration = mode == .roulette ? 1.65 : (mode == .ball ? 1.12 : 0.95)
        Task { @MainActor in
            // Let SwiftUI render the unanimated start before beginning the roll.
            try? await Task.sleep(for: .milliseconds(34))
            let curve: Animation = mode == .roulette ? .linear(duration: duration)
                : .timingCurve(0.19, 0.61, 0.24, 1, duration: duration)
            withAnimation(curve) { progress = 1 } completion: {
                shown = next
                pending = nil
                moving = false
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
        }
    }
}

private struct ShakeListener: UIViewRepresentable {
    let enabled: Bool
    let onShake: () -> Void

    func makeUIView(context: Context) -> ShakeView { ShakeView() }

    func updateUIView(_ view: ShakeView, context: Context) {
        view.callback = enabled ? onShake : nil
        view.refreshResponder()
    }

    final class ShakeView: UIView {
        var callback: (() -> Void)?
        override var canBecomeFirstResponder: Bool { callback != nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            refreshResponder()
        }

        func refreshResponder() {
            if callback != nil, window != nil, !isFirstResponder {
                becomeFirstResponder()
            } else if callback == nil, isFirstResponder {
                resignFirstResponder()
            }
        }

        override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
            if motion == .motionShake { callback?() }
            else { super.motionEnded(motion, with: event) }
        }
    }
}

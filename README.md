# Chance

A small, offline iPhone app for leaving a decision to chance. Flip a coin, roll a six-sided die, spin a Yes/No wheel, or ask a magic ball with 20 classic responses. The app and four interactive Home Screen widgets support English and Russian.

- Tap the artwork in a widget for a new result without opening the app.
- The in-app language switch also updates widgets. iOS may refresh the Home Screen asynchronously.
- All four modes choose results on the device and cap consecutive identical results at three. Widgets try to clear the display after about 15 seconds; WidgetKit controls the actual refresh time.
- No account, network calls, ads, purchases or betting. The ball is for fun; its positive and negative replies are not equally numerous.

## Widget previews / Виджеты

<img src="docs/screenshots/chance-widgets-en.jpg" alt="Four Chance widgets in English: coin showing Heads, die showing six, magic ball saying Yes, definitely, and roulette showing No" width="350">
<img src="docs/screenshots/chance-widgets-ru.jpg" alt="Четыре виджета Chance на русском: монета показывает орла, кубик — шестёрку, шар — «Определённо да», рулетка — «Нет»" width="350">

Chance widget previews rendered in the iPhone Simulator with sample results. / Предпросмотры виджетов Chance в симуляторе iPhone с примерами результатов.

## App screenshots / Скриншоты

<img src="docs/screenshots/chance-coin.jpg" alt="Chance coin screen / Монетка в Chance" width="220">
<img src="docs/screenshots/chance-die.jpg" alt="Chance die showing six / Кубик: выпала шестёрка" width="220">
<img src="docs/screenshots/chance-wheel.jpg" alt="Chance Yes/No wheel / Рулетка «Да/Нет»" width="220">

Captured in the iPhone Simulator. / Снято в симуляторе iPhone.

## Run on iPhone

This repository contains the source code, not a ready-to-install App Store app.

1. On a Mac with Xcode 26 or newer, open `Zhrebi.xcodeproj` and select the **Zhrebi** scheme. The deployment target is iOS 17 or newer.
2. Choose an iPhone simulator for a first look. For a physical iPhone, add your Apple Account in Xcode and select the **same** team for the **Zhrebi** app and **ZhrebiWidgets** extension in **Signing & Capabilities**.
3. For a physical build, replace the placeholder `org.example.chance` in the project-level `CHANCE_BUNDLE_ID` setting (Debug and Release) with your own unique reverse-DNS identifier. The widget ID and the keychain group derive from it. Do not edit each target's bundle or keychain group independently.
4. Run on the iPhone and open Chance at least once. On the Home Screen, long-press, tap **Edit → Add Widget**, then find **Chance**. Add the four Small widgets individually; drag them onto one another if you want a stack.

The app and extension share just the selected language code using an on-device keychain access group. See [Apple's widget guide](https://support.apple.com/en-us/118610) and [Apple developer account basics](https://developer.apple.com/help/account/basics/about-your-developer-account/) for signing and installation details. This repository does not contain a signed binary, developer profile, or device settings.

## Tests

On a Mac with Xcode, from the project directory:

```sh
for check in RollModeChecks LocalizationChecks WidgetAllModesChecks WidgetRouletteChecks WidgetArtworkChecks; do
  swiftc Shared/RollMode.swift "Checks/$check.swift" -o "/tmp/chance-$check" || exit 1
  "/tmp/chance-$check" || exit 1
done
```

The original artwork is drawn in SwiftUI. To regenerate the transparent widget PNGs:

```sh
swiftc Shared/RollMode.swift Shared/RollArt.swift Checks/RenderWidgetArtwork.swift -o /tmp/chance-render
/tmp/chance-render
```

The [classic ball](https://www.museumofplay.org/toys/magic-8-ball/) and [8-gund](https://8-gund.com/) served as design references, not as artwork sources.

## Русский

**Chance** — офлайн-приложение для iPhone: монета, кубик, рулетка «Да/Нет» и магический шар с 20 классическими ответами. Все четыре виджета работают прямо с домашнего экрана. Язык меняется в самом Chance; iOS может обновить виджеты не сразу. Шар развлекательный: утвердительных ответов в нём больше, чем отрицательных.

Для установки откройте `Zhrebi.xcodeproj` на Mac в Xcode 26 или новее, выберите схему **Zhrebi**, а для физического iPhone — одну и ту же команду подписи для **Zhrebi** и **ZhrebiWidgets**. В настройках проекта **Debug** и **Release** замените `org.example.chance` в параметре `CHANCE_BUNDLE_ID` на свой уникальный идентификатор. Идентификатор виджета и общая группа для настройки языка обновятся автоматически. Запустите приложение на iPhone, затем добавьте виджеты **Chance** с домашнего экрана. Готового установщика в репозитории нет.

## Privacy and terms / Конфиденциальность и условия

[Privacy Policy / Политика конфиденциальности](PRIVACY.md) · [Terms of Use / Условия использования](TERMS.md)

## License

[MIT](LICENSE)

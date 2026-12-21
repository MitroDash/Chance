# Chance

An offline iPhone app for leaving a decision to chance. Flip a coin, roll a six-sided die, spin a Yes/No wheel, or ask a magic ball with 20 classic responses. The app and its four interactive Home Screen widgets support English and Russian.

- Tap the artwork in a widget for a new result without opening the app.
- The app's language setting also updates widgets. iOS may refresh them asynchronously.
- Results are picked on the device. The same outcome appears at most three times in a row. Widgets aim to clear the displayed result after about 15 seconds; iOS controls the refresh timing.
- No account, network calls, ads, purchases or betting. The magic ball is for fun, not an even Yes/No split.

## Install on iPhone

This is an Xcode project, not an App Store download or a signed installer.

1. Download or clone this repository on a Mac with Xcode 26 or newer. Open `Zhrebi.xcodeproj` and select the **Zhrebi** scheme. The deployment target is iOS 17 or newer.
2. For a real device, add your Apple Account in Xcode, then select the **same** team in **Signing & Capabilities** for both **Zhrebi** and **ZhrebiWidgets**.
3. In the project build settings, replace `org.example.chance` under `CHANCE_BUNDLE_ID` for Debug and Release with your own unique reverse-DNS identifier. The widget and shared language group derive from the same setting.
4. Connect your iPhone, select it as the run destination, and click **Run**. If the iPhone asks for trust or Developer Mode, follow its prompts. You can also try the app in an iPhone simulator.
5. Open Chance once. On the Home Screen, long-press, select **Edit → Add Widget**, and find **Chance**. Add the Small widgets individually or stack them by dragging one onto another.

## Русский

**Chance** — офлайн-приложение для iPhone: монета, кубик, рулетка «Да/Нет» и магический шар с 20 классическими ответами. Все четыре виджета работают прямо с домашнего экрана. Язык меняется в самом Chance; iOS может обновить виджеты не сразу.

**Установка:** скачайте исходники на Mac и откройте `Zhrebi.xcodeproj` в Xcode 26 или новее. Выберите схему **Zhrebi**. Для физического iPhone добавьте свой Apple Account и укажите одну команду подписи для **Zhrebi** и **ZhrebiWidgets**. В настройках проекта замените `org.example.chance` в параметре `CHANCE_BUNDLE_ID` на свой уникальный идентификатор в конфигурациях Debug и Release. Подключите iPhone, выберите его в Xcode и нажмите **Run**. Откройте Chance один раз, а затем добавьте виджеты через меню редактирования домашнего экрана.

Исходники распространяются по [лицензии MIT](LICENSE). Готового установщика в репозитории нет.

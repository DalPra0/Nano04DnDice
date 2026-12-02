# Dice & Dragons

[![App Store](https://img.shields.io/badge/App%20Store-Dice%20%26%20Dragons-0D96F6?style=for-the-badge&logo=appstore&logoColor=white)](https://apps.apple.com/br/app/dice-dragons/id6753774229)
![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS_17.6%2B-000000?style=for-the-badge&logo=apple&logoColor=white)
![SwiftData](https://img.shields.io/badge/SwiftData-0A84FF?style=for-the-badge&logo=apple&logoColor=white)
![License](https://img.shields.io/github/license/DalPra0/Nano04DnDice?style=for-the-badge)

A 3D dice roller for D&D and tabletop RPGs, published on the App Store. No ads, no subscriptions.

<p>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/ab/b6/72/abb6726d-a8e3-6207-91bc-e61dd7a30233/Frame_36.jpg/300x650bb.jpg" width="200" alt="Dice rolling screen"/>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/dd/7b/7c/dd7b7c75-491f-0cb9-5e61-e1b195fcea01/Frame_37.jpg/300x650bb.jpg" width="200" alt="Dice customization"/>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/90/2b/cc/902bcc4f-b739-7eef-9355-79cca0e90b8b/Frame_38.jpg/300x650bb.jpg" width="200" alt="Roll history"/>
</p>

## What it does
- 3D dice that tumble on screen; shake the phone to roll.
- d4 to d20, plus custom dice with up to 100 sides.
- D&D 5e mechanics: advantage/disadvantage, proficiency bonus, up to 20 dice at once.
- Campaign manager (campaigns, NPCs, inventory, initiative tracker), character sheets (attacks, spells, traits) and PDF export.
- AR dice view, Apple Watch app, widget and App Shortcuts.

## How it is built
The app is native SwiftUI with MVVM; the 3D die is a small web page rendered inside the app.

```text
Nano04DnDice/
  Models/        Campaign, Character, DiceType, DiceRollHistory, RollMode...
  ViewModels/    DiceRollerViewModel, NavigationState
  Managers/      ShakeDetector, AudioManager, PDFManager, ThemeManager,
                 SubscriptionManager, ARDiceCoordinator
  Views/         Campaign, Character, Components (incl. ThreeJSWebView)
  Resources/     ThreeJSScene.html
DnDiceWatchApp Watch App/   quick roll, history, complication
DnDiceWidget/               widget, control and live activity
Shared/                     RollDiceIntent (App Intent) and constants
Nano04DnDiceTests/          XCTest
```

- **Persistence:** SwiftData for campaigns, characters and roll history.
- **System integrations:** WidgetKit (widget, control, live activity), App Intents for Shortcuts, WatchKit, PDFKit for sheet export, and RealityKit/ARKit for the AR dice view.
- **Packages (Swift Package Manager):** [Inject](https://github.com/krzysztofzablocki/Inject) for hot reload while developing, and [RevenueCat](https://github.com/RevenueCat/purchases-ios-spm), which is linked but not in use: `SubscriptionManager` currently reports every user as Pro, which is why the app has no paywall.
- **Tests:** XCTest (`DiceRollerViewModelTests`, `DiceRollHistoryTests`, `DiceTypeTests`).

### The 3D die: Swift and Three.js talking
`ThreeJSWebView` hosts a `WKWebView` that loads `ThreeJSScene.html`, a single-file [Three.js](https://threejs.org) scene (r150) with one geometry per die shape.

1. Swift picks the result (`Int.random(in:)` in `DiceRollerViewModel`), so the number never depends on the animation.
2. It calls `startDiceRoll(n)` in the page with `evaluateJavaScript`.
3. The page spins the die for about 1.5 s with an eased rotation, lands on the number and reports back through a `WKScriptMessageHandler` (`diceRollComplete`).
4. Dice colors and materials are pushed the other way as JSON (`updateDiceTheme`).

I gave a talk about this pattern at the First NodeBR Curitiba (2025); the demo is in [DemoNodeBR](https://github.com/DalPra0/DemoNodeBR).

## Run it
Open `Nano04DnDice.xcodeproj` in Xcode, pick the `Nano04DnDice` scheme and run on a simulator. The 3D scene loads Three.js from a CDN, so the simulator needs internet access.

## Limits worth knowing
- The tumble is an eased rotation, not a physics simulation: the outcome comes from Swift, and the animation only presents it.
- Because Three.js comes from a CDN, the 3D die needs an internet connection.

## Author
Lucas Dal Pra Brascher · [dalpra0.dev](https://dalpra0.dev) · [LinkedIn](https://www.linkedin.com/in/lucas-dal-pra-2115692b6/)

## License
MIT. See [LICENSE](LICENSE).

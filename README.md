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
- D4 to D20, custom dice up to D100, and several dice at once.
- Advantage, disadvantage and proficiency bonus.
- Character sheets (skills, attacks, spells, spell slots, traits) with PDF export.
- Campaign manager: campaigns, NPCs, inventory and initiative tracker.
- Roll history and statistics, themes with custom colors and materials.
- AR D20, home screen widget and Siri shortcuts.
- Works offline; the interface is in English.

## How it is built
Native SwiftUI. The 3D die is a small web page rendered inside the app.

```text
Nano04DnDice/
  Models/        character, campaign, dice, themes, history, SwiftData store
  ViewModels/    DiceRollerViewModel
  Managers/      theme, audio, shake, PDF, AR coordinator and D20 face table
  Views/         roller, Campaign, Character, Components (incl. ThreeJSWebView)
  Resources/     ThreeJSScene.html, three.min.js, D20.usdz, audio, fonts
DnDiceWidget/               home screen widget
RollDiceIntent.swift        App Intents and App Group storage, shared with the widget
Nano04DnDiceTests/          XCTest
DnDiceWatchApp Watch App/   not shipped: it doesn't sync with the phone yet
```

- **Persistence:** see [PERSISTENCE_STRATEGY.md](PERSISTENCE_STRATEGY.md).
- **Packages:** only [Inject](https://github.com/krzysztofzablocki/Inject), for hot reload while developing.

### The 3D die: Swift and Three.js talking
`ThreeJSWebView` hosts a `WKWebView` that loads `ThreeJSScene.html` and the bundled [Three.js](https://threejs.org) r150.

1. Swift picks the result (`Int.random(in:)` in `DiceRollerViewModel`), so the number never depends on the animation.
2. It calls `startDiceRoll(n)` in the page with `evaluateJavaScript`.
3. The page spins the die and reports back through a `WKScriptMessageHandler` (`diceRollComplete`).
4. Dice colors and materials are pushed the other way as JSON (`updateDiceTheme`).

I gave a talk about this pattern at the First NodeBR Curitiba (2025); the demo is in [DemoNodeBR](https://github.com/DalPra0/DemoNodeBR).

## Run it
Open `Nano04DnDice.xcodeproj` in Xcode, pick the `Nano04DnDice` scheme and run on a simulator (iOS 17.6 or later). Run the tests with ⌘U.

## Limits worth knowing
- The tumble is an eased rotation, not a physics simulation: the outcome comes from Swift, and the number is drawn over the die.
- The AR view is D20 only and needs a real device.

## Author
Lucas Dal Pra Brascher · [dalpra0.dev](https://dalpra0.dev) · [LinkedIn](https://www.linkedin.com/in/lucas-dal-pra-2115692b6/)

## License
MIT. See [LICENSE](LICENSE).

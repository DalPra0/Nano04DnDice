# Dice & Dragons

[![App Store](https://img.shields.io/badge/App%20Store-Dice%20%26%20Dragons-0D96F6?style=for-the-badge&logo=appstore&logoColor=white)](https://apps.apple.com/br/app/dice-dragons/id6753774229)

A 3D dice roller for D&D and tabletop RPGs, published on the App Store. No ads, no subscriptions.

<p>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/ab/b6/72/abb6726d-a8e3-6207-91bc-e61dd7a30233/Frame_36.jpg/300x650bb.jpg" width="200" alt="Dice rolling screen"/>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/dd/7b/7c/dd7b7c75-491f-0cb9-5e61-e1b195fcea01/Frame_37.jpg/300x650bb.jpg" width="200" alt="Dice customization"/>
  <img src="https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/90/2b/cc/902bcc4f-b739-7eef-9355-79cca0e90b8b/Frame_38.jpg/300x650bb.jpg" width="200" alt="Roll history"/>
</p>

## What it does
- Realistic 3D dice with physics, shake to roll.
- d4 to d20, plus custom dice with up to 100 sides.
- D&D 5e mechanics: advantage/disadvantage, proficiency bonus, up to 20 dice at once.
- Campaign manager (campaigns, NPCs, inventory, initiative tracker), character sheets (attacks, spells, traits) and PDF export.
- AR dice view, Apple Watch app, widget and App Shortcuts.

## How it is built
- **Swift, SwiftUI and UIKit**, MVVM, Core Data for persistence.
- **3D dice:** Three.js running inside the app through **WebKit and JavaScriptCore**, so the physics engine is JavaScript and the app is native. I gave a talk about this at the First NodeBR Curitiba (2025); the demo is in [DemoNodeBR](https://github.com/DalPra0/DemoNodeBR).
- **Swift Package Manager:** Inject and RevenueCat.
- **Tests:** XCTest (`DiceRollerViewModelTests`, `DiceRollHistoryTests`, `DiceTypeTests`).
- Requires iOS 17.6 or later.

## Run it
Open `Nano04DnDice.xcodeproj` in Xcode, pick the `Nano04DnDice` scheme and run on a simulator.

## Author
Lucas Dal Pra Brascher · [dalpra0.dev](https://dalpra0.dev) · [LinkedIn](https://www.linkedin.com/in/lucas-dal-pra-2115692b6/)

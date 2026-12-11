# Mapa de telas, estado e fluxos (atualizado em 2026-12-11, depois da versão 2.0)

Feito à mão a partir do código; complementa o graph.html (que é estrutural).

## Telas

```mermaid
flowchart TD
  App[Nano04DnDiceApp] --> Roller{DiceRollerView}
  Roller -->|retrato e paisagem| P[TopButtonsView: temas, AR e menu]
  Roller --> Sheets[RollerSheets: todas as telas abaixo]
  P --> Hist[DiceRollHistoryView]
  P --> Stats[DetailedStatisticsView]
  P --> Audio[AudioSettingsView]
  P --> Camp[CampaignManagerView]
  P --> Char[CharacterSheetView]
  P --> Themes[ThemesListView]
  P --> Forge[ThemeCustomizerView]
  P --> Custom[CustomDiceSheet]
  P --> Multi[MultipleDiceSheet]
  P --> AR[ARDiceView, fullScreen]
  Camp --> Lore[CAMPAIGNS: lista] --> EC[Add/Edit Campaign]
  Camp --> NPC[NPCs] --> EN[Add/Edit NPC]
  Camp --> Inv[Itens] --> EI[Add/Edit Item]
  Camp --> Ini[Iniciativa]
  Char --> Tabs[Stats / Skills / Combat / Spells / Info]
  Char --> Sel[CharacterSelectorSheet] --> Add[AddCharacterView]
  Char --> Edit[EditCharacterView]
  Char --> Share[ShareSheet PDF]
  Tabs -.callback de ataque ou magia.-> Roller
```

## Dados e integrações

```mermaid
flowchart LR
  subgraph App
    VM[DiceRollerViewModel] --> Bridge[ThreeJSWebView] --> JS[ThreeJSScene.html]
    VM --> HM[DiceRollHistoryManager]
    VM --> AM[AudioManager]
    TM[ThemeManager]
    AR[ARDiceCoordinator] --> D20[D20Faces]
    Views[Views de campanha e personagem]
  end
  Bridge -->|WKUserScript| Three[three.min.js no bundle]
  VM -.sem resposta em 3 s.-> VM
  Views -->|@Query| SD[(SwiftData no App Group)]
  HM --> UD[(UserDefaults.standard)]
  TM --> UD
  AM --> UD
  VM --> AG[(App Group UserDefaults)]
  Intent[RollDiceIntent: Siri e Widget] --> AG
  AG --> Widget
  AG -->|rolagens pendentes| HM
  Watch[Watch App: fora da versão 2.0] -.-> WAG[(dados só no relógio)]
  Old[(UserDefaults de builds de desenvolvimento: campaigns, npcs, inventory, playerCharacters)] -.sem migração; a loja 1.0 nunca gravou isso.-> SD
  Loja[(Versão 1.0 da loja: savedThemes e currentTheme)] -->|mesmas chaves e formato| UD
```

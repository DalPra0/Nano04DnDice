# Mapa de telas, estado e fluxos (atualizado em 2026-12-11, depois da Fase 1)

Feito à mão a partir do código; complementa o graph.html (que é estrutural).

## Telas

```mermaid
flowchart TD
  App[Nano04DnDiceApp] --> Roller{DiceRollerView: sheets presas no body}
  Roller -->|retrato| P[portraitView: menu e botões]
  Roller -->|paisagem| L[DiceRollerLandscapeView: toque no dado rola; sem menu]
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
  Camp --> Lore[Lista de campanhas] --> EC[Add/Edit Campaign]
  Camp --> NPC[NPCs] --> EN[Add/Edit NPC]
  Camp --> Inv[Itens] --> EI[Add/Edit Item]
  Camp --> Ini[Iniciativa]
  Char --> Tabs[Stats / Skills / Combat / Spells / Info]
  Char --> Sel[CharacterSelectorSheet] --> Add[AddCharacterView]
  Char --> Edit[EditCharacterView]
  Char --> Share[ShareSheet PDF]
  Tabs -.NotificationCenter RollAttack.-> Roller
```

## Dados e integrações

```mermaid
flowchart LR
  subgraph App
    VM[DiceRollerViewModel] --> Bridge[ThreeJSWebView] --> JS[ThreeJSScene.html]
    VM --> HM[DiceRollHistoryManager]
    VM --> AM[AudioManager]
    TM[ThemeManager]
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
  Watch[Watch App] --> WAG[(App Group local do relógio: não sincroniza)]
  Old[(UserDefaults de builds de desenvolvimento: campaigns, npcs, inventory, playerCharacters)] -.sem migração; a loja 1.0 nunca gravou isso.-> SD
  Loja[(Versão 1.0 da loja: savedThemes e currentTheme)] -->|mesmas chaves e formato| UD
```

# Atualização do Dice & Dragons na App Store: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publicar uma atualização do Dice & Dragons que não perde nada de quem tem a 1.0, corrige tudo o que a auditoria achou e passa na revisão da Apple.

**Architecture:** Manter a estrutura atual (SwiftUI, SwiftData, `UserDefaults` para temas e histórico) e corrigir no lugar. Regras viram funções pequenas e testáveis nos modelos e no view model; o que está quebrado e não existia na 1.0 é consertado ou cortado.

**Tech Stack:** SwiftUI, SwiftData, WKWebView + Three.js embutido, RealityKit/ARKit, App Intents, WidgetKit, PDFKit, XCTest, Xcode 27.2.

**Spec:** [docs/superpowers/specs/2026-12-11-auditoria.md](../specs/2026-12-11-auditoria.md)

## Global Constraints

- Versão mínima do app: iOS 17.6. Nada de API mais nova sem `#available`.
- Bundle id `dalpra.Nano04DnDice`; App Group `group.com.DalPra.DiceAndDragons`. Não mudam.
- Chaves de `UserDefaults` da 1.0 (`savedThemes`, `currentTheme`) e o formato JSON de `DiceCustomization` não mudam: campo sem uso perde o controle na tela, mas fica no modelo.
- Casos de enums gravados em disco (`SoundType`, `RollMode`, `DiceTexture`, `BackgroundType`) não são removidos.
- Nenhuma dependência nova.
- Interface em inglês nesta versão (a loja só declara inglês).
- O projeto usa pastas sincronizadas: arquivo novo dentro de uma pasta do target entra sozinho no build.
- Trabalhar na branch `release/2.0`; rodar `/verify` logo antes de cada commit de código.
- Comando de teste (daqui em diante, `TEST`): `xcodebuild test -project Nano04DnDice.xcodeproj -scheme Nano04DnDice -destination 'platform=iOS Simulator,name=iPhone 17'`. Para uma classe: `TEST -only-testing:Nano04DnDiceTests/<Classe>`.
- Todo teste usa `UserDefaults(suiteName:)` próprio ou SwiftData em memória; nunca os dados do simulador.

## Review Focus

1. Quem atualiza da 1.0 com temas próprios salvos: todos continuam lá e o tema atual continua aplicado (Tasks 1 e 19).
2. Chacoalhar o aparelho com uma tela aberta: nada rola por trás (Task 11).
3. Personagem com `spellSlots` nulo ou com menos de 9 posições: editar não trava o app (Task 9).
4. Dano digitado errado (`""`, `"d8"`, `"1d"`, `"abc"`, `"100d1000"`): botão de dano desabilitado, sem crash (Task 10).
5. Banco SwiftData que não abre: o app abre, avisa e não apaga o arquivo (Task 2).

---

## O que mudou desde a auditoria

### Versão publicada (consultada em 2026-12-11)

| Item | Valor |
|---|---|
| Nome e id | Dice & Dragons, `6753774229` ([página](https://apps.apple.com/br/app/dice-dragons/id6753774229)) |
| Versão | 1.0, de 2025-11-13, a única já publicada |
| Preço, categoria, idioma | grátis, Utilitários, só inglês, iPhone e iPad |
| Commit equivalente | `3f3f26f` (2025-10-15), build 4, sem Watch |
| Dados gravados por ela | só `savedThemes` e `currentTheme` em `UserDefaults.standard` |

### Correções à auditoria

1. **"Risco de perda de dados" não vale para quem baixou da loja.** Campanhas, personagens, NPCs, itens e histórico nasceram depois da 1.0. Testado no simulador: 1.0 com tema Cyberpunk, build atual por cima, tema preservado. Só builds de desenvolvimento ou TestFlight antigos teriam dados em `UserDefaults` sem migração.
2. **Sons de crítico e falha funcionam** (o app toca `success_chime` e `failure_drone`). Mudas são apenas as linhas "Critical Hit" e "Fumble" da tela de áudio.
3. **A ficha oficial da Wizards está no pacote, mas inalcançável:** `PDFShareSheet` nunca é criada. Remover não tira nenhuma função.

### Achados novos

| Achado | Gravidade | Task |
|---|---|---|
| Projeto ainda em 1.0 (4), igual à loja: o upload será recusado | Crítico | 18 |
| `DetailedStatisticsView.swift:213-216`: o compilador avisa que pode travar abaixo do iOS 26 | Crítico | 12 |
| O dado 3D perdeu o número e as arestas douradas que a 1.0 mostra; o D10 virou um cone | Alto | 7 |
| O dado abre azul qualquer que seja o tema (o tema só é enviado antes de a cena carregar) | Médio | 7 |
| ~~O stepper de proficiência do editor de temas não tem efeito~~ (errado: o editor nunca teve esse controle; corrigido na execução) | — | 8 |
| Botão CONTINUE cortado no rodapé em retrato | Médio | 12 |
| Rodar os testes apaga o histórico de rolagens do simulador | Médio | 1 |
| Descrição da loja promete o que o app não faz (imagem de fundo própria, partículas, 11 fontes, "compre uma vez" num app grátis) | Alto | 21 |

## Decisões que o plano assume

Mude aqui antes de executar; cada linha diz o que ela afeta.

| # | Decisão | Motivo | Afeta |
|---|---|---|---|
| D1 | **Não** migrar temas, histórico e áudio para SwiftData (o roadmap pedia) | a 1.0 só tem temas, que já funcionam; migrar só cria risco | 1, 2 |
| D2 | Manter a AR e corrigir o número | está publicada na 1.0 | 16 |
| D3 | Tirar o Watch desta versão (código fica no repositório) | não sincroniza, sem ícone, complication não registrada, nunca publicado | 18 |
| D4 | Completar ataques, magias, traços, perícias e espaços de magia com editores simples | é o principal conteúdo novo da atualização | 9, 10 |
| D5 | Cor do número, fonte e borda passam a valer no dado; imagem, partículas, tipo de fundo e proficiência por tema perdem o controle | os três primeiros saem de graça com a Task 7 | 7, 8 |
| D6 | Remover a ficha oficial e tirar "D&D" de nomes dentro do app | propriedade intelectual; **confirme o nome da loja com quem entende de marca** | 19 |
| D7 | Só inglês; remover o `pt-BR.lproj` parcial | evita interface misturada; português fica para depois | 14 |
| D8 | Versão 2.0, build 5 | campanhas e fichas são um app bem maior que a 1.0 | 18 |
| D9 | O número volta sobreposto ao dado, como na 1.0, e **não** pintado em cada face | a auditoria apontou faces sem número; texturizar D4 a D100 é um projeto à parte | 7 |

## Fase 1: estabilização (feita, falta commitar)

- [x] RevenueCat removido; o app compila no Xcode 27.2.
- [x] Target `Nano04DnDiceTests` criado; 40 testes, 0 falhas.
- [x] Three.js embutido; falha de carregamento termina a rolagem em 3 s.
- [x] Rolagem em paisagem, edição de personagem e telas ao girar corrigidas.
- [x] Crítico e falha do view model calculados sobre o dado, sem o bônus.
- [x] Build Release verificado em 2026-12-11 (6 avisos, todos em `DetailedStatisticsView`).

Não verificado: aparelho real, AR, Watch, widget, iPad, rede desligada de verdade, upload. Tudo isso está na Task 22.
O `three.min.js` embutido é o formato antigo da biblioteca (removido a partir da r160): fica fixo em 0.150.0.

---

### Task 0: Commitar a Fase 1 e o conserto do graphify

**Files:** os já modificados, mais `.gitignore`, `.graphifyignore`, `scripts/graph.py`, `graphify-out/FLOW_MAP.md`, `docs/superpowers/`.

- [ ] **Step 1:** `git switch -c release/2.0`
- [ ] **Step 2:** Rodar `TEST`. Esperado: `** TEST SUCCEEDED **`, 40 testes.
- [ ] **Step 3:** Rodar `/verify` e commitar em dois commits: `fix: estabiliza build, paisagem, edição e dado offline` (código e testes) e `chore: grafo sem imports de framework e plano da atualização`.

## Fase 2: dados e regras

### Task 1: Isolar os testes e travar a compatibilidade com a 1.0

**Files:**
- Modify: `Nano04DnDice/Models/DiceRollHistory*.swift` (o que declara `DiceRollHistoryManager`), `Nano04DnDice/Managers/ThemeManager.swift`, `Nano04DnDice/ViewModels/DiceRollerViewModel.swift`, `Nano04DnDiceTests/DiceRollHistoryTests.swift`, `Nano04DnDiceTests/DiceRollerViewModelTests.swift`
- Test: Create `Nano04DnDiceTests/UpgradeFromV1Tests.swift`

**Interfaces:**
- Produces: `DiceRollHistoryManager.init(defaults: UserDefaults = .standard)`, `ThemeManager.init(defaults: UserDefaults = .standard)`, `DiceRollerViewModel.init(history: DiceRollHistoryManager = .shared)`, helper de teste `makeDefaults() -> UserDefaults` (suite nova e limpa).

- [ ] **Step 1:** Gerar a fixture com o próprio formato da 1.0: copiar para o teste, como string literal, o JSON de um `DiceCustomization` codificado pelo código de `3f3f26f` (`git show 3f3f26f:Nano04DnDice/Models/DiceCustomization.swift`), com `name` "Meu Tema", `diceTexture` "metallic" e `proficiencyBonus` 3.
- [ ] **Step 2:** Escrever os testes:

```swift
func testThemeSavedByV1IsStillCurrentAfterUpgrade() {
    let defaults = makeDefaults()
    defaults.set(Data(v1ThemeJSON.utf8), forKey: "currentTheme")
    defaults.set(Data("[\(v1ThemeJSON)]".utf8), forKey: "savedThemes")
    let manager = ThemeManager(defaults: defaults)
    XCTAssertEqual(manager.currentTheme.name, "Meu Tema")
    XCTAssertEqual(manager.currentTheme.diceTexture, .metallic)
    XCTAssertEqual(manager.savedThemes.map(\.name), ["Meu Tema"])
}

func testHistoryUsesInjectedDefaults() {
    let defaults = makeDefaults()
    DiceRollHistoryManager(defaults: defaults).addRoll(DiceRollEntry(diceType: .d20, result: 7))
    XCTAssertEqual(DiceRollHistoryManager(defaults: defaults).history.map(\.result), [7])
}
```

- [ ] **Step 3:** `TEST -only-testing:Nano04DnDiceTests/UpgradeFromV1Tests`. Esperado: não compila (`init(defaults:)` não existe).
- [ ] **Step 4:** Implementar os três inicializadores e fazer os testes antigos usarem suite própria.
- [ ] **Step 5:** `TEST`. Esperado: 42 testes, 0 falhas. Rolar uma vez no app, rodar `TEST` de novo e conferir que a rolagem continua no histórico.
- [ ] **Step 6:** Commit `test: isola dados e garante temas da 1.0`.

### Task 2: Versionar o schema e abrir sem `fatalError`

**Files:**
- Create: `Nano04DnDice/Models/DiceStore.swift`
- Modify: `Nano04DnDice/Nano04DnDiceApp.swift`
- Test: Create `Nano04DnDiceTests/DiceStoreTests.swift`

**Interfaces:**
- Produces: `enum SchemaV1: VersionedSchema` (versão `1.0.0`; modelos `Campaign`, `NPC`, `InventoryItem`, `PlayerCharacter`), `enum DiceMigrationPlan: SchemaMigrationPlan` (só V1), `DiceStore.make(url: URL? = nil) -> (container: ModelContainer, loadFailed: Bool)`. `url == nil` usa a configuração atual (nome `DnDice`, App Group, `cloudKitDatabase: .none`).

- [ ] **Step 1:** Escrever o teste:

```swift
func testUnreadableStoreFallsBackToMemoryAndKeepsTheFile() throws {
    let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).store")
    try Data("not a database".utf8).write(to: url)
    let (container, loadFailed) = DiceStore.make(url: url)
    XCTAssertTrue(loadFailed)
    XCTAssertTrue(container.configurations.allSatisfy(\.isStoredInMemoryOnly))
    XCTAssertEqual(try Data(contentsOf: url), Data("not a database".utf8))
}
```

- [ ] **Step 2:** `TEST -only-testing:Nano04DnDiceTests/DiceStoreTests`. Esperado: não compila.
- [ ] **Step 3:** Implementar `DiceStore` e trocar o `fatalError` no app. Com `loadFailed`, mostrar um alerta: título "Your data couldn't be opened", mensagem "Nothing was deleted. Changes made now will not be saved."
- [ ] **Step 4:** `TEST`. Esperado: 0 falhas. Abrir no simulador por cima do build anterior com um personagem criado: ele continua lá.
- [ ] **Step 5:** Commit `fix: schema versionado e abertura sem fatalError`.

### Task 3: Regras de RPG (modificador, descanso curto, vantagem/desvantagem)

**Files:**
- Modify: `Nano04DnDice/Models/Character.swift:125,168`, `Nano04DnDice/Managers/PDFManager.swift:85`, `Nano04DnDice/Views/Character/Sheets/AddCharacterView.swift:132`, `Nano04DnDice/Views/Character/Components/AbilityScoreRow.swift:10`, `Nano04DnDice/Views/Character/Components/CharacterSkillsTabView.swift:49`, `Nano04DnDice/ViewModels/DiceRollerViewModel.swift:117-135`, `Nano04DnDice/Views/Components/DiceResultView.swift:30`
- Test: Create `Nano04DnDiceTests/RulesTests.swift`

**Interfaces:**
- Produces: `static func PlayerCharacter.modifier(for score: Int) -> Int` (a de instância passa a chamá-la); `static func DiceRollerViewModel.resolve(_ first: Int, _ second: Int, mode: RollMode) -> (kept: Int, discarded: Int)`. `secondResult` passa a significar o dado **descartado**.

- [ ] **Step 1:** Testes:

```swift
func testModifierRoundsDown() {
    for (score, expected) in [(1, -5), (7, -2), (8, -1), (9, -1), (10, 0), (11, 0), (30, 10)] {
        XCTAssertEqual(PlayerCharacter.modifier(for: score), expected, "score \(score)")
    }
}
func testShortRestNeverRemovesHitPoints() {
    let c = PlayerCharacter(name: "A", hitPoints: 5, maxHitPoints: 10)
    c.shortRest(healing: -3)
    XCTAssertEqual(c.hitPoints, 5)
}
func testAdvantageReportsTheDiscardedDie() {
    XCTAssertTrue(DiceRollerViewModel.resolve(17, 3, mode: .blessed) == (17, 3))
    XCTAssertTrue(DiceRollerViewModel.resolve(17, 3, mode: .cursed) == (3, 17))
    XCTAssertTrue(DiceRollerViewModel.resolve(9, 9, mode: .blessed) == (9, 9))
}
```

- [ ] **Step 2:** Rodar a classe. Esperado: não compila.
- [ ] **Step 3:** Implementar; as 4 cópias de `(x - 10) / 2` chamam `PlayerCharacter.modifier(for:)`. Em `DiceResultView`, mostrar o segundo valor riscado com o rótulo "Discarded".
- [ ] **Step 4:** `TEST` passa; `grep -rn "\- 10) / 2" Nano04DnDice` não retorna nada.
- [ ] **Step 5:** Commit `fix: modificadores, descanso curto e vantagem`.

### Task 4: Bônus de ataque vale só para aquela rolagem

**Files:**
- Modify: `Nano04DnDice/ViewModels/DiceRollerViewModel.swift`, `Nano04DnDice/Views/DiceRollerView.swift:87-97`, `Nano04DnDice/Views/Character/CharacterSheetView.swift`, `Nano04DnDice/Views/Character/Components/CharacterCombatTabView.swift:86`
- Test: `Nano04DnDiceTests/DiceRollerViewModelTests.swift`

**Interfaces:**
- Produces: `func rollAttack(bonus: Int)` no view model (ignorada se já está rolando; guarda `proficiencyBonus` e o restaura em `continueAfterResult()` e `selectDiceType(_:)`); `CharacterSheetView(onRollAttack: (Int) -> Void)`, repassado à aba de combate. A notificação `"RollAttack"` deixa de existir.

- [ ] **Step 1:** Testes:

```swift
func testAttackBonusDoesNotStick() {
    viewModel.proficiencyBonus = 2
    viewModel.rollAttack(bonus: 7)
    viewModel.finishRoll()
    XCTAssertTrue((8...27).contains(viewModel.result ?? 0))
    viewModel.continueAfterResult()
    XCTAssertEqual(viewModel.proficiencyBonus, 2)
}
func testAttackDuringARollIsIgnored() {
    viewModel.rollDice()
    viewModel.rollAttack(bonus: 7)
    XCTAssertEqual(viewModel.proficiencyBonus, 0)
}
```

- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar; `DiceRollerView` fecha a ficha e chama `rollAttack` após 0,5 s, como hoje.
- [ ] **Step 4:** `TEST` passa; `grep -rn "RollAttack\"" Nano04DnDice` vazio.
- [ ] **Step 5:** Commit `fix: bônus de ataque temporário`.

### Task 5: Uma só fonte para o App Group; widget e histórico corretos

**Files:**
- Modify: `RollDiceIntent.swift` (já compilado nos três targets), `DnDiceWidget/DnDiceWidget.swift`, `Nano04DnDice/ViewModels/DiceRollerViewModel.swift`, `Nano04DnDice/Nano04DnDiceApp.swift`, o arquivo de `DiceRollHistoryManager`
- Test: Create `Nano04DnDiceTests/AppGroupTests.swift`

**Interfaces:**
- Produces, em `RollDiceIntent.swift`:
  - `struct PendingRoll: Codable { let natural: Int; let sides: Int; let date: Date }`
  - `enum AppGroup` com `static let id = "group.com.DalPra.DiceAndDragons"`, `recordRoll(total: Int, natural: Int, sides: Int, defaults: UserDefaults?)` (grava `lastDiceResult`, `lastDiceNatural`, `lastDiceType` = `"D\(sides)"`, `lastRollDate` e recarrega os widgets), `addPending(_ roll: PendingRoll, defaults: UserDefaults?)`, `takePending(defaults: UserDefaults?) -> [PendingRoll]` (devolve e limpa, no máximo 50).
  - `DiceRollHistoryManager.importPending(_ rolls: [PendingRoll])`

- [ ] **Step 1:** Testes:

```swift
func testWidgetGetsTheNaturalDieSeparately() {
    let d = makeDefaults()
    AppGroup.recordRoll(total: 25, natural: 20, sides: 20, defaults: d)
    XCTAssertEqual(d.integer(forKey: "lastDiceResult"), 25)
    XCTAssertEqual(d.integer(forKey: "lastDiceNatural"), 20)
}
func testPendingRollsAreTakenOnce() {
    let d = makeDefaults()
    AppGroup.addPending(PendingRoll(natural: 4, sides: 6, date: .now), defaults: d)
    XCTAssertEqual(AppGroup.takePending(defaults: d).map(\.natural), [4])
    XCTAssertTrue(AppGroup.takePending(defaults: d).isEmpty)
}
func testMultipleDiceEnterHistory() {
    let history = DiceRollHistoryManager(defaults: makeDefaults())
    let vm = DiceRollerViewModel(history: history)
    vm.multipleDiceQuantity = 3
    vm.rollMultipleDice()
    XCTAssertEqual(history.history.count, 3)
}
```

- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar. Os dois intents chamam `recordRoll` e `addPending`; o app chama `importPending(takePending())` quando `scenePhase` vira `.active`; o widget usa `lastDiceNatural` (ou o resultado, se a chave faltar) para crítico e falha.
- [ ] **Step 4:** `TEST` passa; `grep -rn '"group.com' --include='*.swift' Nano04DnDice DnDiceWidget RollDiceIntent.swift` mostra só `RollDiceIntent.swift`.
- [ ] **Step 5:** Commit `fix: widget, Siri e rolagens múltiplas`.

### Task 6: Tipo de dado único e fim do código morto

**Files:**
- Modify: `Nano04DnDice/Models/DiceType.swift`, o arquivo de `DiceRollEntry`, `Nano04DnDiceApp.swift`, `DiceRollerViewModel.swift`, `CharacterSheetView.swift`, `TopButtonsView.swift`, `CampaignManagerView.swift`, `ThemeCustomizerView.swift`
- Delete: `Nano04DnDice/ContentView.swift`, `Views/Components/DiceBonusSheet.swift`, `Views/Campaign/Components/CampaignHeaderView.swift`, `Views/Character/Components/EditCharacterSections.swift`, `Managers/SubscriptionManager.swift`, `Nano04DnDice/Nano04DnDice.xcdatamodeld`, `Shared/`, `AppConstants.swift` (raiz), `DnDiceWatchApp Watch App/DiceComplication.swift`, `Nano04DnDice_backup_20251010_120631_pre_landscape.tar.gz`, `Nano04DnDice.xcodeproj/project.pbxproj.prepatch`, `buildServer.json`, `.vscode/settings.json`
- Test: `Nano04DnDiceTests/DiceTypeTests.swift`

**Interfaces:**
- Produces: `DiceType.init(sides: Int)` (4, 6, 8, 10, 12 e 20 viram os casos nomeados; o resto é `.custom`). `DiceTypeEntity` continua (o App Intents exige um `AppEnum`).

- [ ] **Step 1:** Teste:

```swift
func testInitBySides() {
    XCTAssertEqual(DiceType(sides: 20), .d20)
    XCTAssertEqual(DiceType(sides: 100), .custom(sides: 100))
}
```

- [ ] **Step 2:** Rodar `DiceTypeTests`. Esperado: não compila.
- [ ] **Step 3:** Implementar e usar no `init(from:)` de `DiceRollEntry`. Tirar `SubscriptionManager` e `isPro` (o brilho 1.5 no valor máximo passa a valer sempre).
- [ ] **Step 4:** Apagar a lista acima; `git rm -r --cached Nano04DnDice.xcodeproj/xcuserdata`. `PDFShareSheet` sai na Task 19.
- [ ] **Step 5:** `TEST` passa e `xcodebuild build -project Nano04DnDice.xcodeproj -scheme Nano04DnDice -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO` (daqui em diante, "build Release") dá `BUILD SUCCEEDED`.
- [ ] **Step 6:** Commit `refactor: remove código morto e unifica DiceType`.

## Fase 3: UI/UX

### Task 7: Devolver ao dado 3D o número, as arestas e o tema

**Files:**
- Modify: `Nano04DnDice/Resources/ThreeJSScene.html`, `Nano04DnDice/Views/Components/ThreeJSWebView.swift`, `Nano04DnDice/Views/Components/DiceDisplayView.swift`
- Test: `Nano04DnDiceTests/DiceSceneTests.swift`
- Referência: `git show 3f3f26f:Nano04DnDice/Views/Components/ThreeJSWebView.swift` (overlay `#numberDisplay`, `EdgesGeometry(geometry, 10)`, bipirâmide do D10)

**Interfaces:**
- Produces: `static ThreeJSWebView.configuration(handler: WKScriptMessageHandler) -> WKWebViewConfiguration`, `static ThreeJSWebView.sceneHTML(sides: Int) -> String?`; em JS, `showNumber(n)` escreve em `#numberDisplay` e `updateDiceTheme` aceita também `borderColor`, `numberColor`, `fontName`.

- [ ] **Step 1:** Teste que carrega a cena numa `WKWebView` com a configuração acima, espera o `didFinish` e avalia JS:

```swift
// após carregar com sides: 20
try await web.evaluateJavaScript("updateDiceTheme({faceColor:'#112233',borderColor:'#FF0000',numberColor:'#00FF00',texture:'standard',opacity:1}); showNumber(17)")
XCTAssertEqual(try await web.evaluateJavaScript("document.getElementById('numberDisplay').textContent") as? String, "17")
XCTAssertEqual(try await web.evaluateJavaScript("dice.material.color.getHexString()") as? String, "112233")
XCTAssertEqual(try await web.evaluateJavaScript("dice.children[0].material.color.getHexString()") as? String, "ff0000")
```

- [ ] **Step 2:** `TEST -only-testing:Nano04DnDiceTests/DiceSceneTests`. Esperado: falha (não há `#numberDisplay`).
- [ ] **Step 3:** Implementar. O coordinator guarda o tema atual e o reaplica no `didFinish` (conserta o dado azul na abertura e na troca de dado). A fonte do tema vai por `@font-face` com o arquivo do bundle. `DiceDisplayView` mostra `ProgressView` até a cena carregar.
- [ ] **Step 4:** Teste passa. No simulador, em D4 a D20, retrato e paisagem: número e arestas visíveis, cor do tema já na abertura; comparar com a 1.0.
- [ ] **Step 5:** Commit `fix: número, arestas e tema no dado 3D`.

### Task 8: Tirar controles que não fazem nada

**Files:**
- Modify: `Nano04DnDice/Views/ThemeCustomizerView.swift`, `Nano04DnDice/Views/AudioSettingsView.swift`, `Nano04DnDice/Managers/AudioManager.swift`
- Test: Create `Nano04DnDiceTests/AudioTests.swift`

**Interfaces:**
- Produces: `static SoundType.listed: [SoundType] = [.diceRoll, .successChime, .failureDrone]`; `displayName` de `.successChime` = "Critical Hit" e de `.failureDrone` = "Fumble".

- [ ] **Step 1:** Teste: para cada item de `SoundType.listed`, existe no `Bundle.main` um recurso `item.defaultFileName` com extensão `wav` ou `mp3`.
- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar. Na tela de áudio, listar só `listed` e remover o botão "Custom" com `showingSoundPicker`. No editor de temas, remover os controles de imagem, partículas, tipo de fundo e proficiência (os campos ficam no modelo).
- [ ] **Step 4:** `TEST` passa; no simulador os três sons tocam no botão de teste.
- [ ] **Step 5:** Commit `fix: remove opções sem efeito`.

### Task 9: Editar proficiências e espaços de magia

**Files:**
- Modify: `Nano04DnDice/Models/Character.swift`, `Views/Character/Sheets/EditCharacterView.swift`, `Views/Character/Components/CharacterSpellsTabView.swift:40-70`
- Test: Create `Nano04DnDiceTests/CharacterSheetTests.swift`

**Interfaces:**
- Produces: `func setSpellSlotTotal(_ total: Int, level: Int)` (nível 1...9; total 0...9; completa o array até 9; limita `used` ao total) e `func toggleSpellSlot(level: Int, index: Int)`.

- [ ] **Step 1:** Testes:

```swift
func testSlotsSurviveMissingOrShortArray() {
    let c = PlayerCharacter(name: "A")
    c.spellSlots = nil
    c.setSpellSlotTotal(3, level: 9)
    XCTAssertEqual(c.spellSlots?.count, 9)
    c.spellSlots = [SpellSlotStatus(total: 2, used: 2)]
    c.setSpellSlotTotal(1, level: 1)
    XCTAssertEqual(c.spellSlots?[0].used, 1)
    c.toggleSpellSlot(level: 5, index: 0) // total 0: não faz nada
    XCTAssertEqual(c.spellSlots?[4].used, 0)
}
```

- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar. Em `EditCharacterView`, seções "Skill Proficiencies" e "Saving Throws" (um `Toggle` por item) e "Spell Slots" (um `Stepper` por nível). A aba de magias usa `toggleSpellSlot` num `Button`, sem `!`.
- [ ] **Step 4:** `TEST` passa; no simulador, marcar uma perícia muda o modificador na aba Skills.
- [ ] **Step 5:** Commit `feat: edição de proficiências e espaços de magia`.

### Task 10: Editores de ataque, magia e traço, e rolagem de dano

**Files:**
- Create: `Views/Character/Sheets/AttackEditorView.swift`, `SpellEditorView.swift`, `TraitEditorView.swift`, `Models/DiceNotation.swift`
- Modify: `CharacterCombatTabView.swift:61`, `CharacterSpellsTabView.swift:79`, `CharacterInfoTabView.swift:34`, `Models/Character.swift`, `Models/MultipleDiceRoll.swift`, `DiceRollerViewModel.swift`, `CharacterSheetView.swift`, `DiceRollerView.swift`
- Test: `Nano04DnDiceTests/CharacterSheetTests.swift`

**Interfaces:**
- Consumes: o repasse de closure da Task 4.
- Produces:
  - `DiceNotation(_ text: String)?` com `quantity` (1...20) e `sides` (2...100).
  - `PlayerCharacter.upsert(_:)` para `CharacterAttack`, `CharacterSpell` e `CharacterTrait` (substitui pelo `id` ou acrescenta); `removeAttack(id:)`, `removeSpell(id:)`, `removeTrait(id:)`.
  - `MultipleDiceRoll.bonus: Int = 0` (`total` soma o bônus; `average` não).
  - `DiceRollerViewModel.rollDamage(_ notation: DiceNotation, bonus: Int)`; `CharacterSheetView(onRollDamage:)`.

- [ ] **Step 1:** Testes:

```swift
func testDiceNotation() {
    XCTAssertEqual(DiceNotation("2d6")?.quantity, 2)
    XCTAssertEqual(DiceNotation(" 1D8 ")?.sides, 8)
    for bad in ["", "d8", "1d", "abc", "0d6", "100d1000"] { XCTAssertNil(DiceNotation(bad), bad) }
}
func testUpsertEditsInPlace() {
    let c = PlayerCharacter(name: "A")
    var attack = CharacterAttack(name: "Longsword")
    c.upsert(attack); attack.name = "Axe"; c.upsert(attack)
    XCTAssertEqual(c.attacks?.map(\.name), ["Axe"])
    c.removeAttack(id: attack.id)
    XCTAssertEqual(c.attacks?.count, 0)
}
func testDamageTotalIncludesBonus() throws {
    viewModel.rollDamage(try XCTUnwrap(DiceNotation("2d6")), bonus: 3)
    let roll = try XCTUnwrap(viewModel.multipleDiceResult)
    XCTAssertEqual(roll.total, roll.results.reduce(0, +) + 3)
}
```

- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar. "+" abre o editor com os valores que hoje são criados fixos; salvar só no botão "Save"; tocar numa linha edita; "Delete" com confirmação. A linha de ataque ganha um botão com o dano (`"\(damageDice)+\(damageBonus)"`), desabilitado se `DiceNotation` for nulo.
- [ ] **Step 4:** `TEST` passa; no simulador criar, editar, rolar e apagar um de cada.
- [ ] **Step 5:** Commit `feat: editores de ataques, magias e traços`.

### Task 11: Confirmar exclusões e consertar o chacoalhar

**Files:**
- Modify: `CharacterSelectorSheet.swift:37`, `DiceRollHistoryView.swift:83`, `CampaignsListView.swift:24`, `CampaignNPCsListView.swift:20`, `CampaignInventoryListView.swift:49`, `Managers/ShakeDetector.swift:21-28`, `DiceRollerView.swift:80`, `DiceRollerViewModel.swift`
- Test: `Nano04DnDiceTests/DiceRollerViewModelTests.swift`

**Interfaces:**
- Produces: `var canRollFromShake: Bool` (falso se rolando, com resultado na tela ou com qualquer flag de `navigation` ligada).

- [ ] **Step 1:** Teste:

```swift
func testShakeIsIgnoredWhileAScreenIsOpen() {
    XCTAssertTrue(viewModel.canRollFromShake)
    viewModel.navigation.showCustomDice = true
    XCTAssertFalse(viewModel.canRollFromShake)
}
```

- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar. `ShakeViewModifier` usa `.onReceive(NotificationCenter.default.publisher(for:))` no lugar de `addObserver`. Os cinco apagamentos passam por `confirmationDialog` com "This action cannot be undone."; a campanha avisa também "NPCs and items will be deleted too."
- [ ] **Step 4:** `TEST` passa; no simulador (Device > Shake), abrir e fechar telas três vezes e chacoalhar rola uma vez só; cancelar cada exclusão mantém o item.
- [ ] **Step 5:** Commit `fix: confirmações e observador de shake`.

### Task 12: Defeitos visuais e telas que podem travar

**Files:**
- Modify: `Nano04DnDiceApp.swift`, `TopButtonsView.swift`, `DiceResultView.swift`, `DiceRollerLandscapeView.swift`, `CampaignManagerView.swift:47`, `Campaign.swift:145`, `InventoryItemRowView.swift:75`, `DetailedStatisticsView.swift:26,29,205-260`

- [ ] **Step 1:** Estatísticas: apagar o `if #available(iOS 16.0, *)` e o ramo `else` (o mínimo já é 17.6) e os dois `!` das linhas 26 e 29. Build Release: os 6 avisos somem.
- [ ] **Step 2:** Modo escuro: no root, `.preferredColorScheme(tema.backgroundColor.color.isLight ? .light : .dark)` e `.tint(tema.accentColor.color)`. Resolve cartões claros, botões azuis e os títulos invisíveis (ficha vazia e "Themes").
- [ ] **Step 3:** `TopButtonsView`: `HStack(alignment: .top, spacing: 16)`, para os botões da esquerda não saltarem.
- [ ] **Step 4:** Resultado em retrato: o botão CONTINUE inteiro visível em iPhone 17 e 17e: colocar o conteúdo num `ScrollView`.
- [ ] **Step 5:** Paisagem ganha o mesmo `TopButtonsView`; a aba "LORE" passa a "CAMPAIGNS"; `sword.fill` vira `figure.fencing`.
- [ ] **Step 6:** Capturar cada tela nos temas Classic e Light Mode, antes e depois. `TEST` passa.
- [ ] **Step 7:** Commit `fix: modo escuro, layout e estatísticas`.

### Task 13: Design system, APIs atuais e acoplamento

**Files:** views do app; Create `Nano04DnDice/Views/RollerSheets.swift`

- [ ] **Step 1:** Trocar os 34 `Color(hex: "#FFD700")` e literais `FFD700` de view por `DesignSystem.Colors.brandGold` (ficam: o modelo de temas e o widget).
- [ ] **Step 2:** `foregroundColor` → `foregroundStyle` (285) e `NavigationView` → `NavigationStack` (13). Verificação: os dois `grep` voltam vazios.
- [ ] **Step 3:** Mover a lista de sheets de `DiceRollerView` (depende de 21 arquivos) para um `ViewModifier` `rollerSheets(viewModel:theme:)`. `CharacterSheetView` (14) e `CampaignManagerView` (10) ficam: já se dividem em abas, e o `@Query` nas views é o padrão do SwiftData.
- [ ] **Step 4:** `TEST` passa; capturas iguais às da Task 12.
- [ ] **Step 5:** Commit `refactor: tokens, APIs atuais e sheets do rolador`.

### Task 14: Acessibilidade e idioma

**Files:** views do app, `Extensions/DesignSystem.swift`, `Resources/en.lproj`, `Resources/pt-BR.lproj`, `Views/ARDiceView.swift`, `DiceSelectorView.swift`, `DiceResultView.swift`

- [ ] **Step 1:** Rodar as skills `design:accessibility-review` e `impeccable` sobre o app; anexar os achados novos a este plano antes de corrigir.
- [ ] **Step 2:** Botão só com ícone ganha `accessibilityLabel`; os 7 `onTapGesture` que fazem ação viram `Button`.
- [ ] **Step 3:** Fontes do `DesignSystem` passam a `Font.custom(_:size:relativeTo:)` e as telas usam esses tokens (hoje 223 tamanhos fixos). Animações respeitam `accessibilityReduceMotion`.
- [ ] **Step 4:** Traduzir para inglês todos os textos em português (`ARDiceView`, rótulos do seletor e do resultado) e remover `pt-BR.lproj`. Verificação: `grep -rnE '"[^"]*([ãõçáéíóúâêô]|Dado|Toque|Fechar)[^"]*"' Nano04DnDice/Views` vazio.
- [ ] **Step 5:** No simulador, com a maior fonte de acessibilidade, nenhuma tela esconde um botão; com o Accessibility Inspector, zero elementos sem rótulo.
- [ ] **Step 6:** Commit `fix: acessibilidade e idioma`.

**Achados novos da Step 1 (accessibility-review + impeccable), corrigidos nesta task:**

| Sev. | Achado | Correção |
|---|---|---|
| P0 | Múltiplos dados: botão ROLL fora da tela em fonte grande, sem rolagem | conteúdo rola, botão fixo |
| P1 | 18 botões só com ícone sem rótulo | `accessibilityLabel` |
| P1 | Menu em fonte grande empurrava a tela para fora da largura | item encolhe em uma linha |
| P1 | Texto branco sobre cor de destaque clara (cerca de 1,4:1 no dourado) em 4 botões | `DiceCustomization.onAccent` |
| P2 | Título da ficha, abas e títulos de seção quebrando no meio da palavra | uma linha com `minimumScaleFactor` |
| P2 | Brilho em repetição ignorava Reduce Motion | não anima com Reduce Motion |

### Task 15: PDF completo

**Files:**
- Modify: `Nano04DnDice/Managers/PDFManager.swift`
- Test: Create `Nano04DnDiceTests/PDFTests.swift`

**Interfaces:**
- Consumes: `PlayerCharacter.modifier(for:)` (Task 3), `upsert` (Task 10).

- [ ] **Step 1:** Teste (`generateCharacterPDF(character:)` já devolve a URL):

```swift
func testPDFListsInitiativeAttacksAndSpells() throws {
    let c = PlayerCharacter(name: "A", dexterity: 14)
    c.upsert(CharacterAttack(name: "Longsword"))
    c.upsert(CharacterSpell(name: "Fire Bolt", level: 0))
    let url = try XCTUnwrap(PDFManager.shared.generateCharacterPDF(character: c))
    let text = try XCTUnwrap(PDFDocument(url: url)?.string)
    for expected in ["Initiative", "+2", "Longsword", "Fire Bolt"] { XCTAssertTrue(text.contains(expected), expected) }
}
```

- [ ] **Step 2:** Rodar. Esperado: falha em "Longsword".
- [ ] **Step 3:** Iniciativa = `dexModifier + initiative`; blocos "ATTACKS" e "SPELLS", abrindo nova página quando passar de y = 760.
- [ ] **Step 4:** Teste passa. **Step 5:** Commit `fix: PDF da ficha`.

### Task 16: Número certo na AR

**Files:**
- Create: `Nano04DnDice/Managers/D20Faces.swift`
- Modify: `Nano04DnDice/Managers/ARDiceCoordinator.swift:353-400`
- Test: Create `Nano04DnDiceTests/D20FacesTests.swift`

**Interfaces:**
- Produces: `D20Faces.normals: [SIMD3<Float>]` (índice 0 = face 1) e `D20Faces.value(for orientation: simd_quatf) -> Int`.

Valores medidos em `D20.usdz` (geometria cruzada com os números da textura), no espaço da malha:

```
 1(-0.3035, 0.1876, 0.9342)   2(-0.7947,-0.1876, 0.5773)   3( 0.6071,-0.7947, 0)        4( 0.4911, 0.7947, 0.3568)
 5(-0.3035, 0.1876,-0.9342)   6(-0.1876, 0.7947,-0.5773)   7( 0.7947, 0.1876,-0.5773)   8(-0.4911,-0.7947, 0.3568)
 9(-0.4911,-0.7947,-0.3568)  10( 0.1876,-0.7947,-0.5773)  11(-0.1876, 0.7947, 0.5773)  12( 0.9822,-0.1876, 0)
13(-0.9822, 0.1876, 0)       14( 0.1876,-0.7947, 0.5773)  15(-0.6071, 0.7947, 0)       16( 0.7947, 0.1876, 0.5773)
17(-0.7947,-0.1876,-0.5773)  18( 0.3035,-0.1876, 0.9342)  19( 0.3035,-0.1876,-0.9342)  20( 0.4911, 0.7947,-0.3568)
```

- [ ] **Step 1:** Dois testes: (a) para cada n em 1...20, `value(for: simd_quatf(from: simd_normalize(normals[n-1]), to: [0,1,0])) == n`; (b) carregar o `ModelEntity` de `D20.usdz`, calcular a normal de cada um dos 20 triângulos de `mesh.contents` e exigir que cada uma case (produto escalar > 0,99) com uma entrada diferente da tabela.
- [ ] **Step 2:** Rodar. Esperado: não compila.
- [ ] **Step 3:** Implementar; o coordinator usa `dice.orientation(relativeTo: nil)`. Se o teste (b) falhar, o RealityKit aplicou uma rotação à malha: aplicar a mesma rotação à tabela.
- [ ] **Step 4:** Testes passam. A conferência visual é no aparelho real (Task 22).
- [ ] **Step 5:** Commit `fix: número do D20 na AR`.

## Fase 4: pré-App Store

### Task 17: Privacidade, permissões e capacidades

**Files:**
- Create: `Nano04DnDice/PrivacyInfo.xcprivacy`, `DnDiceWidget/PrivacyInfo.xcprivacy`
- Modify: `Nano04DnDice.xcodeproj/project.pbxproj`, `Nano04DnDice/Nano04DnDice.entitlements`, `Nano04DnDice/Info.plist` (ou as chaves `INFOPLIST_KEY_*`)

- [ ] **Step 1:** Manifesto: `NSPrivacyTracking` falso, sem dados coletados, categoria `NSPrivacyAccessedAPICategoryUserDefaults` com os motivos `CA92.1` e `1C8F.1`.
- [ ] **Step 2:** Câmera: "The camera places the AR die on a real surface." Remover `NSMicrophoneUsageDescription`. Siri em inglês permanece.
- [ ] **Step 3:** Tirar `aps-environment`, as três chaves de iCloud, `icloud-extended-share-access`, o background mode `remote-notification` e `NSSupportsLiveActivities`. Ficam Siri e App Group.
- [ ] **Step 4:** Build Release; os dois `PrivacyInfo.xcprivacy` existem no `.app` e no `.appex`, e `plutil -p` do `Info.plist` não mostra as chaves removidas.
- [ ] **Step 5:** Commit `chore: manifesto de privacidade e capacidades`.

### Task 18: Targets e número de versão

**Files:** `project.pbxproj`; Delete `DnDiceWidget/DnDiceWidgetLiveActivity.swift`, `DnDiceWidgetControl.swift`; Modify `DnDiceWidgetBundle.swift`

- [ ] **Step 1:** Remover a Live Activity de modelo do bundle e os dois arquivos.
- [ ] **Step 2:** Widget: `IPHONEOS_DEPLOYMENT_TARGET` 26.0 → 17.6.
- [ ] **Step 3:** Remover do target do app a fase "Embed Watch Content" e a dependência do Watch (D3).
- [ ] **Step 4:** App e widget: `MARKETING_VERSION = 2.0`, `CURRENT_PROJECT_VERSION = 5`.
- [ ] **Step 5:** Build Release; o `.app` não tem pasta `Watch/`, e app e `.appex` mostram `2.0` e `5`.
- [ ] **Step 6:** Commit `chore: versão 2.0 sem Watch`.

### Task 19: Marca e ficha oficial

**Files:** `Models/PresetThemes.swift:11`, `Managers/ThemeManager.swift:68`, `Views/Character/Sheets/CharacterSelectorSheet.swift:72-130`, `DnDiceWidget/DnDiceWidget.swift:227`, `Resources/CharacterSheetModel/`
**Test:** `Nano04DnDiceTests/UpgradeFromV1Tests.swift`

- [ ] **Step 1:** Teste: com um tema salvo chamado "Classic D&D" em `savedThemes` e `currentTheme`, o `ThemeManager` devolve "Classic" nos dois, e continua havendo um só tema com esse nome.
- [ ] **Step 2:** Rodar. Esperado: falha ("Classic D&D").
- [ ] **Step 3:** Renomear o preset e migrar o nome na carga; widget passa a "Dice & Dragons"; apagar `PDFShareSheet` e o PDF oficial.
- [ ] **Step 4:** `TEST` passa; o `.app` não contém `5E_CharacterSheet_Fillable.pdf`.
- [ ] **Step 5:** Commit `chore: remove ficha oficial e marca D&D`.

### Task 20: Varredura de segurança, documentação e grafo

- [ ] **Step 1:** Rodar `static-analysis:semgrep` (pede aprovação dos rulesets) e `claude-security`. Achado real vira task aqui.
- [ ] **Step 2:** Reescrever `README.md` e `PERSISTENCE_STRATEGY.md` a partir do código final (incluindo D1 e D3).
- [ ] **Step 3:** `uv tool run --from graphifyy python scripts/graph.py` (regenera `graph.html` e `GRAPH_REPORT.md`) e atualizar `graphify-out/FLOW_MAP.md` à mão.
- [ ] **Step 4:** Commit `docs: atualiza README, persistência e mapa`.

### Task 21: Texto da loja

**Files:** Create `docs/appstore/2.0.md`

- [ ] **Step 1:** Escrever descrição e "What's New" só com o que a Task 22 confirmar: D4 a D100, múltiplos dados, vantagem e desvantagem, 7 temas com cores e materiais, fichas de personagem com PDF, campanhas, NPCs, inventário, iniciativa, histórico e estatísticas, widget, Siri, AR com D20, sem anúncios, grátis, offline.
- [ ] **Step 2:** Tirar da descrição atual: imagem de fundo própria, partículas, "11 typefaces" (são 8 famílias) e "Buy the app once".
- [ ] **Step 3:** Novas capturas de iPhone e iPad; categoria e privacidade ("Data Not Collected") conferidas no App Store Connect.

### Task 22: Verificação final e TestFlight

- [ ] **Step 1:** `TEST` completo e build Release sem nenhum aviso do projeto.
- [ ] **Step 2:** iPad (retrato, paisagem, multitarefa): todas as telas. O app declara iPad e nunca foi testado nele.
- [ ] **Step 3:** iOS 17.6: só há runtime 27.2 instalado. **Pedir confirmação** antes de baixar um runtime 17; abrir estatísticas e todas as telas nele.
- [ ] **Step 4:** Aparelho real, em modo avião: rolagem, chacoalhar, háptica, som, AR (número igual à face de cima em 10 arremessos; câmera pede permissão e o app não trava sem a chave de microfone), widget, Siri.
- [ ] **Step 5 (você):** Instalar a 1.0 da App Store, escolher um tema próprio, atualizar pelo TestFlight e conferir tema atual e temas salvos.
- [ ] **Step 6 (você):** Enviar para revisão com o texto da Task 21.

---

## Anexo: onde cada item da auditoria está

| Item do relatório | Onde |
|---|---|
| Saúde 3,5/10, sem backend, sem chaves expostas, sem retain cycles, `try!` ou `as!` | diagnóstico; nada a fazer |
| Build quebrado pelo RevenueCat; sem target de testes | Fase 1 (feito) |
| Editar personagem; rolagem em paisagem; sem CDN; telas somem ao girar | Fase 1 (feito) |
| Dados antigos sem migração | corrigido acima; Tasks 1 e 2, D1 |
| Sem versionamento de schema; `fatalError` | 2 |
| Targets: widget só em iOS 26; Watch build 1 | 18 |
| `SubscriptionManager` stub | 6 |
| Push, iCloud, background, Live Activity sem uso | 17, 18 |
| MVVM só no rolador, singletons, `NotificationCenter` | 1 (injeção), 4 (fim da notificação), 13 |
| App Group repetido; 5 tipos de dado | 5, 6 |
| Ataques, magias, traços, proficiências, espaços de magia | 9, 10 |
| `PrivacyInfo.xcprivacy`; texto do microfone | 17 |
| Ícone e build do Watch | 18 (D3) |
| Modificador; vantagem/desvantagem; bônus de ataque | 3, 4 |
| Crítico no widget; widget não atualiza | 5 |
| Live Activity de template | 18 |
| Complication e sincronização do Watch | 6, 18 (D3) |
| AR com número errado | 16 |
| Observador de shake; exclusões sem confirmação | 11 |
| Botão "Custom" de som; sons sem arquivo | 8 |
| Cor do número e fonte do tema sem efeito | 7, 8 |
| PDF sem iniciativa, magias e ataques | 15 |
| Ficha oficial e marca "D&D" | 19 |
| `sword.fill` | 12 |
| Force unwraps | 9, 12 |
| Descanso curto | 3 |
| Rolagens múltiplas e Siri fora do histórico | 5 |
| Código morto, lixo versionado | 6, 19 |
| README e `PERSISTENCE_STRATEGY.md` | 20 |
| Dado sem número; abertura vazia; dado azul | 7 (número sobreposto, ver D9) |
| Menu salta; título invisível; cartões claros e azul do sistema | 12 |
| Design system pouco usado; `FFD700`; APIs antigas | 13 |
| Acessibilidade; idioma | 14 |
| Aba "LORE"; paisagem sem menu | 12 |
| God nodes `PlayerCharacter`, `Skill`, `DiceCustomization`, `DiceType`, `AudioManager`, `ARDiceCoordinator` | informativo: são os modelos e serviços centrais; sem ação além de 6, 10 e 16 |
| Perguntas do grafo sobre `DiceCustomization` e `PlayerCharacter` | respondidas: o tema é o valor passado a rolador, AR, editor e ponte 3D; o personagem é o modelo central da ficha |
| Acoplamento de `DiceRollerView`, `CharacterSheetView`, `CampaignManagerView` | 13 |
| Artefato de imports do graphify; `graphify-out/` no `git status` | feito (`scripts/graph.py`, `.graphifyignore`, `.gitignore`); commit na Task 0 |
| Skills não rodadas: semgrep, claude-security, impeccable, accessibility-review | 14, 20 |
| Não testado: aparelho, AR, Watch, widget, upload | 22 (Watch fora por D3) |
| Roadmap Fase 2, 3 e 4 e critérios de pronto | Tasks 1 a 22; "atualizar por cima da loja preserva os dados" = Tasks 1 e 22 |

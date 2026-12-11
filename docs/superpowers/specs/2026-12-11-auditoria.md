> Relatório da auditoria de 2026-12-10, copiado como foi entregue. Três pontos dele mudaram depois de nova verificação: veja "O que mudou desde a auditoria" no [plano](../plans/2026-12-11-atualizacao-app-store.md).

Estou lendo o código-fonte e já apareceu um possível risco de perda de dados na migração para SwiftData; vou conferir no histórico do git.

Continuo na leitura: faltam as telas de campanha e ficha, widget, Watch e testes.

O app não compila no Xcode 27.2 por causa do RevenueCat, que nem é usado; vou compilar uma cópia sem essa dependência no scratchpad para seguir verificando, sem tocar no seu projeto.

Estou confirmando no simulador os bugs que achei lendo o código. Agora vou criar um personagem e testar o botão de editar.

Confirmado: o lápis de editar personagem aparece desabilitado e não faz nada. Agora testo a rolagem em paisagem.

Confirmado também: em paisagem o botão ROLL fica travado para sempre, sem resultado. Falta o cenário offline, que testo numa cópia do app com o CDN apontando para um endereço inválido.

Offline também confirmado: sem o CDN o dado nunca aparece e o botão trava. Passo agora para o graphify.

O grafo saiu com 88 arquivos Swift, 1143 nós e 2075 arestas. Agora nomeio os grupos, gero o HTML e calculo o acoplamento por arquivo.

O fan-in de `ThemesListView.swift` (77 arquivos) parece artefato do parser. Vou conferir antes de reportar.

É artefato: o graphify pendura os nós de framework (`SwiftUI`, `SwiftData`) num arquivo qualquer. Recalculo o acoplamento sem os imports.

Escrevo agora o mapa de telas e fluxos, que o grafo estrutural não mostra, dentro de `graphify-out/`, e limpo os temporários.

# Auditoria do Dice & Dragons

## 1. Resumo executivo

**Saúde do projeto: 3,5/10.** A base é recuperável: o app é pequeno (cerca de 11,8 mil linhas de Swift), não tem backend e não achei chaves expostas. Mas hoje não dá para publicar uma atualização.

Os três maiores gargalos:

1. **Não compila no Xcode 27.2.** O RevenueCat 5.65.0 quebra o build (`PaywallColor.swift:57`) e nenhum arquivo seu o importa. Numa cópia sem o pacote, o build Debug passou.
2. **Fluxos principais quebrados.** Reproduzi três no simulador: o lápis de editar personagem não faz nada, rolar em paisagem trava o botão e rolar sem o CDN também trava.
3. **Risco de perda de dados na atualização.** O app trocou `UserDefaults` por SwiftData (commit `37a4856`) sem migrar nada.

## 2. Arquitetura e backend

**Targets**

| Target | iOS/watchOS mínimo | Observação |
|---|---|---|
| App | 17.6 | versão 1.0, build 4 |
| Widget | 26.0 | não aparece em iOS 17.6 a 25 |
| Watch | 26.1 | build 1, diferente do app |
| Testes | não existe | os 3 arquivos de teste nunca rodam |

**Stack:** SwiftUI, SwiftData, WKWebView com Three.js, RealityKit/ARKit, App Intents, WidgetKit, PDFKit e Swift Charts. Pacotes SPM: Inject (hot reload) e RevenueCat (sem uso).

**Backend e serviços**
- Não há backend, login, compras nem código de notificações. A única chamada de rede é o Three.js via CDN.
- `SubscriptionManager` é um stub: `isPro` é sempre verdadeiro.
- Push, iCloud/CloudKit, background mode e Live Activity estão declarados, mas não são usados.

**Persistência**

| Onde | O quê |
|---|---|
| SwiftData (App Group) | campanhas, NPCs, itens, personagens; sem versionamento de schema |
| `UserDefaults.standard` | histórico (50 rolagens), temas, áudio |
| `UserDefaults` do App Group | último resultado, para o widget |

**Padrão:** MVVM só no rolador. O resto usa `@Query` direto nas views, singletons e `NotificationCenter` entre telas. O nome do App Group está repetido em 7 ou mais lugares, e há 5 representações diferentes de "tipo de dado".

## 3. Bugs e riscos

### Crítico

| Problema | Onde | Como sei |
|---|---|---|
| Build falha | pacote RevenueCat no [project.pbxproj](../../../Nano04DnDice.xcodeproj/project.pbxproj) | build executado |
| Dados antigos (`campaigns`, `npcs`, `inventory`, `playerCharacters`) não são lidos. Vale se a versão da loja for anterior à troca | [Character.swift](../../../Nano04DnDice/Models/Character.swift), [Campaign.swift](../../../Nano04DnDice/Models/Campaign.swift) | histórico do git |
| Editar personagem é impossível: `NavigationLink` sem `NavigationStack` | [CharacterSheetView.swift:201](../../../Nano04DnDice/Views/Character/CharacterSheetView.swift:201) | simulador |
| Rolagem em paisagem nunca termina (`onRollComplete` vazio) | [DiceRollerLandscapeView.swift:52](../../../Nano04DnDice/Views/DiceRollerLandscapeView.swift:52) | simulador |
| Sem o CDN, o dado não aparece e o botão trava | [ThreeJSScene.html:21](../../../Nano04DnDice/Resources/ThreeJSScene.html:21) | simulador |
| Ataques, magias e traços criam um item genérico que não dá para editar. Não há tela para proficiências nem para espaços de magia | [CharacterCombatTabView.swift:61](../../../Nano04DnDice/Views/Character/Components/CharacterCombatTabView.swift:61), [CharacterSpellsTabView.swift:79](../../../Nano04DnDice/Views/Character/Components/CharacterSpellsTabView.swift:79), [CharacterInfoTabView.swift:34](../../../Nano04DnDice/Views/Character/Components/CharacterInfoTabView.swift:34) | código |
| Sem `PrivacyInfo.xcprivacy`, embora o app use `UserDefaults` | projeto inteiro | busca |
| Ícone do Watch sem imagem e build number divergente: o upload deve falhar | [project.pbxproj:443](../../../Nano04DnDice.xcodeproj/project.pbxproj:443) | arquivos; upload não testado |
| Texto de permissão diz que o app não usa o microfone: risco de rejeição | [project.pbxproj:521](../../../Nano04DnDice.xcodeproj/project.pbxproj:521) | código |

### Médio

| Problema | Onde |
|---|---|
| Girar o aparelho fecha a tela aberta e perde o que foi digitado | [DiceRollerView.swift:25](../../../Nano04DnDice/Views/DiceRollerView.swift:25) |
| Modificador errado para atributo ímpar abaixo de 10 (9 dá 0, deveria ser -1), repetido em 5 arquivos | [Character.swift:125](../../../Nano04DnDice/Models/Character.swift:125) |
| Vantagem e desvantagem podem mostrar o mesmo valor duas vezes e perder o descartado | [DiceRollerViewModel.swift:113](../../../Nano04DnDice/ViewModels/DiceRollerViewModel.swift:113) |
| Bônus de um ataque fica grudado em todas as rolagens seguintes | [DiceRollerView.swift:38](../../../Nano04DnDice/Views/DiceRollerView.swift:38) |
| Widget calcula crítico sobre o total com bônus | [DnDiceWidget.swift:42](../../../DnDiceWidget/DnDiceWidget.swift:42) |
| Widget não atualiza após rolagens feitas no app | só os intents recarregam: [RollDiceIntent.swift:44](../../../RollDiceIntent.swift:44) |
| Live Activity de template do Xcode vai junto no widget | [DnDiceWidgetBundle.swift:15](../../../DnDiceWidget/DnDiceWidgetBundle.swift:15) |
| Complication do relógio nunca é registrada e o Watch não sincroniza com o iPhone | [ContentView.swift:284](../../../DnDiceWatchApp%20Watch%20App/ContentView.swift:284) |
| AR: o número informado não bate com a face visível (normais erradas) | [ARDiceCoordinator.swift:357](../../../Nano04DnDice/Managers/ARDiceCoordinator.swift:357) |
| Cada abertura da tela registra mais um observador de shake | [ShakeDetector.swift:21](../../../Nano04DnDice/Managers/ShakeDetector.swift:21) |
| Apagar campanha (com NPCs e itens), personagem ou histórico não pede confirmação | [CampaignsListView.swift:22](../../../Nano04DnDice/Views/Campaign/Components/CampaignsListView.swift:22) |
| Botão "Custom" de som não abre nada; dois sons não têm arquivo | [AudioSettingsView.swift:63](../../../Nano04DnDice/Views/AudioSettingsView.swift:63) |
| Cor do número e fonte do tema não têm efeito | [ThemeCustomizerView.swift:119](../../../Nano04DnDice/Views/ThemeCustomizerView.swift:119) |
| PDF mostra iniciativa sempre 0 e omite magias e ataques | [PDFManager.swift:110](../../../Nano04DnDice/Managers/PDFManager.swift:110) |
| `fatalError` se o banco não abrir | [Nano04DnDiceApp.swift:29](../../../Nano04DnDice/Nano04DnDiceApp.swift:29) |
| Ficha oficial da Wizards embutida e "D&D" em nomes: risco de propriedade intelectual | `Resources/CharacterSheetModel/` |

### Baixo
- `sword.fill` não existe como SF Symbol, então o ícone de arma fica em branco ([Campaign.swift:145](../../../Nano04DnDice/Models/Campaign.swift:145)).
- Force unwraps em [CharacterSpellsTabView.swift:57](../../../Nano04DnDice/Views/Character/Components/CharacterSpellsTabView.swift:57) e [DetailedStatisticsView.swift:26](../../../Nano04DnDice/Views/DetailedStatisticsView.swift:26).
- Descanso curto pode reduzir o HP ([CharacterCombatTabView.swift:27](../../../Nano04DnDice/Views/Character/Components/CharacterCombatTabView.swift:27)).
- Rolagens múltiplas e via Siri não entram no histórico.
- Código morto: `ContentView`, `DiceBonusSheet`, `CampaignHeaderView`, `EditCharacterSections`, `PDFShareSheet`, `Shared/`, o modelo Core Data.
- Lixo versionado: um `.tar.gz` de backup, `project.pbxproj.prepatch`, `buildServer.json` com caminhos locais.
- README e `PERSISTENCE_STRATEGY.md` não descrevem o código atual.

Não achei retain cycles relevantes, `try!` nem `as!`.

## 4. UI/UX

**Visto no simulador**
- O dado 3D não tem números nas faces.
- Na abertura a área do dado fica vazia, sem indicador de carregamento, e o dado chegou a aparecer azul no tema vermelho.
- Abrir o menu faz os botões da esquerda saltarem para o meio da tela.
- Na ficha vazia o título fica praticamente invisível.
- Cartões claros e botões azuis do sistema aparecem sobre o fundo preto e dourado.

**No código**
- **Design system:** existe um `DesignSystem`, mas é pouco usado. Há 34 usos do dourado `FFD700` escrito à mão.
- **APIs antigas:** 282 `foregroundColor` e 13 `NavigationView`.
- **Acessibilidade:** botões só com ícone sem rótulo, linhas com `onTapGesture` que o VoiceOver não ativa e layouts de tamanho fixo.
- **Idioma:** interface em inglês, rótulos de acessibilidade e AR em português, e quase nada das traduções é usado.
- **Navegação:** a aba "LORE" mostra a lista de campanhas e a paisagem não tem menu.

## 5. Roadmap

**Fase 1: estabilização**
1. Remover o RevenueCat.
2. Criar o target de testes.
3. Embutir o Three.js no app e tratar falha de carregamento.
4. Corrigir paisagem, edição de personagem e perda de telas ao girar.

*Pronto quando:* compila, os testes rodam e os três fluxos funcionam offline.

**Fase 2: dados e regras**
1. Migrar `UserDefaults` para SwiftData e adicionar `VersionedSchema`.
2. Corrigir modificadores, vantagem/desvantagem, bônus de ataque e crítico.
3. Unificar tipos de dado e constantes, e apagar o código morto.

*Pronto quando:* atualizar por cima da versão da loja preserva os dados.

**Fase 3: UI/UX**
1. Decidir o que fica: AR, Watch, complication e temas parciais. Cortar é mais barato que consertar.
2. Completar ou remover ataques, magias e perícias.
3. Fixar o modo escuro, usar os tokens e adicionar carregamento e confirmações.
4. Resolver acessibilidade e idioma.

**Fase 4: pré-App Store**
1. Privacy manifest, texto de permissão, ícone e build do Watch.
2. Limpar entitlements e alinhar a versão mínima do widget.
3. Resolver a ficha oficial e a marca "D&D".
4. Testar via TestFlight, atualizando por cima da versão publicada.

Antes da Fase 2 preciso saber qual versão está na App Store hoje.

## 6. Resultado do graphify

- [graph.html](../../../graphify-out/graph.html): grafo interativo, abre no navegador.
- [FLOW_MAP.md](../../../graphify-out/FLOW_MAP.md): mapa de telas e dados, feito por mim em Mermaid.
- [GRAPH_REPORT.md](../../../graphify-out/GRAPH_REPORT.md): relatório completo.

São 88 arquivos Swift, 1143 nós, 2075 arestas e 68 grupos, sem ciclos de import. Deixei de fora testes, cópias mortas, docs e imagens.

**God Nodes:** `PlayerCharacter` (54 arestas), `Skill` (30), `DiceCustomization` (30), `DiceType` (30), `AudioManager` (27), `ARDiceCoordinator` (26).

**Surprising Connections:** nada relevante. São só as ligações do widget e dos atalhos com `RollDiceIntent.swift`.

**Suggested Questions úteis:** por que `DiceCustomization` atravessa temas, AR, rolador e a ponte Three.js, e por que `PlayerCharacter` liga mais de dez grupos.

**Acoplamento:** [DiceRollerView](../../../Nano04DnDice/Views/DiceRollerView.swift) depende de 21 arquivos, [CharacterSheetView](../../../Nano04DnDice/Views/Character/CharacterSheetView.swift) de 14 e [CampaignManagerView](../../../Nano04DnDice/Views/Campaign/CampaignManagerView.swift) de 10. São os três pontos a desacoplar. O grafo vem de análise estática, e ignorei os imports de framework nessa conta porque a distorciam.

**Skills:** usei `swiftui-pro`, `graphify` e o simulador de iOS. Também se aplicam, mas não rodei: `static-analysis:semgrep`, `claude-security`, `impeccable` e `design:accessibility-review`. As duas últimas valem na Fase 3.

A pasta `graphify-out/` (4,4 MB) aparece como não versionada no `git status`.

Não testei aparelho real, AR, Watch, widget, build Release nem upload, e os testes não rodam sem target. O maior risco é publicar sem a migração de dados.

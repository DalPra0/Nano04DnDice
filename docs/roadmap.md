# Dice & Dragons: estado do app e roadmap

Criado em 2026-12-11, depois do merge da 2.0 ([PR 2](https://github.com/DalPra0/Nano04DnDice/pull/2)).
Objetivo do dono: transformar o app em algo de primeira linha. Cada item abaixo será conversado e planejado antes de virar código.

## Estado da 2.0

| Área | O que está sólido | O que ainda é fraco |
|---|---|---|
| **Rolagem** | D4–D20, D? até D100, vários dados, vantagem/desvantagem. O número vem do Swift e funciona offline. Verificado no iPhone 17 e no iPad Air 11". | O número é desenhado por cima do dado, não pintado nas faces (decisão D9). A cena 3D mostrou carregamento por alguns segundos na primeira abertura no simulador; não medido no aparelho. |
| **Fichas e campanhas** | Ataques, magias, traços, espaços de magia, PDF, NPCs, inventário, iniciativa. Dano inválido fica desabilitado. | No iPad só foram vistos o formulário de personagem e a ficha vazia. Campanhas, histórico e personalizar não foram revistos lá. |
| **Design** | Tema escuro consistente, contraste corrigido, acessibilidade básica e Dynamic Type até um limite. | Sem design system: fontes `.custom` espalhadas (190 chamadas). Texto limitado a xxLarge no rolador. O cartão "Armor & Defense" é mais estreito que os outros. |
| **Dados do usuário** | Upgrade da 1.0 coberto por teste; banco ilegível não apaga nada. | Tudo é local: sem backup, sem exportar ou importar, sem iCloud. |
| **Plataformas** | iPhone e iPad verificados. Widget e Siri compilam. | Apple Watch fora da 2.0. AR só no D20. iOS 17.6 e iPhone 17e nunca rodaram (o Xcode 27.2 não baixa runtimes antigos). |
| **Idioma** | Inglês completo. | O `pt-BR` foi removido (D7): quem usa em português vê tudo em inglês. |
| **Engenharia** | 76 testes, Release sem avisos, README e persistência atualizados. | Sem CI. `SchemaV1` precisa ser congelado antes da primeira mudança de modelo. Inject compilado no Release. Semgrep nunca rodou. Quatro minors adiados (abaixo). |

## Plano

### 1. Publicar a 2.0 como está (com o dono)
- Alvo mínimo continua iOS 17.6.
- Archive e upload pelo Xcode (Product > Archive > Distribute > TestFlight), pela conta Apple do dono.
- No TestFlight: upgrade da 1.0 (tema atual e temas salvos), AR (número igual à face de cima em 10 arremessos), chacoalhar, som, widget e Siri, em modo avião.
- Para cobrir o 17.6: testador externo com iPhone em iOS 17 ou 18.
- App Store Connect: capturas de iPhone e iPad, categoria, privacidade "Data Not Collected", nome da loja conferido com quem entende de marca (D6), e `docs/appstore/2.0.md` sem linhas de recursos que falharem.

### 2. Design system (próximo passo, a ser desenhado com o dono)
Base de tudo que vem depois: tokens de cor, tipografia, espaçamento, raio, sombra e movimento; componentes (botão, cartão, seletor de dado, chip, campo, sheet, linha de lista); estados vazios; regras de acessibilidade. Substitui as fontes `.custom` espalhadas e a cor fixa dourada.

### 3. 2.1
- Português (BR) feito direito, com String Catalog.
- Exportar e importar personagens e campanhas (backup).
- Os quatro minors adiados, `SchemaV1` congelado, CI no GitHub rodando os testes.

### 4. 2.2 em diante
- Apple Watch de verdade (hoje não sincroniza).
- iCloud.
- Número pintado nas faces do dado.
- Outros dados em AR.

## Minors adiados da 2.0
- Chacoalhar nunca rola em paisagem depois de um resultado (falta CONTINUE); igual à 1.0.
- Um chacoalho entre fechar o sheet de ataque/dano e a rolagem atrasada pode perder a rolagem (`RollerSheets.swift`).
- Os testes sobem o app hospedeiro e mexem no `UserDefaults` do simulador e nas rolagens pendentes do App Group.
- Os editores de ataque, magia e traço aceitam nomes só com espaços.

## Pontos em aberto
- Semgrep e claude-security nunca rodaram (precisam de aprovação).
- Menor iOS que o dono consegue testar em aparelho real.

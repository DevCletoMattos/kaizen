# Guia do Figma

Roteiro passo a passo para montar o design do Kaizen no Figma. Ele foi escrito para quem nunca usou o Figma e segue a ordem de um fluxo profissional: primeiro os **tokens** (cores, fontes, espaçamentos), depois os **componentes** e por último as **telas**.

A fonte da verdade dos valores é o [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md). Este guia diz **como** levar esses valores para o Figma; se um valor mudar no Figma, atualize o `DESIGN_SYSTEM.md` e `lib/core/theme/` no mesmo PR.

> **Por que fazer o Figma agora, se já existem telas?** As próximas tarefas (escolher ícone e cor, editar e excluir, detalhe com calendário) são de interface. Desenhar antes de programar evita refazer tela, e o portfólio passa a mostrar que o design guiou o código.

Tempo estimado: 4 a 6 horas no total, em várias sessões. Marque os itens `- [ ]` conforme for fazendo.

---

## 0. Antes de começar

- [ ] Crie uma conta em [figma.com](https://www.figma.com/). O plano gratuito (Starter) é suficiente para este projeto.
- [ ] Use o app de desktop do Figma ou o navegador. O app de desktop usa as fontes instaladas no computador, o que ajuda com a Roboto.
- [ ] Na **Community** do Figma, procure **"Material 3 Design Kit"** (publicado pelo Google) e clique em **Open in Figma** para ter uma cópia. Você vai copiar dele os componentes prontos do Material 3 (barra superior, botões, campo de texto, diálogo), que são os mesmos widgets que o Flutter usa.
- [ ] Ainda na Community, instale o plugin **"Material Theme Builder"** (também do Google). Ele gera as cores claro e escuro a partir de uma cor semente, igual ao `ColorScheme.fromSeed` do código.
- [ ] Crie um arquivo novo (**Design file**) chamado `Kaizen`.

Leitura rápida, se quiser entender os conceitos antes:
- [Material Design no Flutter](https://docs.flutter.dev/ui/design/material) e [Temas no Flutter](https://docs.flutter.dev/cookbook/design/themes): como o tema que você vai desenhar vira `ThemeData`.
- [Material 3](https://m3.material.io/): a especificação dos componentes que o Flutter implementa.
- [Central de ajuda do Figma](https://help.figma.com/): procure por "variables", "components", "variants" e "auto layout".

## 1. Organize o arquivo em páginas

No painel da esquerda, crie estas páginas (o emoji ajuda a achar rápido):

| Página | O que vai nela |
|---|---|
| `📘 Capa` | Um frame 1920x1080 com o nome Kaizen, a frase "pequenos passos todos os dias" e um print. Vira a miniatura do arquivo. |
| `🎨 Fundamentos` | Paleta de cores, tipografia, espaçamentos e ícones. |
| `🧩 Componentes` | Os componentes do app com suas variantes. |
| `📱 Telas` | As telas, em tema claro e escuro. |
| `🔀 Protótipo` | (Opcional) As telas ligadas para simular a navegação. |
| `🗑 Rascunhos` | Testes e ideias descartadas. Nada daqui vai para o código. |

- [ ] Clique com o botão direito no frame da capa → **Set as thumbnail**.

## 2. Cores

O objetivo é ter no Figma **os mesmos nomes** de token do código (`primary`, `surfaceContainer`...), com uma versão clara e uma escura.

### 2.1 Gere o esquema com o Material Theme Builder

- [ ] Na página `🎨 Fundamentos`, abra o plugin **Material Theme Builder**.
- [ ] Em **Source color**, coloque `#2E7D5B` (a `seedColor` de `lib/core/theme/app_theme.dart`).
- [ ] Gere o tema. O plugin cria as cores do Material 3 para claro e escuro (como estilos ou variáveis, dependendo da versão do plugin).

**Por que usar a semente e não digitar a tabela?** O app hoje usa `ColorScheme.fromSeed(seedColor: 0xFF2E7D5B)`, que calcula todas as cores a partir da semente. O plugin faz o mesmo cálculo, então o Figma fica igual ao app. A tabela da seção 1 do `DESIGN_SYSTEM.md` é uma proposta inicial e pode ter pequenas diferenças: compare os valores gerados com ela e, no fim, atualize a tabela com os valores reais.

### 2.2 Organize como variáveis com modo claro e escuro

Variáveis com **modos** deixam você trocar uma tela inteira de claro para escuro com um clique, do mesmo jeito que o `themeMode` faz no app.

- [ ] Abra o painel de variáveis (sem nada selecionado, painel da direita → **Local variables**).
- [ ] Se o plugin não criou, crie uma coleção `color` com dois modos: `Light` e `Dark`.
- [ ] Garanta que existem pelo menos estas variáveis, com os nomes iguais aos do código:
  `primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `surface`, `onSurface`, `surfaceContainer`, `onSurfaceVariant`, `outline`, `error`, `onError`.
- [ ] Crie uma segunda coleção `habit`, também com modos `Light` e `Dark`, com as 6 cores de hábito. Valores em `lib/core/theme/habit_colors.dart`:

| Variável | Light | Dark |
|---|---|---|
| `habit/green` | `#2E7D5B` | `#7BD3A8` |
| `habit/blue` | `#1E63B5` | `#A6C8FF` |
| `habit/purple` | `#6B4FA8` | `#D2BCFF` |
| `habit/orange` | `#B35A00` | `#FFB77C` |
| `habit/pink` | `#A8336B` | `#FFB0CB` |
| `habit/teal` | `#00696E` | `#6FD6DC` |

> Se o seu plano não permitir dois modos numa coleção, use o prefixo no nome (`light/primary` e `dark/primary`). Funciona igual, só dá um pouco mais de trabalho trocar o tema de uma tela.

- [ ] Monte um quadro de amostras na página: um quadrado de cada cor com o nome e o hex embaixo. Duplique o quadro e troque o modo para `Dark` (painel da direita → **Layer** → ícone de modo).

## 3. Tipografia

O app usa a fonte do sistema (Roboto no Android, SF no iOS). No Figma, use **Roboto** (já vem no Figma).

- [ ] Crie um **Text style** para cada token (painel da direita → **Text** → ícone de estilos → **+**). Use os nomes do Flutter para ficar fácil de achar no código (`Theme.of(context).textTheme.titleMedium`):

| Estilo | Tamanho / altura da linha | Peso | Espaçamento entre letras | Uso |
|---|---|---|---|---|
| `displaySmall` | 36 / 44 | 600 (SemiBold) | 0 | Número da sequência no detalhe |
| `headlineSmall` | 24 / 32 | 600 (SemiBold) | 0 | Título de tela, estado vazio |
| `titleMedium` | 16 / 24 | 600 (SemiBold) | 0.15 | Nome do hábito no card |
| `bodyLarge` | 16 / 24 | 400 (Regular) | 0.5 | Texto padrão, campos |
| `bodyMedium` | 14 / 20 | 400 (Regular) | 0.25 | Texto secundário, sequência no card |
| `labelLarge` | 14 / 20 | 500 (Medium) | 0.1 | Botões |
| `labelSmall` | 11 / 16 | 500 (Medium) | 0.5 | Dias do calendário |

> **Atenção, diferença encontrada:** o `DESIGN_SYSTEM.md` pede peso 600 em `displaySmall`, `headlineSmall` e `titleMedium`, mas o código ainda usa os pesos padrão do Material 3 (400, 400 e 500), porque o `AppTheme` não muda o `textTheme`. Desenhe com 600, veja se gosta e decida: se ficar, um PR futuro ajusta o `textTheme` no `AppTheme`; se não, atualize a tabela do `DESIGN_SYSTEM.md`.

- [ ] Monte um quadro de exemplo com cada estilo escrito nele mesmo ("titleMedium · Beber água").

## 4. Espaçamento, raio e grade

- [ ] Crie uma coleção de variáveis `number` (tipo **Number**) com os tokens de `lib/core/theme/app_tokens.dart`:
  - `space/xs` = 4, `space/sm` = 8, `space/md` = 16, `space/lg` = 24, `space/xl` = 32
  - `radius/sm` = 8, `radius/md` = 12, `radius/lg` = 16, `radius/full` = 999
- [ ] Ao montar componentes, use essas variáveis no **padding**, no **gap** do auto layout e no **corner radius** (clique no campo → ícone de variável). Assim nada fica com valor solto, a mesma regra do código.
- [ ] Ative o grid de 4 px para alinhar tudo: menu **View** → **Pixel grid** e, em **Preferences**, **Nudge amount** = 4 / 16.

**Tamanho das telas:** use o preset **Android Compact (412x917)** ao criar frames (atalho `F`, painel da direita). É um tamanho comum de celular Android e é onde você testa o app. Se quiser conferir no iPhone, duplique uma tela em **iPhone 16 (393x852)**.

- [ ] Em cada frame de tela, adicione um **Layout grid** de colunas: 4 colunas, margem 16 (`space/md`), gutter 16. A margem de 16 é a margem lateral das telas do app.

## 5. Ícones

O app usa Material Symbols **rounded** (os `Icons.*_rounded` do Flutter). O Material 3 Design Kit já traz os ícones; se não achar algum, use o plugin **"Material Symbols"** da Community, estilo **Rounded**.

- [ ] Monte um quadro com os 10 ícones de hábito, com a chave embaixo (mesmas chaves de `lib/core/theme/habit_icons.dart`):

| Chave | Ícone |
|---|---|
| `water` | water_drop |
| `book` | menu_book |
| `walk` | directions_walk |
| `run` | directions_run |
| `sleep` | bedtime |
| `meditation` | self_improvement |
| `food` | restaurant |
| `study` | school |
| `music` | music_note |
| `heart` | favorite (padrão) |

## 6. Componentes

Na página `🧩 Componentes`. Para cada um: desenhe com **auto layout** (`Shift + A`), transforme em componente (`Ctrl/Cmd + Alt + K`) e adicione as **variantes** (painel da direita → **+** em Properties). Os nomes e estados vêm da seção 5 do `DESIGN_SYSTEM.md`.

> **Componente e variante, em uma frase:** componente é um molde reutilizável (como um widget); variante é o mesmo molde em outro estado (como passar `done: true`). Mudou o componente, mudam todas as cópias, igual a mudar um widget.

Copie do Material 3 Design Kit (não desenhe do zero): **Top app bar** (small), **Extended FAB**, **Filled button**, **Text button**, **Outlined text field**, **Dialog** (basic), **Switch** e **Time picker** (para o lembrete).

### 6.1 `CheckInButton`

Igual a `lib/features/habits/presentation/widgets/check_in_button.dart`.

- [ ] Círculo de **40x40**, dentro de uma área de toque transparente de **48x48** (acessibilidade).
- [ ] Propriedade `state`:
  - `notDone`: sem preenchimento, borda de 1 px na cor `outline`.
  - `done`: preenchido com a cor do hábito (`habit/green` como exemplo) e o ícone `check_rounded` de 24 na cor `surface`. O ✓ existe para o estado não depender só da cor.
  - `disabled`: `notDone` com opacidade 38% (padrão do Material para desabilitado).
- [ ] Propriedade `color` (opcional, mais avançado): uma variante para cada cor de hábito, ou deixe o preenchimento como uma variável que você troca na instância.

### 6.2 `StreakBadge`

- [ ] Texto em `bodyMedium`, cor `onSurfaceVariant`.
- [ ] Propriedade `days`: `zero` mostra "Comece hoje"; `one` mostra "🔥 1 dia"; `many` mostra "🔥 7 dias". São os textos de `_streakLabel` em `habit_card.dart`.

> O `DESIGN_SYSTEM.md` descreve o badge com `labelLarge`, mas o card usa `bodyMedium`. Escolha um no Figma e alinhe o outro lado depois.

### 6.3 `HabitCard`

Igual a `lib/features/habits/presentation/widgets/habit_card.dart`.

- [ ] Auto layout **horizontal**, largura **Fill** (380 numa tela de 412 com margens de 16), padding horizontal `space/md` (16) e vertical `space/sm` (8), gap `space/md` (16), alinhado ao centro.
- [ ] Fundo `surfaceContainer`, raio `radius/md` (12), sem sombra (elevação 0).
- [ ] Conteúdo, da esquerda para a direita:
  1. Ícone do hábito, 24x24, na cor do hábito.
  2. Coluna (largura **Fill**): nome em `titleMedium` cor `onSurface` + `StreakBadge`.
  3. Instância de `CheckInButton`.
- [ ] Propriedade `state`: `notDone`, `done` (troca o `CheckInButton` para `done`) e `pressed` (sobreposição de `onSurface` com 10% de opacidade, o efeito do `InkWell`).
- [ ] Propriedades de texto e instância: nome do hábito, ícone e o `StreakBadge`, para editar cada cópia sem desvincular.

### 6.4 `IconOption` e `IconPicker` (tela nova)

- [ ] `IconOption`: quadrado de 48x48, raio `radius/md`, ícone de 24 no centro.
  - `selected=false`: fundo `surfaceContainer`, ícone `onSurfaceVariant`.
  - `selected=true`: fundo `primaryContainer`, ícone `onPrimaryContainer` e borda de 2 px `primary`.
- [ ] `IconPicker`: auto layout com **Wrap** (opção "Wrap" no auto layout), gap `space/sm`, com os 10 ícones da seção 5. Rótulo "Ícone" em `bodyLarge` acima.

### 6.5 `ColorOption` e `ColorPicker` (tela nova)

- [ ] `ColorOption`: círculo de 40 dentro de uma área de 48, preenchido com a cor do hábito.
  - `selected=true`: anel de 2 px `onSurface` em volta e o ícone `check_rounded` no centro (de novo, não depender só da cor).
- [ ] `ColorPicker`: uma linha com as 6 cores, gap `space/sm`. Rótulo "Cor" acima.

### 6.6 `MonthCalendar` (tela nova)

- [ ] `CalendarDay`: 40x40, número em `labelSmall`. Propriedade `state`:
  - `done`: círculo preenchido com a cor do hábito, número em `surface`.
  - `empty`: sem fundo, número em `onSurface`.
  - `today`: borda de 2 px `primary` (combine com `done` numa variante `todayDone`).
  - `future`: número em `outline`, sem toque (não dá para marcar dias futuros).
- [ ] `MonthCalendar`: cabeçalho com o mês ("novembro de 2026", `titleMedium`) e as setas `chevron_left` e `chevron_right`; linha com D S T Q Q S S em `labelSmall` cor `onSurfaceVariant`; grade de 7 colunas e até 6 linhas de `CalendarDay`.

> No Brasil a semana costuma começar no domingo. Decida no Figma e anote no `DESIGN_SYSTEM.md`, porque o código vai precisar seguir a mesma regra.

### 6.7 `EmptyState`

Igual a `_EmptyState` em `habit_list_screen.dart`.

- [ ] Coluna centralizada, padding `space/lg`: ícone `self_improvement` de 64 na cor `primary`; gap 16; "Nenhum hábito ainda" em `headlineSmall`; gap 8; "Pequenos passos todos os dias. Crie seu primeiro hábito." em `bodyMedium` cor `onSurfaceVariant`.

> O `REQUIREMENTS.md` (US04) pede um botão para criar o primeiro hábito no estado vazio. Hoje o app usa o botão flutuante "Novo hábito" para isso. Vale desenhar as duas opções e escolher.

### 6.8 Teste claro e escuro

- [ ] Coloque uma cópia de cada componente num frame com modo `Dark` e confira se tudo continua legível.
- [ ] Confira o contraste com um plugin (procure "contrast" na Community): pelo menos 4.5:1 para texto e 3:1 para ícones e bordas.

## 7. Telas

Na página `📱 Telas`. Cada tela é um frame **Android Compact (412x917)**, feito só com componentes e variáveis. Faça primeiro a versão clara; depois duplique (`Ctrl/Cmd + D`) e troque o modo do frame para `Dark`.

Use nomes de frame que batem com as rotas do app, por exemplo `01 Lista / com hábitos / Light`.

### 7.1 Lista de hábitos (`/`): já existe no app

Use o app no celular como referência e tire prints para comparar.

- [ ] `01 Lista / vazia`: top app bar "Kaizen", `EmptyState` no centro, Extended FAB "Novo hábito" com ícone `add` no canto inferior direito.
- [ ] `01 Lista / com hábitos`: 3 a 5 `HabitCard` com 8 de espaço entre eles e margem de 16; misture estados (um feito, um não feito, um com "Comece hoje"). Exemplos: Beber água (`water`, azul), Ler 10 páginas (`book`, roxo), Caminhar (`walk`, verde), Meditar (`meditation`, teal).
- [ ] Deixe espaço no fim da lista para o último card não ficar atrás do FAB (o código usa 96).

### 7.2 Novo hábito (`/habit/new`): existe só o nome

- [ ] `02 Novo hábito`: top app bar "Novo hábito" com seta de voltar; campo "Nome" (outlined text field, contador "0/40"); `IconPicker`; `ColorPicker`; seção "Lembrete" com um `Switch` e, quando ligado, o horário ("08:00"); botão **Salvar** (filled button) no fim. Espaço de `space/lg` (24) entre seções.
- [ ] `02 Novo hábito / erro`: o campo com a mensagem de erro de nome vazio, na cor `error`.
- [ ] `02 Novo hábito / horário`: o Time picker do Material aberto.

### 7.3 Editar hábito (`/habit/:id/edit`): tela nova

- [ ] `03 Editar hábito`: igual a 7.2, com o título "Editar hábito", os campos preenchidos e um botão **Excluir hábito** (text button na cor `error`, no fim da tela ou como ícone `delete` na app bar). Escolha um.
- [ ] `03 Editar hábito / confirmar exclusão`: Dialog com o título "Excluir hábito?", o texto "Os check-ins de Beber água também serão apagados." e os botões "Cancelar" e "Excluir" (este em `error`). O diálogo é exigência da US03.

### 7.4 Detalhe (`/habit/:id`): tela nova

- [ ] `04 Detalhe`: top app bar com o nome do hábito e o ícone `edit` à direita (leva para a edição).
- [ ] Bloco de sequências: dois cards lado a lado ("Sequência atual" e "Melhor sequência"), número em `displaySmall`, legenda "dias" em `bodyMedium` cor `onSurfaceVariant`. Use o ícone e a cor do hábito para dar identidade.
- [ ] `MonthCalendar` do mês atual com alguns dias `done`, o dia de hoje marcado e os dias seguintes como `future`.
- [ ] `04 Detalhe / sem check-ins`: sequência 0 e calendário vazio.
- [ ] (P1, US07) Anote no frame que tocar num dia passado marca ou desmarca.

### 7.5 Confira cada tela

- [ ] Nada com cor, tamanho ou espaçamento solto: selecione um elemento e veja se o painel da direita mostra uma variável ou um estilo.
- [ ] Todo botão só de ícone tem uma anotação com o texto de acessibilidade (ex.: "Marcar Beber água como feito").
- [ ] Textos em português, iguais aos do app.
- [ ] Teste com nome longo (40 caracteres) num card para ver se quebra bem.

## 8. Protótipo (opcional)

Na página `🔀 Protótipo`, copie as telas claras e ligue-as na aba **Prototype** do painel da direita:

- FAB "Novo hábito" → `02 Novo hábito`; seta de voltar → `01 Lista`.
- Toque num card → `04 Detalhe`; ícone `edit` → `03 Editar hábito`; "Excluir hábito" → diálogo (**Open overlay**).
- `CheckInButton`: use **Change to** para alternar `notDone` ↔ `done` (isso usa as variantes do componente).

Aperte **Present** (▶) para testar. Com o app **Figma** no celular você abre o protótipo no próprio aparelho.

## 9. Levar o design para o repositório

### 9.1 Link do Figma

- [ ] Botão **Share** → em "Anyone with the link" escolha **can view** → **Copy link**. Não use "can edit".
- [ ] Antes de deixar o link público, confira se o arquivo não tem nada pessoal (nada de dados reais, e-mails ou rascunhos que você não quer mostrar).

### 9.2 Exportar os prints

- [ ] Selecione um frame de tela → painel da direita → **Export** → **+** → `PNG` em `2x` → **Export**.
- [ ] Salve no repositório em `docs/figma/`, com nomes em inglês e sem espaços: `list-light.png`, `list-dark.png`, `form-light.png`, `detail-light.png`, e assim por diante.
- [ ] Para o README, uma imagem de capa com as 3 telas lado a lado fica ótima: monte um frame com as três e exporte como `docs/figma/cover.png`.

### 9.3 No README

Abra um PR `docs/design-figma` que troca a tabela de prints do topo do README e adiciona uma seção de design:

```markdown
## Design

O design foi feito no Figma antes do código: [abrir no Figma](LINK_DO_FIGMA).

| Lista de hábitos | Criar/editar | Detalhe |
|---|---|---|
| ![Lista](docs/figma/list-light.png) | ![Formulário](docs/figma/form-light.png) | ![Detalhe](docs/figma/detail-light.png) |
```

Quando o app estiver pronto, troque essas imagens pelos prints reais do celular e mantenha o link do Figma.

### 9.4 Nos PRs

A cada PR de interface (ex.: `feat/icon-color-picker`):

- [ ] Coloque o link do frame no Figma na descrição (clique com o botão direito no frame → **Copy/Paste as** → **Copy link to selection**). O link abre direto naquela tela.
- [ ] Preencha a tabela "Prints" do template com o print do app (claro e escuro). Se quiser, adicione uma linha com o frame do Figma para comparar lado a lado.
- [ ] Se algo no código saiu diferente do Figma, ajuste o Figma ou explique o porquê no PR.

> No plano gratuito não existe o **Dev Mode**, mas você ainda consegue ver medidas, cores e variáveis selecionando um elemento e olhando o painel da direita. Segurar `Alt` (`Option` no Mac) com um elemento selecionado mostra as distâncias até os vizinhos.

## 10. Checklist final

- [ ] Páginas criadas e capa definida
- [ ] Variáveis de cor `color` e `habit` com modos claro e escuro
- [ ] Text styles com os nomes do Flutter
- [ ] Variáveis de espaçamento e raio usadas no auto layout
- [ ] Componentes com variantes: `CheckInButton`, `StreakBadge`, `HabitCard`, `IconOption`/`IconPicker`, `ColorOption`/`ColorPicker`, `CalendarDay`/`MonthCalendar`, `EmptyState`
- [ ] Telas claro e escuro: lista (vazia e com hábitos), novo, editar, confirmar exclusão, detalhe
- [ ] Link "can view" e prints em `docs/figma/`
- [ ] Diferenças entre Figma e `DESIGN_SYSTEM.md` anotadas para um PR de ajuste (pesos da tipografia, estilo do `StreakBadge`, início da semana, botão no estado vazio)

## Manter Figma e código em sincronia

| Mudou no Figma | Atualize no repositório |
|---|---|
| Uma cor do tema | Tabela da seção 1 do `DESIGN_SYSTEM.md` e, se sair do `fromSeed`, `lib/core/theme/app_theme.dart` |
| Uma cor de hábito | `DESIGN_SYSTEM.md` e `lib/core/theme/habit_colors.dart` |
| Um estilo de texto | Seção 2 do `DESIGN_SYSTEM.md` e o `textTheme` em `app_theme.dart` |
| Um espaçamento ou raio | Seção 3 do `DESIGN_SYSTEM.md` e `lib/core/theme/app_tokens.dart` |
| Um ícone de hábito | Seção 4 do `DESIGN_SYSTEM.md` e `lib/core/theme/habit_icons.dart` |
| Um componente | Seção 5 do `DESIGN_SYSTEM.md` e o widget em `lib/features/habits/presentation/widgets/` |

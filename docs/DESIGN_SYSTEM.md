# Design System

Fonte única de cores, tipografia, espaçamento e componentes. O Figma e o código usam **os mesmos nomes de tokens**: o que muda no Figma muda em `lib/core/theme/` e vice-versa.

Base: Material 3 (`useMaterial3: true`). Os valores abaixo são uma **proposta inicial**; ajuste no Figma e atualize este arquivo. O passo a passo para montar o Figma está em [FIGMA_GUIDE.md](FIGMA_GUIDE.md).

## 1. Cores

### Semânticas

| Token | Claro | Escuro | Uso |
|---|---|---|---|
| `primary` | `#2E7D5B` | `#7BD3A8` | Botão principal, check-in feito |
| `onPrimary` | `#FFFFFF` | `#00391F` | Texto/ícone sobre `primary` |
| `primaryContainer` | `#B4F1CE` | `#0F5236` | Fundo de destaque suave |
| `onPrimaryContainer` | `#002113` | `#B4F1CE` | Texto sobre `primaryContainer` |
| `surface` | `#FBFDF8` | `#121512` | Fundo das telas |
| `onSurface` | `#191C1A` | `#E1E3DE` | Texto principal |
| `surfaceContainer` | `#EEF1EB` | `#1E221F` | Cards da lista |
| `onSurfaceVariant` | `#414942` | `#C0C9C0` | Texto secundário |
| `outline` | `#717971` | `#8A938A` | Bordas, dias vazios no calendário |
| `error` | `#BA1A1A` | `#FFB4AB` | Excluir, erros de validação |
| `onError` | `#FFFFFF` | `#690005` | Texto sobre `error` |

Dica: gere o esquema completo no [Material Theme Builder](https://material-foundation.github.io/material-theme-builder/) (plugin do Figma) a partir de `#2E7D5B` e exporte para Dart. Isso já cria os estilos no Figma com os mesmos nomes.

### Cores dos hábitos

Lista fixa, escolhida pelo usuário. Cada cor tem uma versão para cada tema, para manter contraste.

| Chave | Claro | Escuro |
|---|---|---|
| `green` | `#2E7D5B` | `#7BD3A8` |
| `blue` | `#1E63B5` | `#A6C8FF` |
| `purple` | `#6B4FA8` | `#D2BCFF` |
| `orange` | `#B35A00` | `#FFB77C` |
| `pink` | `#A8336B` | `#FFB0CB` |
| `teal` | `#00696E` | `#6FD6DC` |

## 2. Tipografia

Fonte: a padrão do sistema (Roboto no Android, SF no iOS). Sem fonte customizada no MVP para não aumentar o app.

| Token | Tamanho/altura | Peso | Uso |
|---|---|---|---|
| `displaySmall` | 36/44 | 600 | Número da sequência no detalhe |
| `headlineSmall` | 24/32 | 600 | Título de tela |
| `titleMedium` | 16/24 | 600 | Nome do hábito no card |
| `bodyLarge` | 16/24 | 400 | Texto padrão, campos |
| `bodyMedium` | 14/20 | 400 | Texto secundário |
| `labelLarge` | 14/20 | 500 | Botões |
| `labelSmall` | 11/16 | 500 | Dias do calendário |

## 3. Espaçamento, raio e elevação

Grade de 4 dp.

| Token | Valor | | Token | Valor |
|---|---|---|---|---|
| `space.xs` | 4 | | `radius.sm` | 8 |
| `space.sm` | 8 | | `radius.md` | 12 |
| `space.md` | 16 | | `radius.lg` | 16 |
| `space.lg` | 24 | | `radius.full` | 999 |
| `space.xl` | 32 | | | |

- Margem lateral das telas: `space.md` (16).
- Espaço entre cards: `space.sm` (8).
- Cards: `radius.md`, elevação 0, cor `surfaceContainer`.
- Área de toque mínima: 48x48 dp.

## 4. Ícones

Material Symbols (rounded), já incluídos no Flutter via `Icons`. Lista fixa de ícones de hábito com chave estável: `water`, `book`, `walk`, `run`, `sleep`, `meditation`, `food`, `study`, `music`, `heart`.

## 5. Componentes

| Componente | Descrição | Estados |
|---|---|---|
| `HabitCard` | Ícone + nome + "N dias de constância" (ou "Comece hoje") + botão de check-in à direita | não feito, feito, pressionado |
| `CheckInButton` | Círculo 40 dp com borda `outline`; feito = preenchido com a cor do hábito e ícone ✓ | não feito, feito, desabilitado |
| `StreakBanner` | Card `primary` no detalhe: 🔥, número de dias em `displaySmall` e frase de incentivo | 0 dias, >0 dias |
| `WeekStrip` | Tela Hoje: segunda a domingo; dia com pelo menos um hábito feito = círculo `primary`; hoje = borda | feito, vazio, hoje |
| `TodayProgressCard` | Card `primary` "Seu ritmo de hoje": "N de M hábitos feitos", porcentagem, frase e barra | 0%, parcial, 100% |
| `MonthCalendar` | Grade 7 colunas; dia feito = círculo preenchido; hoje = borda | feito, vazio, hoje, futuro (desabilitado) |
| `ColorPicker` / `IconPicker` | Grade de opções com seleção marcada | selecionado, não selecionado |
| `EmptyState` | Ilustração/ícone + texto + botão "Criar primeiro hábito" | — |

A semana começa na **segunda-feira**, tanto na faixa da tela Hoje quanto no calendário do detalhe, como no Figma.

O print das telas do Figma (splash, Hoje, Novo hábito e Sua evolução) fica em [`design/screens/figma-telas.png`](../design/screens/figma-telas.png). Ele é a referência visual enquanto o design entra em fases.

No Figma, crie cada um como componente com variantes para os estados acima.

## 6. Do Figma para o código

```dart
// lib/core/theme/app_tokens.dart
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
}
```

```dart
// lib/core/theme/app_theme.dart
import 'package:material_ui/material_ui.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static const _seed = Color(0xFF2E7D5B);

  static ThemeData light() => _build(
        ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light),
      );

  static ThemeData dark() => _build(
        ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
      );

  static ThemeData _build(ColorScheme scheme) => ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        cardTheme: CardThemeData(
          elevation: 0,
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      );
}
```

```dart
// app.dart
MaterialApp.router(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.system,
  routerConfig: router,
);
```

> O código real está em `lib/core/theme/`. A partir do Flutter 3.47 os widgets Material são importados de `package:material_ui/material_ui.dart` (o `flutter create` já gera assim). `fromSeed` gera um esquema próximo da tabela acima; se quiser os valores exatos do Figma, troque por `ColorScheme(...)` com as cores exportadas do Material Theme Builder.

Cores dos hábitos ficam em um `ThemeExtension` (`HabitColors`) para ter uma versão clara e uma escura.

## 7. Acessibilidade

- Contraste mínimo AA (4.5:1 para texto, 3:1 para ícones e bordas). Verifique no Figma com um plugin de contraste.
- Não usar só cor para indicar estado: check-in feito também mostra ✓.
- `Semantics`/`tooltip` em todo botão que só tem ícone (ex.: "Marcar Beber água como feito").
- Testar com fonte do sistema grande e com leitor de tela (TalkBack/VoiceOver).

## 8. Marca

Fonte da verdade: [`design/logo/splash logo.svg`](../design/logo/splash%20logo.svg). O símbolo é redesenhado em código em `lib/core/brand/kaizen_logo.dart` com as mesmas coordenadas e cores, para ficar nítido em qualquer tamanho e poder ser animado na splash.

| Peça | No código | Observação |
|---|---|---|
| Símbolo (K + seta no círculo) | `KaizenLogo` | `ringProgress` e `arrowProgress` animam o arco e a seta |
| Nome "kaizen" + "HÁBITO DIÁRIO" | `KaizenWordmark` | Fonte do sistema em peso 800/700 (o SVG usa Inter) |
| Splash | `SplashScreen` + imagens nativas | A nativa mostra a "semente" (disco, K e começo da seta); a animada faz o arco e a seta crescerem e mostra o nome. Fundo `splashLight` / `splashDark` |
| Ícone do app | `assets/icon/` | Gerado do `KaizenLogo` por `tool/generate_brand_images_test.dart`; depois `dart run flutter_launcher_icons` |

Cores da marca (`BrandColors`), fixas nos dois temas:

| Token | Valor | Uso |
|---|---|---|
| `emerald500` | `#10B981` | Nome "kaizen", meio do arco |
| `emerald300` / `emerald600` | `#6EE7B7` / `#059669` | Degradê da seta |
| `emerald400` / `emerald800` | `#34D399` / `#047857` | Pontas do degradê do arco |
| `emerald900` | `#065F46` | Base da haste do K |
| `disk` | `#061F15` | Disco atrás do K |
| `iconBackground` | `#0B3D2E` | Fundo do ícone do app |
| `splashLight` / `splashDark` | `#F3FAF6` / `#0E1A15` | Fundo da splash nativa e da animada |

# PROJECT_CONTEXT.md

> Este arquivo descreve o projeto para quem chega agora, humano ou IA. O `CLAUDE.md` da raiz importa este arquivo, então o Claude Code o lê automaticamente.

## O que é

**Kaizen** é um app Flutter (Android e iOS) para registrar hábitos diários. O nome vem do japonês e significa "melhoria contínua". É offline, sem login e sem backend. É um projeto de portfólio e de aprendizado: o código deve ser simples, legível e bem testado, como em um projeto profissional pequeno.

## Escopo do MVP

Três telas:

1. **Lista de hábitos** (`/`): hábitos do dia, check-in com um toque, botão para criar.
2. **Criar/editar hábito** (`/habit/new`, `/habit/:id/edit`): nome, ícone, cor, horário de lembrete opcional, excluir.
3. **Detalhe** (`/habit/:id`): sequência atual, melhor sequência, calendário do mês com dias feitos.

Também no MVP: notificação local de lembrete e tema claro/escuro. Fora do MVP: contas, sincronização, hábitos semanais, estatísticas avançadas, widgets de tela inicial. Detalhes em `docs/REQUIREMENTS.md`.

## Stack

- Flutter stable (3.50 quando o projeto foi criado), Dart 3.14
- Widgets Material vêm de `package:material_ui/material_ui.dart`, não de `package:flutter/material.dart` (mudança do Flutter 3.47)
- Estado: `flutter_riverpod`
- Dados: `sqflite` (SQLite local)
- Notificações: `flutter_local_notifications` + `timezone`
- Navegação: `go_router`
- Testes: `flutter_test`, `mocktail`; lints com `flutter_lints`

## Estrutura de pastas

```
lib/
  main.dart
  app.dart                 # MaterialApp.router, temas, rotas
  core/
    theme/                 # tokens e ThemeData (ver DESIGN_SYSTEM.md)
    router/app_router.dart # rotas (go_router) em um provider
    utils/date_utils.dart  # conversão DateTime <-> 'YYYY-MM-DD'
  features/habits/
    domain/                # Habit, CheckIn, streak_calculator.dart (Dart puro)
    data/                  # database.dart, habit_repository.dart
    presentation/          # telas, widgets, providers
  services/notification_service.dart
test/                      # espelha lib/
```

## Regras de código

- `flutter analyze` sem avisos e `dart format .` antes de cada commit.
- A pasta `domain/` é Dart puro: sem imports de Flutter, sqflite ou Riverpod. Isso facilita os testes.
- Widgets não acessam o banco direto. O caminho é sempre Widget → Provider → Repository → sqflite.
- Datas de check-in são salvas como texto `YYYY-MM-DD` no fuso local, nunca como timestamp. Toda conversão passa por `core/utils/date_utils.dart`.
- Cores, espaçamentos e tipografia vêm do tema (`Theme.of(context)` ou tokens). Não usar valores soltos nos widgets.
- Textos da interface em português. Código, nomes de arquivos e identificadores em inglês.
- Prefira widgets `const` e widgets pequenos e extraídos a métodos `_buildX()` grandes.
- Toda regra de negócio nova vem com teste unitário.

## Regra de streak (fonte da verdade)

- A **sequência atual** conta dias consecutivos com check-in, terminando hoje.
- Se hoje ainda não teve check-in, a sequência termina ontem (o dia ainda não acabou, então não zera).
- Se não houve check-in nem hoje nem ontem, a sequência é 0.
- A **melhor sequência** é a maior sequência de dias consecutivos no histórico.
- Um dia tem no máximo um check-in por hábito. Marcar de novo desfaz o check-in.

## Comandos

```bash
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk --release
```

## Fluxo de trabalho

- Branches `feat/...`, `fix/...`, `docs/...` a partir de `main`, PR para `main`. Ver `CONTRIBUTING.md`.
- Commits no padrão Conventional Commits (`feat: adiciona check-in diário`).
- O CI (GitHub Actions) roda analyze, testes e build do APK em todo PR.

## Como o Claude deve trabalhar aqui

- Explique o porquê das mudanças: o objetivo do projeto é aprender.
- Faça mudanças pequenas e focadas em uma coisa.
- Rode `flutter analyze` e `flutter test` antes de dizer que terminou.
- Não adicione pacotes novos sem justificar e perguntar antes.
- Siga as decisões em `docs/ARCHITECTURE.md`; se uma precisar mudar, proponha um novo ADR.
- Ao explicar um conceito do Flutter, aponte a página correspondente da [documentação oficial](https://docs.flutter.dev/) ou do [roteiro prático](https://docs.flutter.dev/learn/pathway).

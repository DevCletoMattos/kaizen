# Kaizen

> Kaizen (改善) é a palavra japonesa para "melhoria contínua": pequenos passos todos os dias.

App mobile (Android e iOS) feito em Flutter para acompanhar hábitos diários. Funciona 100% offline, sem login e sem servidor: seus dados ficam só no seu aparelho.

> Projeto de portfólio criado para aprender desenvolvimento mobile profissional, cobrindo o ciclo completo: documentação, design no Figma, desenvolvimento, testes, CI e publicação.

<!-- Substitua pelos prints reais quando o app estiver pronto -->
| Hoje | Criar/editar | Detalhe |
|---|---|---|
| _print_ | _print_ | _print_ |

## Funcionalidades (MVP)

- Lista de hábitos com check-in do dia em um toque
- Criar, editar e excluir hábitos (nome, ícone, cor, lembrete)
- Tela de detalhe com sequência atual (streak), melhor sequência e calendário do mês
- Lembrete diário por notificação local
- Tema claro e escuro (segue o sistema)

## Stack

| Área | Escolha |
|---|---|
| Framework | Flutter (Dart), canal stable |
| Estado | Riverpod (`flutter_riverpod`) |
| Armazenamento local | `sqflite` |
| Notificações | `flutter_local_notifications` + `timezone` |
| Navegação | `go_router` |
| Testes | `flutter_test`, `mocktail` |
| CI | GitHub Actions (analyze, testes, build do APK) |

As escolhas e alternativas estão explicadas em [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Como rodar

Pré-requisitos: Flutter SDK (stable), VS Code com a extensão Flutter e um emulador ou aparelho. O passo a passo de cada plataforma está em [docs/ANDROID.md](docs/ANDROID.md) e [docs/IOS.md](docs/IOS.md).

```bash
git clone https://github.com/DevCletoMattos/kaizen.git
cd kaizen
flutter pub get
flutter run
```

Comandos úteis:

```bash
flutter analyze          # análise estática
flutter test             # testes
flutter test --coverage  # testes com cobertura
flutter build apk --release
```

## Documentação

| Documento | Conteúdo |
|---|---|
| [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) | Contexto do projeto para pessoas e para o Claude (importado pelo `CLAUDE.md`) |
| [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md) | Histórias de usuário e escopo do MVP |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Arquitetura, estrutura de pastas e decisões (ADRs) |
| [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) | Tokens de design e como viram `ThemeData` |
| [docs/FIGMA_GUIDE.md](docs/FIGMA_GUIDE.md) | Roteiro passo a passo para montar o design no Figma |
| [docs/SECURITY_GUIDELINES.md](docs/SECURITY_GUIDELINES.md) | Boas práticas de segurança e privacidade |
| [docs/TEST_STRATEGY.md](docs/TEST_STRATEGY.md) | O que testar e como |
| [docs/ANDROID.md](docs/ANDROID.md) | Ambiente, emulador, aparelho e builds no Android |
| [docs/IOS.md](docs/IOS.md) | Ambiente, simulador, iPhone e builds no iOS (exige Mac) |
| [docs/RELEASE.md](docs/RELEASE.md) | Versionamento, CI e publicação |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Git flow, commits e pull requests |
| [CHANGELOG.md](CHANGELOG.md) | Histórico de versões |

## Referências de estudo

Este é um projeto de aprendizado. As fontes oficiais usadas como base:

- [Documentação do Flutter](https://docs.flutter.dev/): referência de widgets, plataformas, testes e publicação
- [Roteiro prático do Flutter](https://docs.flutter.dev/learn/pathway): trilha de aprendizado recomendada pelo time do Flutter

## Download

O APK de cada versão fica em [Releases](https://github.com/DevCletoMattos/kaizen/releases).

## Roadmap

O design do Figma entra em fases: primeiro o que faz parte do MVP, depois o resto (barra inferior, tela Progresso, repetição por dia da semana e meta diária).

- [x] v0.1.0: CRUD de hábitos e check-in diário
- [x] v0.2.0: detalhe com streak e calendário
- [ ] v0.3.0: lembretes e tema escuro (tema escuro pronto; **próximo passo: lembretes, US11**)
- [ ] v1.0.0: APK no GitHub Releases

Também já estão prontos: logo e ícone do app, splash animada, escolha de ícone e cor, e a tela Hoje no estilo do Figma. Nenhuma versão foi lançada ainda; o que já entrou está no [CHANGELOG.md](CHANGELOG.md), em "Não lançado".

- [ ] Depois: Play Store (teste interno) e TestFlight

## Autor

**Cleto Mattos** · [GitHub](https://github.com/DevCletoMattos)

## Licença

[MIT](LICENSE)

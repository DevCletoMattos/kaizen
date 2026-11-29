# Estratégia de Testes

Objetivo: confiança para mudar o código sem medo, focando onde os bugs mais aparecem neste app, que é a lógica de datas e streak.

## Pirâmide

| Nível | Quantidade | O que cobre | Ferramenta |
|---|---|---|---|
| Unitário | Muitos | Streak, datas, validações, mapeamento de modelos | `flutter test` |
| Repositório | Alguns | CRUD e check-ins no SQLite real em memória | `sqflite_common_ffi` |
| Widget | Alguns | Telas e componentes com repositório fake | `flutter_test`, `mocktail` |
| Integração | 1 a 2 (P2) | Fluxo completo em emulador | `integration_test` |
| Manual | Por release | Notificações, permissões, temas, aparelho real | checklist abaixo |

Meta de cobertura: **90%+ em `domain/`**, sem meta rígida no resto. Cobertura é indicador, não objetivo.

## 1. Testes unitários: streak (prioridade máxima)

`lib/features/habits/domain/streak_calculator.dart` é Dart puro e recebe a data de "hoje" como parâmetro. Nunca chame `DateTime.now()` dentro da lógica, senão o teste depende do dia em que roda.

```dart
int currentStreak(Iterable<String> checkIns, {required DateTime today});
int bestStreak(Iterable<String> checkIns, {required DateTime today});
```

Casos obrigatórios:

| # | Cenário | Esperado |
|---|---|---|
| 1 | Sem check-ins | atual 0, melhor 0 |
| 2 | Só hoje | atual 1 |
| 3 | Hoje e ontem | atual 2 |
| 4 | Ontem e anteontem, hoje ainda não | atual 2 (não zera antes do dia acabar) |
| 5 | Último check-in anteontem | atual 0 |
| 6 | Buraco no meio (3 dias, falha, 2 dias até hoje) | atual 2, melhor 3 |
| 7 | Virada de mês (31/01 → 01/02) | conta como consecutivo |
| 8 | Virada de ano (31/12 → 01/01) | consecutivo |
| 9 | Ano bissexto (28/02 → 29/02 → 01/03) | consecutivo |
| 10 | Datas fora de ordem na entrada | mesmo resultado |
| 11 | Check-in em data futura (dado corrompido) | ignorado |
| 12 | Dia de troca de horário de verão | consecutivo (por isso usamos datas, não horas) |

Exemplo:

```dart
test('não zera a sequência se hoje ainda não teve check-in', () {
  final today = DateTime(2026, 3, 10);
  final checkIns = {'2026-03-08', '2026-03-09'};

  expect(currentStreak(checkIns, today: today), 2);
});
```

Também unitários: `date_utils` (ida e volta `DateTime` ↔ `YYYY-MM-DD`), validação do nome do hábito, `Habit.toMap/fromMap` com valores desconhecidos de ícone/cor.

## 2. Testes do repositório

Rode o sqflite no computador com `sqflite_common_ffi` e banco em memória (`inMemoryDatabasePath`), criando o esquema real.

- Criar, ler, editar e excluir hábito
- `toggleCheckIn` duas vezes no mesmo dia volta ao estado inicial
- Excluir hábito apaga os check-ins (confirma `foreign_keys = ON`)
- Buscar check-ins de um intervalo de datas (mês do calendário)
- Migração de esquema: abrir um banco na versão N-1 e atualizar (quando houver a primeira migração)

## 3. Testes de widget

Use `ProviderScope(overrides: [habitRepositoryProvider.overrideWithValue(fakeRepo)])` e um relógio fixo injetado via provider.

Mínimo para o MVP:

- **Lista vazia:** mostra o estado vazio e o botão "Criar hábito".
- **Check-in:** tocar no `CheckInButton` chama o repositório e mostra o estado "feito".
- **Formulário:** salvar com nome vazio mostra erro; com nome válido chama `create`.
- **Detalhe:** mostra o número da sequência e marca os dias certos no calendário.

Boas práticas:
- Encontre widgets por texto ou por `Key` estável (`Key('checkin-button-1')`), não por posição.
- Rode o mesmo teste nos temas claro e escuro quando o visual depender do tema.
- Golden tests são opcionais (P2); se usar, gere sempre na mesma plataforma (o CI Linux).

## 4. Análise estática

- `analysis_options.yaml` incluindo `package:flutter_lints/flutter.yaml`, com regras extras sugeridas: `prefer_const_constructors`, `prefer_final_locals`, `avoid_print`, `require_trailing_commas`.
- `flutter analyze` deve passar sem nenhum aviso. O CI falha se houver.
- `dart format --set-exit-if-changed .` no CI.

## 5. CI

Em todo push e PR para `main` (ver `.github/workflows/ci.yml`):

1. `flutter pub get`
2. `dart format --set-exit-if-changed .`
3. `flutter analyze`
4. `flutter test --coverage`
5. `flutter build apk --debug` (garante que compila)

PR só é mesclado com o CI verde.

## 6. Teste manual antes de cada release

Em pelo menos um aparelho ou emulador Android (e iOS quando disponível):

- [ ] Instalação limpa: estado vazio aparece
- [ ] Criar, editar e excluir hábito
- [ ] Check-in e desfazer; fechar e reabrir o app mantém os dados
- [ ] Streak correto após marcar dias passados no calendário
- [ ] Lembrete: pedir permissão, receber notificação, tocar e abrir o app
- [ ] Permissão de notificação negada: app continua funcionando
- [ ] Lembrete continua após reiniciar o aparelho (Android)
- [ ] Tema claro e escuro
- [ ] Fonte do sistema grande e TalkBack/VoiceOver nas telas principais
- [ ] Atualizar a partir da versão anterior sem perder dados

## Convenções

- Arquivos de teste espelham `lib/` e terminam em `_test.dart`.
- Nome do teste descreve o comportamento em português: `'mostra erro quando o nome está vazio'`.
- Estrutura Arrange / Act / Assert, um comportamento por teste.
- Bug encontrado vira teste que falha antes da correção.

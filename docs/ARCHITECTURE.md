# Arquitetura

## Visão geral

Arquitetura em camadas simples, organizada por funcionalidade (feature-first). Para um app de 3 telas isso é suficiente e já ensina a separar interface, regra de negócio e dados.

```
┌──────────────────────────────┐
│ presentation                 │  Telas, widgets, providers (Riverpod)
└──────────────┬───────────────┘
               │ chama
┌──────────────▼───────────────┐
│ domain                       │  Entidades e regras (Dart puro)
│ Habit, CheckIn, StreakCalc.  │
└──────────────▲───────────────┘
               │ implementa/usa
┌──────────────┴───────────────┐
│ data                         │  HabitRepository + sqflite
└──────────────────────────────┘
        services/notification_service.dart (lembretes)
```

Regra de dependência: `presentation` → `domain` ← `data`. O `domain` não conhece Flutter nem banco.

## Modelo de dados

```sql
CREATE TABLE habits (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  name          TEXT    NOT NULL,
  icon          TEXT    NOT NULL,          -- chave de uma lista fixa, ex.: 'water'
  color         TEXT    NOT NULL,          -- chave de uma lista fixa, ex.: 'blue'
  reminder_time TEXT,                      -- 'HH:mm' ou NULL
  created_at    TEXT    NOT NULL           -- ISO 8601
);

CREATE TABLE check_ins (
  habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
  date     TEXT    NOT NULL,               -- 'YYYY-MM-DD' no fuso local
  PRIMARY KEY (habit_id, date)
);
```

- A chave primária composta garante um check-in por dia por hábito.
- `ON DELETE CASCADE` precisa de `PRAGMA foreign_keys = ON` ao abrir o banco.
- Mudanças de esquema usam `version` e `onUpgrade` do sqflite, com uma migração por versão.

## Fluxo de um check-in

1. Usuário toca no hábito na lista.
2. O widget chama `ref.read(habitsProvider.notifier).toggleToday(habitId)`.
3. O notifier chama `HabitRepository.toggleCheckIn(habitId, today)`.
4. O repositório insere ou apaga a linha em `check_ins`.
5. O notifier atualiza o estado; a lista e o streak são redesenhados.

## Providers principais (sugestão)

| Provider | Tipo | Responsabilidade |
|---|---|---|
| `databaseProvider` | `Provider<Database>` | Banco aberto no `main()` e injetado via override |
| `habitRepositoryProvider` | `Provider<HabitRepository>` | Acesso a dados |
| `habitsProvider` | `AsyncNotifierProvider` | Lista de hábitos + check-ins de hoje, ações de CRUD e toggle |
| `habitDetailProvider(id)` | `FutureProvider.family` | Hábito, check-ins do mês, streaks |
| `notificationServiceProvider` | `Provider` | Agendar e cancelar lembretes |

Nos testes, `ProviderScope(overrides: [...])` troca o repositório por um fake.

---

## Registro de decisões (ADRs)

Cada decisão importante tem um registro curto. Para uma nova decisão, copie o modelo no fim e numere em sequência. Decisões marcadas como **sugestão** foram propostas na criação da documentação e podem ser revistas antes de começar o código.

### ADR-001: Flutter como framework

- **Status:** aceito
- **Contexto:** um código para Android e iOS, aprendizado de mobile profissional.
- **Decisão:** Flutter, canal stable.
- **Consequências:** uma base de código; é preciso aprender Dart. Build iOS exige um Mac (ou CI com macOS).

### ADR-002: Riverpod para estado

- **Status:** proposto (**sugestão**)
- **Contexto:** precisamos compartilhar estado entre telas e testar com facilidade.
- **Opções:** Provider (mais simples, muito material antigo), Riverpod (sucessor do Provider, mesmo autor), Bloc (mais verboso).
- **Decisão:** Riverpod, sem geração de código no início (`flutter_riverpod` puro).
- **Por quê:** não depende do `BuildContext`, overrides deixam os testes simples e é muito usado no mercado.
- **Consequências:** curva de aprendizado um pouco maior que a do Provider. Se ficar pesado, trocar por Provider é viável porque o domínio não depende disso.

### ADR-003: sqflite para armazenamento local

- **Status:** proposto (**sugestão**)
- **Contexto:** dados pequenos e relacionais (hábitos e check-ins por data), só no aparelho.
- **Opções:** Hive (chave-valor, rápido; o pacote original parou de ser mantido e há o fork `hive_ce`), sqflite (SQLite, maduro), Drift (SQLite tipado, gera código), Isar.
- **Decisão:** sqflite.
- **Por quê:** pacote maduro e mantido, a chave composta resolve "um check-in por dia" no próprio banco, consultas por intervalo de datas são simples em SQL e ensina SQL, que vale para qualquer stack.
- **Consequências:** mapeamento manual (`toMap`/`fromMap`) e migrações escritas à mão. Testes do repositório usam `sqflite_common_ffi` para rodar no computador.

### ADR-004: datas de check-in como texto local `YYYY-MM-DD`

- **Status:** aceito
- **Contexto:** guardar timestamps causa bugs de fuso horário e horário de verão (um check-in às 23h pode cair no dia seguinte em UTC).
- **Decisão:** check-in é um dia do calendário local, guardado como `YYYY-MM-DD`. Conversões só em `date_utils.dart`.
- **Consequências:** se a pessoa viajar de fuso, o dia é o do aparelho no momento do check-in, o que é o comportamento esperado.

### ADR-005: go_router para navegação

- **Status:** proposto (**sugestão**)
- **Decisão:** `go_router` com rotas nomeadas (`/`, `/habit/new`, `/habit/:id`, `/habit/:id/edit`).
- **Por quê:** pacote oficial do time Flutter, rotas declarativas e prontas para deep link da notificação.
- **Alternativa:** `Navigator.push` simples, aceitável para 3 telas se quiser menos dependências.

### ADR-006: notificações locais

- **Status:** aceito
- **Decisão:** `flutter_local_notifications` com `zonedSchedule` diário e o pacote `timezone`. O id da notificação é o id do hábito.
- **Consequências:** Android 13+ exige a permissão `POST_NOTIFICATIONS`; iOS pede permissão em tempo de execução. Lembretes precisam ser reagendados ao editar o hábito e cancelados ao excluir.

### Modelo de ADR

```markdown
### ADR-00X: título curto

- **Status:** proposto | aceito | substituído por ADR-00Y
- **Contexto:** qual problema ou pergunta
- **Opções:** o que foi considerado
- **Decisão:** o que foi escolhido
- **Consequências:** o que fica mais fácil e o que fica mais difícil
```

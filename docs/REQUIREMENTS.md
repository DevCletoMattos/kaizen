# Requisitos do MVP

## Visão

Ajudar uma pessoa a manter hábitos diários com o mínimo de atrito: abrir o app, tocar no hábito, pronto. Ver a sequência crescer é a motivação.

**Persona:** pessoa que quer criar 1 a 5 hábitos simples (beber água, ler, caminhar) e não quer criar conta nem pagar.

## Histórias de usuário

Prioridade: **P0** = obrigatório no MVP, **P1** = desejável no MVP, **P2** = depois do MVP.

### Hábitos

| ID | História | Prioridade |
|---|---|---|
| US01 | Como usuário, quero criar um hábito com nome, ícone e cor, para identificá-lo rápido. | P0 |
| US02 | Como usuário, quero editar um hábito, para corrigir nome, ícone, cor ou lembrete. | P0 |
| US03 | Como usuário, quero excluir um hábito com confirmação, para não apagar por engano. | P0 |
| US04 | Como usuário, quero ver todos os meus hábitos em uma lista, com o estado de hoje. | P0 |

**Critérios de aceite (US01/US02):**
- Nome obrigatório, de 1 a 40 caracteres, sem espaços só nas pontas.
- Ícone e cor escolhidos de uma lista fixa; existe um valor padrão.
- Salvar volta para a tela anterior e a lista já mostra a mudança.

**Critérios de aceite (US03):**
- Diálogo de confirmação antes de excluir.
- Excluir um hábito apaga também seus check-ins e cancela seu lembrete.

**Critérios de aceite (US04):**
- Lista vazia mostra uma mensagem e um botão para criar o primeiro hábito.

### Check-in

| ID | História | Prioridade |
|---|---|---|
| US05 | Como usuário, quero marcar um hábito como feito hoje com um toque. | P0 |
| US06 | Como usuário, quero desmarcar o check-in de hoje, caso tenha tocado sem querer. | P0 |
| US07 | Como usuário, quero marcar ou desmarcar dias passados no calendário. | P1 |

**Critérios de aceite:**
- No máximo um check-in por hábito por dia.
- O check-in é salvo na hora e sobrevive a fechar o app.
- Não é possível marcar dias futuros.

### Progresso

| ID | História | Prioridade |
|---|---|---|
| US08 | Como usuário, quero ver minha sequência atual de dias, para me manter motivado. | P0 |
| US09 | Como usuário, quero ver minha melhor sequência. | P1 |
| US10 | Como usuário, quero ver um calendário do mês com os dias feitos destacados. | P0 |

Regra de sequência: ver "Regra de streak" em `PROJECT_CONTEXT.md`.

### Lembretes e aparência

| ID | História | Prioridade |
|---|---|---|
| US11 | Como usuário, quero receber uma notificação diária no horário que escolhi. | P1 |
| US12 | Como usuário, quero que o app siga o tema claro ou escuro do sistema. | P0 |
| US13 | Como usuário, quero escolher o tema manualmente nas configurações. | P2 |
| US14 | Como usuário, quero ver uma abertura curta com a marca do app, sem atrasar o uso. | P1 |

**Critérios de aceite (US11):**
- O app pede permissão de notificação só quando o usuário ativa um lembrete.
- Se a permissão for negada, o app continua funcionando e mostra como ativar depois.
- Tocar na notificação abre o app.

**Critérios de aceite (US14):**
- A splash nativa e a animada começam iguais (mesma cor de fundo, mesmo símbolo no mesmo lugar), sem salto na troca.
- A animação dura no máximo 1 s e o banco abre antes dela, sem espera extra.
- Com "remover animações" ligado no aparelho, o app vai direto para a lista.
- Funciona no tema claro e no escuro.

## Requisitos não funcionais

- **Offline:** nenhuma funcionalidade depende de internet.
- **Desempenho:** abrir o app e mostrar a lista em menos de 1 s em um aparelho intermediário; check-in sem atraso perceptível.
- **Acessibilidade:** áreas de toque de pelo menos 48x48 dp, contraste AA, rótulos de leitor de tela nos botões de ícone, layout funcionando com fonte do sistema em 130%.
- **Plataformas:** Android 7.0 (API 24) ou superior e iOS 15 ou superior (mínimos do Flutter 3.50; ver `ANDROID.md` e `IOS.md`).
- **Privacidade:** nenhum dado sai do aparelho. Ver `SECURITY_GUIDELINES.md`.

## Fora do escopo do MVP

Login, sincronização na nuvem, backup/exportação, hábitos semanais ou com metas numéricas, estatísticas, widgets de tela inicial, múltiplos idiomas.

## Definição de pronto (DoD)

Uma história está pronta quando:
- [ ] Critérios de aceite atendidos
- [ ] Testes escritos para a regra de negócio envolvida
- [ ] `flutter analyze` e `flutter test` passando no CI
- [ ] Funciona em tema claro e escuro
- [ ] PR revisado e mesclado em `main`

# Como contribuir

Mesmo sendo um projeto de uma pessoa, seguimos o fluxo de um time: isso é parte do aprendizado e é o que recrutadores procuram no histórico do GitHub.

## Ambiente

1. Instale o Flutter (stable) e rode `flutter doctor` até tudo ficar ✓.
2. VS Code com as extensões **Flutter** e **Dart**.
3. Prepare a plataforma: [docs/ANDROID.md](docs/ANDROID.md) e, se tiver um Mac, [docs/IOS.md](docs/IOS.md).
4. `flutter pub get` e `flutter run`.

Configuração sugerida do VS Code (`.vscode/settings.json`):

```json
{
  "editor.formatOnSave": true,
  "editor.codeActionsOnSave": { "source.organizeImports": "explicit" },
  "dart.lineLength": 80
}
```

## Fluxo de branches (GitHub Flow)

`main` está sempre estável e passando no CI. Todo trabalho acontece em uma branch curta:

```
main ──●────────●────────●──── (tag v0.1.0)
        \      /  \     /
  feat/lista-habitos   fix/streak-virada-mes
```

| Prefixo | Uso | Exemplo |
|---|---|---|
| `feat/` | funcionalidade nova | `feat/check-in-diario` |
| `fix/` | correção de bug | `fix/streak-virada-mes` |
| `docs/` | documentação | `docs/readme-prints` |
| `test/` | só testes | `test/repositorio-habitos` |
| `refactor/` | mudança interna sem alterar comportamento | `refactor/extrair-habit-card` |
| `chore/` | configuração, dependências, CI, release | `chore/release-v0.2.0` |

Passos:

```bash
git checkout main && git pull
git checkout -b feat/check-in-diario
# ... código + testes ...
git add . && git commit -m "feat: adiciona check-in diário na lista"
git push -u origin feat/check-in-diario
# abra o PR no GitHub
```

> Por que não Git Flow completo (`develop`, `release`, `hotfix`)? Para um app pequeno com uma pessoa, o GitHub Flow é mais simples e é o mais usado em times modernos. As branches `release/` aparecem só no momento de preparar uma versão (ver `docs/RELEASE.md`).

## Commits: Conventional Commits

Formato: `tipo(escopo opcional): descrição no imperativo, minúscula, sem ponto final`

| Tipo | Quando |
|---|---|
| `feat` | funcionalidade nova |
| `fix` | correção de bug |
| `docs` | só documentação |
| `test` | adicionar ou ajustar testes |
| `refactor` | refatoração sem mudar comportamento |
| `style` | formatação, sem mudar lógica |
| `perf` | melhoria de desempenho |
| `build` | dependências, configuração de build |
| `ci` | GitHub Actions |
| `chore` | outras tarefas (release, limpeza) |

Exemplos:

```
feat(habits): adiciona formulário de criação de hábito
fix(streak): considera ontem quando hoje ainda não teve check-in
test(streak): cobre virada de ano e ano bissexto
docs: adiciona prints ao README
ci: roda testes com cobertura
chore(release): v0.2.0
```

Mudança que quebra compatibilidade (ex.: migração de banco sem volta): `feat!:` e um rodapé `BREAKING CHANGE: ...`.

Dicas: commits pequenos, um assunto por commit. Se a mensagem precisa de "e", talvez sejam dois commits.

## Pull Requests

- Um PR por funcionalidade ou correção, de preferência com menos de ~400 linhas alteradas.
- Título no padrão Conventional Commits (vira o commit no squash).
- Preencha o template (`.github/pull_request_template.md`).
- CI verde obrigatório.
- Revise o próprio diff no GitHub antes de mesclar; peça revisão ao Claude se quiser uma segunda leitura.
- Mescle com **Squash and merge** e apague a branch.

### Proteção da `main` (configure em Settings → Branches)

- Exigir pull request antes de mesclar
- Exigir que o check do CI passe
- Bloquear force push

## Issues

Crie uma issue para cada história de `docs/REQUIREMENTS.md` (ex.: "US05 Check-in diário") e ligue o PR com `Closes #12`. Use um GitHub Project (quadro Kanban: A fazer / Fazendo / Feito) para acompanhar. Rótulos sugeridos: `feature`, `bug`, `docs`, `good first issue`.

## Checklist do PR

- [ ] `dart format .` e `flutter analyze` sem avisos
- [ ] `flutter test` passando
- [ ] Testes novos para regra de negócio nova
- [ ] Testado em tema claro e escuro
- [ ] `CHANGELOG.md` atualizado em "Não lançado" (se mudou algo visível para o usuário)

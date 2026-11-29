# Diretrizes de Segurança e Privacidade

O Kaizen é offline, sem login e sem servidor, então a superfície de ataque é pequena. Mesmo assim, um projeto profissional trata segurança desde o início. Este guia é proporcional ao app.

## 1. Dados e privacidade

- **Quais dados:** nome do hábito, ícone, cor, horário do lembrete e datas de check-in. Nada de nome, e-mail, localização ou identificadores do aparelho.
- **Onde ficam:** só no banco SQLite dentro do armazenamento privado do app (sandbox do Android/iOS).
- **O que sai do aparelho:** nada. O app não deve ter permissão de internet em release, nem SDKs de analytics, anúncios ou crash reporting no MVP.
- **Criptografia do banco:** não necessária no MVP, pois os dados não são sensíveis e o sistema já isola o app. Reavaliar se o app passar a guardar dados de saúde ou anotações pessoais.
- **Backup do sistema:** Android Auto Backup e iCloud podem copiar o banco. Isso é aceitável e útil para o usuário; documente na política de privacidade.

## 2. Permissões

Peça só o necessário e só quando for usado.

| Permissão | Plataforma | Quando pedir |
|---|---|---|
| `POST_NOTIFICATIONS` | Android 13+ | Ao ativar o primeiro lembrete |
| Notificações | iOS | Ao ativar o primeiro lembrete |
| `RECEIVE_BOOT_COMPLETED` | Android | Necessária para reagendar lembretes após reiniciar o aparelho |
| `SCHEDULE_EXACT_ALARM` | Android | **Evitar.** Usar agendamento inexato; alguns minutos de atraso no lembrete não importam |

- Não adicionar `INTERNET` no `AndroidManifest.xml` de `main`. O Flutter coloca essa permissão só no manifest de `debug` (para hot reload).
- Revise o manifest final a cada release (`flutter build apk` e confira o merged manifest).

## 3. Código e dados de entrada

- Use sempre consultas parametrizadas no sqflite (`where: 'id = ?', whereArgs: [id]`). Nunca monte SQL concatenando texto do usuário.
- Valide o nome do hábito (1 a 40 caracteres, `trim()`).
- Ícone e cor são chaves de listas fixas; valores desconhecidos vindos do banco caem no padrão em vez de quebrar o app.
- Não usar `print` com dados do usuário; use `debugPrint` ou `dart:developer` `log`, que não aparecem em release.

## 4. Segredos e repositório público

O repositório é público, então:

- **Nunca** commitar: keystore Android (`*.jks`, `*.keystore`), `key.properties`, certificados e perfis iOS (`*.p12`, `*.mobileprovision`), `google-services.json`/`GoogleService-Info.plist` (se um dia usar Firebase), arquivos `.env`.
- Adicione ao `.gitignore`:
  ```
  *.jks
  *.keystore
  android/key.properties
  *.p12
  *.mobileprovision
  .env
  ```
- No CI, segredos ficam em **GitHub → Settings → Secrets and variables → Actions** (ex.: keystore em base64). Ver `RELEASE.md`.
- Ative **Secret scanning** e **Push protection** em Settings → Code security do repositório (grátis para repositórios públicos).
- Se um segredo vazar: considere-o comprometido, gere um novo e remova-o do histórico. Apagar em um commit novo não basta.

## 5. Dependências

- Prefira pacotes com selo "Verified publisher" ou muito usados no pub.dev, com manutenção recente.
- Commite o `pubspec.lock` (é um app, não uma biblioteca), para builds reproduzíveis.
- Ative o **Dependabot** para `pub` e `github-actions` (`.github/dependabot.yml`), com atualização mensal.
- Rode `flutter pub outdated` antes de cada release.

## 6. Build de release

- Assine o APK/AAB com uma chave de release própria, guardada fora do repositório e com backup. Perder a keystore impede atualizar o app na Play Store (a não ser com Play App Signing, que é recomendado).
- Considere `--obfuscate --split-debug-info=build/symbols` no build de release. Não é proteção forte, mas é boa prática e reduz o tamanho.
- `android:allowBackup` pode ficar ativo (ver item 1).

## 7. Política de privacidade

Lojas exigem uma política mesmo para apps sem coleta de dados. Um texto curto basta, publicado em `PRIVACY.md` ou GitHub Pages:

> O Kaizen não coleta, envia nem compartilha nenhum dado. Todas as informações ficam armazenadas apenas no seu aparelho e são apagadas ao desinstalar o app.

## Checklist antes de cada release

- [ ] Nenhum segredo no repositório (secret scanning sem alertas)
- [ ] Manifest de release sem `INTERNET` e sem permissões extras
- [ ] Dependências revisadas (`flutter pub outdated`, alertas do Dependabot)
- [ ] Consultas SQL parametrizadas
- [ ] APK assinado com a chave de release

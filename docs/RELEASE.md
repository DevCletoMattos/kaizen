# Guia de Release e Deploy

## Versionamento

[Semantic Versioning](https://semver.org/lang/pt-BR/): `MAJOR.MINOR.PATCH`.

- `PATCH` (0.1.1): correção de bug
- `MINOR` (0.2.0): funcionalidade nova compatível
- `MAJOR` (1.0.0): primeira versão estável pública, ou mudança grande

No `pubspec.yaml`, `version: 0.2.0+3` significa nome `0.2.0` e número de build `3`. O número de build **sempre aumenta** a cada release (as lojas exigem).

## Passo a passo de uma release

1. Garanta que `main` está verde no CI.
2. Rode o checklist manual de `TEST_STRATEGY.md` e o de `SECURITY_GUIDELINES.md`.
3. Crie a branch `release/vX.Y.Z`, atualize `version` no `pubspec.yaml` e mova os itens de "Não lançado" para a nova versão no `CHANGELOG.md`.
4. Abra PR `chore(release): vX.Y.Z`, aguarde o CI e mescle.
5. Crie e envie a tag:
   ```bash
   git checkout main && git pull
   git tag -a vX.Y.Z -m "vX.Y.Z"
   git push origin vX.Y.Z
   ```
6. O workflow `release.yml` gera o APK assinado e cria a GitHub Release com o APK anexado.
7. Edite a Release no GitHub colando a seção do CHANGELOG e prints, se houver.

## Assinatura Android

Gere a chave uma vez, **fora do repositório**, e faça backup em lugar seguro:

```bash
keytool -genkey -v -keystore ~/kaizen-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias kaizen
```

Local: crie `android/key.properties` (no `.gitignore`):

```properties
storePassword=...
keyPassword=...
keyAlias=kaizen
storeFile=/caminho/para/kaizen-release.jks
```

E configure `signingConfigs.release` em `android/app/build.gradle(.kts)` lendo esse arquivo (seguir o guia oficial "Build and release an Android app" do Flutter).

No GitHub (Settings → Secrets and variables → Actions):

| Secret | Conteúdo |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -i kaizen-release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | senha do keystore |
| `ANDROID_KEY_ALIAS` | `kaizen` |
| `ANDROID_KEY_PASSWORD` | senha da chave |

## Workflow de release (exemplo)

`.github/workflows/release.yml`:

```yaml
name: Release

on:
  push:
    tags: ['v*.*.*']

permissions:
  contents: write

jobs:
  android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-java@v6
        with:
          distribution: temurin
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true
      - run: flutter pub get
      - run: flutter test

      - name: Preparar keystore
        run: |
          echo "${{ secrets.ANDROID_KEYSTORE_BASE64 }}" | base64 -d > android/app/release.jks
          cat > android/key.properties <<EOF
          storePassword=${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
          keyPassword=${{ secrets.ANDROID_KEY_PASSWORD }}
          keyAlias=${{ secrets.ANDROID_KEY_ALIAS }}
          storeFile=release.jks
          EOF

      - run: flutter build apk --release --obfuscate --split-debug-info=build/symbols

      - name: Renomear APK
        run: mv build/app/outputs/flutter-apk/app-release.apk kaizen-${{ github.ref_name }}.apk

      - uses: softprops/action-gh-release@v2
        with:
          files: kaizen-${{ github.ref_name }}.apk
          generate_release_notes: true
```

> As versões das actions (como `@v7` e `@v2`) eram as atuais quando este guia foi escrito; o Dependabot avisa quando houver novas.

## Etapa 2: Google Play (depois da v1.0.0)

1. Conta de desenvolvedor Google Play (taxa única).
2. Ativar **Play App Signing** (o Google guarda a chave final; sua chave vira a de upload).
3. Gerar o bundle: `flutter build appbundle --release`.
4. Criar o app no Play Console: ficha da loja, ícone 512x512, imagem de destaque, prints, classificação de conteúdo, seção **Segurança dos dados** ("nenhum dado coletado") e link da política de privacidade.
5. Subir para a faixa de **teste interno**, depois fechado/aberto e só então produção. Contas pessoais novas costumam exigir um período de teste fechado com testadores antes da produção; confira as regras atuais no Play Console.
6. Opcional: automatizar com `fastlane supply` ou a action `r0adkll/upload-google-play`.

## Etapa 3: iOS / TestFlight (depois)

Requer Mac com Xcode (ou runner `macos` no CI) e conta Apple Developer (anual).

1. Definir o Bundle ID (ex.: `io.github.devcletomattos.kaizen`) no Xcode e no App Store Connect.
2. Configurar assinatura automática no Xcode com seu time.
3. `flutter build ipa --release`.
4. Enviar com o app **Transporter** ou Xcode → Organizer.
5. Em App Store Connect → TestFlight, adicionar testadores.
6. Preencher a **App Privacy** ("Data Not Collected").

## Identidade do app

| Item | Valor (sugestão) |
|---|---|
| Nome exibido | Kaizen |
| Application ID / Bundle ID | `io.github.devcletomattos.kaizen` |
| Ícone | gerado com `flutter_launcher_icons` a partir do Figma (1024x1024) |
| Splash | `flutter_native_splash` com a cor `surface` |

> O ID não pode mudar depois de publicado na loja. Decida antes da primeira publicação.

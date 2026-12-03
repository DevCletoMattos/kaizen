# Guia de desenvolvimento Android

Como preparar o ambiente, rodar e depurar o Kaizen no Android. Este guia cobre só o que é específico do projeto; para detalhes, veja a [documentação do Flutter](https://docs.flutter.dev/) e o [roteiro prático](https://docs.flutter.dev/learn/pathway).

## Configuração do projeto

| Item | Valor | Onde fica |
|---|---|---|
| Application ID | `io.github.devcletomattos.kaizen` | `android/app/build.gradle.kts` (`applicationId`) |
| Namespace | `io.github.devcletomattos.kaizen` | `android/app/build.gradle.kts` (`namespace`) |
| Nome exibido | Kaizen | `android/app/src/main/AndroidManifest.xml` (`android:label`) |
| Versão mínima | Android 7.0 (API 24) | padrão do Flutter (`flutter.minSdkVersion`) |
| Versão alvo / compilação | API 36 | padrão do Flutter (`flutter.targetSdkVersion`) |
| Versão do app | `version` do `pubspec.yaml` | `0.1.0+1` vira `versionName 0.1.0` e `versionCode 1` |
| Java | JDK 17 | `compileOptions` no `build.gradle.kts` |

> Os valores de SDK vêm do Flutter 3.50 e mudam quando o Flutter é atualizado. Confira com `flutter doctor -v` e no `build.gradle.kts`.

## 1. Preparar o ambiente

1. Instale o [Flutter](https://docs.flutter.dev/get-started/install) (canal stable) e adicione ao `PATH`.
2. Instale o [Android Studio](https://developer.android.com/studio). Ele traz o Android SDK, o emulador e um JDK compatível.
3. No Android Studio, abra **Settings → Languages & Frameworks → Android SDK** e marque:
   - **SDK Platforms:** a API mais recente (36)
   - **SDK Tools:** Android SDK Command-line Tools, Android SDK Build-Tools, Android Emulator, Android SDK Platform-Tools
4. Aceite as licenças e confira o ambiente:
   ```bash
   flutter doctor --android-licenses
   flutter doctor
   ```
   A linha **Android toolchain** precisa ficar com ✓.

O Android Studio só é necessário para o SDK e o emulador. O código é escrito no VS Code.

## 2. Emulador

No Android Studio: **Device Manager → Create Virtual Device**.

Crie dois emuladores:

| Emulador | Para quê |
|---|---|
| Pixel recente com **API 36** | Uso diário |
| Aparelho simples com **API 24** | Conferir se o app funciona na versão mínima antes de cada release |

Dica: escolha imagens **x86_64** (ou **arm64** em Mac com Apple Silicon) com "Google APIs". No Windows, ative a virtualização na BIOS e o **Windows Hypervisor Platform**, senão o emulador fica muito lento.

## 3. Aparelho físico

Testar em um celular real é a melhor forma de sentir o app (desempenho, notificações, toque).

1. No celular: **Configurações → Sobre o telefone →** toque 7 vezes em **Número da versão** para liberar as Opções do desenvolvedor.
2. Em **Opções do desenvolvedor**, ative **Depuração USB**.
3. Conecte no computador por USB e aceite a autorização no celular.
4. Confira: `flutter devices`.

Sem cabo: em **Opções do desenvolvedor → Depuração por Wi-Fi**, use **Parear com código** e rode `adb pair IP:PORTA` e depois `adb connect IP:PORTA`.

## 4. Rodar e depurar no VS Code

1. Abra a pasta do projeto no VS Code.
2. Escolha o aparelho na barra de status, no canto inferior direito.
3. Pressione **F5** (ou rode `flutter run` no terminal).

| Ação | Atalho no terminal do `flutter run` |
|---|---|
| Hot reload (mantém o estado) | `r` |
| Hot restart (reinicia o app) | `R` |
| Abrir o DevTools | `d` ou pelo link mostrado no terminal |
| Sair | `q` |

Logs: `flutter logs`, ou `adb logcat` para logs do sistema (útil para notificações).

## 5. Arquivos Android que você vai editar

```
android/
  app/
    build.gradle.kts              # applicationId, versão, assinatura de release
    src/
      main/AndroidManifest.xml    # nome do app, permissões, receivers
      debug/AndroidManifest.xml   # permissão INTERNET só para debug (hot reload)
      profile/AndroidManifest.xml
      main/res/mipmap-*/          # ícone do app (gerado pelo flutter_launcher_icons)
  key.properties                  # senhas da assinatura (NUNCA commitar)
```

Regra do projeto: o manifest de `main` **não** deve ter a permissão `INTERNET` (ver `SECURITY_GUIDELINES.md`).

## 6. Configurações planejadas

Quando cada funcionalidade chegar, esta é a parte Android dela:

| Funcionalidade | O que muda no Android |
|---|---|
| Lembretes (`flutter_local_notifications`) | Permissões `POST_NOTIFICATIONS` (Android 13+) e `RECEIVE_BOOT_COMPLETED`; receivers do plugin no manifest; pedir a permissão em tempo de execução. Seguir o README do plugin. |
| Ícone do app | `flutter_launcher_icons` gera os ícones normais e adaptativos (Android 8+) |
| Splash | Feita sem pacote: `drawable/launch_background.xml` (Android 6 a 11), `values-v31/styles.xml` (API de splash do Android 12+) e a cor `splash_background` em `values/` e `values-night/`. Imagens geradas por `tool/generate_brand_images_test.dart` |
| Release assinada | `signingConfigs.release` lendo `key.properties` (ver `RELEASE.md`) |

## 7. Builds

```bash
flutter build apk --debug                 # APK de teste
flutter build apk --release               # APK para o GitHub Releases
flutter build apk --release --split-per-abi   # APKs menores, um por arquitetura
flutter build appbundle --release         # AAB para a Play Store
```

Saídas em `build/app/outputs/flutter-apk/` e `build/app/outputs/bundle/release/`.

Instalar um APK no celular conectado: `flutter install` ou `adb install caminho/do.apk`.

## 8. Problemas comuns

| Sintoma | O que fazer |
|---|---|
| `Android license status unknown` | `flutter doctor --android-licenses` |
| Erro de Gradle depois de atualizar o Flutter | `flutter clean && flutter pub get` e rode de novo |
| Erro de versão do Java | Use o JDK 17 do Android Studio: `flutter config --jdk-dir "<caminho do JDK>"` |
| Emulador muito lento | Ative a virtualização (ver seção 2) e use imagem x86_64 |
| Aparelho não aparece em `flutter devices` | Troque o cabo/porta, reautorize a depuração USB, rode `adb kill-server` |
| Notificação não aparece | Confira a permissão em Configurações → Apps → Kaizen → Notificações e veja `adb logcat` |

## Checklist Android antes de uma release

- [ ] Testado no emulador API 36 e no API 24
- [ ] Testado em pelo menos um celular real
- [ ] `versionCode` maior que o da release anterior
- [ ] Manifest de `main` sem `INTERNET`
- [ ] APK assinado com a chave de release

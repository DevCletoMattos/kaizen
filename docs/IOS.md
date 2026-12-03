# Guia de desenvolvimento iOS

Como preparar o ambiente, rodar e depurar o Kaizen no iOS. Este guia cobre só o que é específico do projeto; para detalhes, veja a [documentação do Flutter](https://docs.flutter.dev/) e o [roteiro prático](https://docs.flutter.dev/learn/pathway).

> **Importante:** compilar para iOS exige um **Mac com Xcode**. No Windows ou no Linux dá para escrever todo o código e testar no Android, mas não dá para rodar no simulador nem no iPhone. Veja as alternativas na seção 7.

## Configuração do projeto

| Item | Valor | Onde fica |
|---|---|---|
| Bundle ID | `io.github.devcletomattos.kaizen` | Xcode → Runner → Signing & Capabilities (`PRODUCT_BUNDLE_IDENTIFIER`) |
| Nome exibido | Kaizen | `ios/Runner/Info.plist` (`CFBundleDisplayName`) |
| Versão mínima | iOS 15.0 | Xcode → Runner → General → Minimum Deployments (`IPHONEOS_DEPLOYMENT_TARGET`) |
| Versão do app | `version` do `pubspec.yaml` | `0.1.0+1` vira `CFBundleShortVersionString 0.1.0` e `CFBundleVersion 1` |

> A versão mínima é o padrão do Flutter 3.50 e pode subir quando o Flutter for atualizado.

## 1. Preparar o ambiente (no Mac)

1. Instale o [Flutter](https://docs.flutter.dev/get-started/install/macos) (canal stable).
2. Instale o **Xcode** pela App Store e depois rode:
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   ```
3. No Xcode, em **Settings → Components**, baixe a plataforma **iOS** (simuladores).
4. Confira o ambiente:
   ```bash
   flutter doctor
   ```
   A linha **Xcode** precisa ficar com ✓. Se o `flutter doctor` pedir CocoaPods ou outra ferramenta para os plugins, instale o que ele indicar.

## 2. Simulador

```bash
open -a Simulator
flutter devices
flutter run
```

No VS Code, o simulador aberto aparece na lista de aparelhos da barra de status. Use um iPhone recente no dia a dia e teste também um modelo menor (como o iPhone SE) para conferir o layout em tela pequena.

O simulador não substitui o aparelho para **notificações** e desempenho; teste esses pontos no iPhone.

## 3. iPhone físico

1. Conecte o iPhone no Mac por cabo e confie no computador.
2. No iPhone: **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor** → ativar e reiniciar.
3. Abra `ios/Runner.xcworkspace` no Xcode (sempre o **.xcworkspace**, nunca o `.xcodeproj`).
4. Em **Runner → Signing & Capabilities**, marque **Automatically manage signing** e escolha seu **Team** (seu Apple ID).
5. Rode `flutter run` com o iPhone selecionado.
6. Na primeira vez, no iPhone: **Ajustes → Geral → VPN e Gerenciamento de Dispositivos** → confiar no seu certificado de desenvolvedor.

Com um Apple ID gratuito o app instalado expira em **7 dias** e precisa ser reinstalado. A conta paga do Apple Developer Program só é necessária para TestFlight e App Store (ver `RELEASE.md`).

## 4. Rodar e depurar no VS Code

Igual ao Android: escolha o aparelho na barra de status e pressione **F5**. No terminal do `flutter run`: `r` hot reload, `R` hot restart, `q` sair.

Logs do sistema (útil para notificações): app **Console** do macOS com o iPhone selecionado, ou a janela **Devices and Simulators** do Xcode.

## 5. Arquivos iOS que você vai editar

```
ios/
  Runner.xcworkspace          # abra este no Xcode
  Runner/
    Info.plist                # nome exibido, textos de permissão
    AppDelegate.swift         # configuração de plugins (ex.: notificações)
    Assets.xcassets/          # ícone do app (gerado pelo flutter_launcher_icons)
  Flutter/                    # gerado pelo Flutter, não editar à mão
```

Não commitar certificados nem perfis (`*.p12`, `*.mobileprovision`). Eles já estão no `.gitignore`.

## 6. Configurações planejadas

| Funcionalidade | O que muda no iOS |
|---|---|
| Lembretes (`flutter_local_notifications`) | Pedir permissão em tempo de execução; configurar o delegate de notificações no `AppDelegate.swift`. Seguir o README do plugin. |
| Ícone do app | `flutter_launcher_icons` gera o ícone 1024x1024 sem transparência (exigência da Apple) |
| Splash | Feita sem pacote: `LaunchScreen.storyboard` com a cor nomeada `LaunchBackground` (clara e escura) e a `LaunchImage` gerada por `tool/generate_brand_images_test.dart` |
| TestFlight / App Store | Conta paga, assinatura e envio (ver `RELEASE.md`) |

## 7. Sem Mac?

| Opção | Como funciona |
|---|---|
| Desenvolver no Android e validar o iOS em marcos | Escreva e teste tudo no Android. Antes de cada release, teste o iOS com uma das opções abaixo. |
| Build no CI com runner macOS | Um job `runs-on: macos-latest` com `flutter build ios --no-codesign` garante que o projeto compila para iOS. Em repositórios públicos, os runners do GitHub são gratuitos. |
| Mac emprestado ou Mac na nuvem | Necessário para rodar no simulador ou no iPhone, e para enviar ao TestFlight. |

## 8. Builds

```bash
flutter build ios --no-codesign   # só compila (útil no CI)
flutter build ipa --release       # gera o .ipa para TestFlight/App Store
```

Saída do `.ipa` em `build/ios/ipa/`.

## 9. Problemas comuns

| Sintoma | O que fazer |
|---|---|
| Erro de assinatura (`No signing certificate`, `Provisioning profile`) | Em Signing & Capabilities, escolha o Team e confira se o Bundle ID é único |
| `Untrusted Developer` no iPhone | Confie no certificado (seção 3, passo 6) |
| Erro de plugins depois de atualizar o Flutter ou um pacote | `flutter clean && flutter pub get` e rode de novo |
| Xcode reclama da versão mínima de um plugin | Suba o Minimum Deployments do Runner para a versão pedida pelo plugin e registre no CHANGELOG |
| App não abre no iPhone depois de uma semana | Normal com Apple ID gratuito; rode `flutter run` de novo |

## Checklist iOS antes de uma release

- [ ] Testado em um simulador recente e em um iPhone pequeno
- [ ] Testado em um iPhone real (notificações)
- [ ] Build number maior que o da release anterior
- [ ] `flutter build ios --no-codesign` sem erros

---
title: "Compilar o Butterfly"
---

1. Instale o Git e a versão do Flutter indicada em `app/pubspec.yaml`
2. Clone o repositório
3. Abra a pasta app do repositório
4. Utilize a ferramenta Flutter para compilar a aplicação
   - `flutter build apk`
   - `flutter build appbundle`
   - [Compilar para a web com suporte para OneNote e utilização offline](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Em seguida, crie uma pasta chamada “Payload”, copie Runner.app para essa pasta e comprima a pasta no formato ZIP. Depois, mude a extensão de “.zip” para “.ipa”.
5. Os ficheiros compilados encontram-se na pasta build

## Compilações sem ligação à Internet

A ferramenta de criação de pacotes separa a preparação online das dependências da compilação com dependências locais. Um único comando Dart suporta Android, Linux, Windows, macOS, iOS e web. Instale a versão do Flutter indicada em `app/pubspec.yaml`, o [rustup](https://rustup.rs) e as ferramentas da plataforma de destino.

| `--platform` | Sistema de compilação   | Requisitos adicionais                                                                                           | Resultado em `app/build/`                                                          |
| ------------ | ----------------------- | --------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| `android`    | Linux, Windows ou macOS | Java e Android SDK com as licenças aceites                                                                      | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                 |
| `linux`      | Linux                   | Bibliotecas de desenvolvimento do Flutter para Linux, CMake, Ninja, Clang e ficheiros de cabeçalho da libsecret | `linux/<arch>/<flavor>/release/bundle/`                                            |
| `windows`    | Windows                 | Ferramentas de compilação do Visual Studio para aplicações Flutter de desktop                                   | `windows/<arch>/<flavor>/runner/Release/`                                          |
| `macos`      | macOS                   | Xcode e ferramentas do projeto para as dependências da Apple                                                    | `macos/Build/Products/Release/butterfly.app`                                       |
| `ios`        | macOS                   | Xcode e ferramentas do projeto para as dependências da Apple                                                    | `ios/iphoneos/Runner.app` (sem assinatura)                      |
| `web`        | Linux, Windows ou macOS | `wasm-pack` 0.15.0 no PATH                                                      | `web/`, incluindo a biblioteca Wasm do OneNote e o service worker para uso offline |

Execute estes comandos na raiz do repositório, escolhendo a mesma plataforma nas duas etapas. Se omitir `--platform`, será usado o sistema operativo do computador de compilação.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Por exemplo, use `--platform linux` para um pacote de desktop Linux ou `--platform web` para a aplicação web. Use `--flavor nightly` para a versão noturna. Por predefinição, é gerada a versão de produção. O comando de compilação memoriza a variante e as arquiteturas preparadas. Se as alterar, repita a preparação.

As opções adicionais `--dart-define=KEY=VALUE` também são guardadas. O comando também aceita `--analyze-size` e `--code-size-directory` para gerar relatórios de tamanho.

Por predefinição, o Android inclui ARMv7, ARM64 e x86_64. Use `--target-platform android-arm64` para preparar um APK menor. O Linux e o Windows usam por predefinição a arquitetura do computador de compilação. No Linux também pode indicar explicitamente um destino compatível, como `--target-platform linux-arm64` num computador ARM64. O Windows usa a arquitetura do computador selecionada pelo Flutter. O macOS prepara bibliotecas para Intel e Apple Silicon. A compilação para iOS destina-se a dispositivos ARM64 sem assinatura de código. A compilação web usa a versão das ferramentas Rust fixada pelo analisador com o destino `wasm32-unknown-unknown`.

As dependências ficam em `.offline-build/<platform>`, incluindo a cache privada do Pub, a cache do Cargo, os pacotes PDFium quando necessários e a cache do Gradle para Android.
Use `--cache-dir /path/to/cache` nos dois comandos para escolher outro local.
Os componentes do Flutter e dos SDKs nativos, as ferramentas Rust instaladas e as caches das ferramentas de compilação nativas permanecem nos locais originais. Entre as duas etapas, mantenha tudo no mesmo computador, incluindo a cache preparada, a cópia do repositório e os diretórios de compilação da plataforma. As compilações para Apple requerem as dependências preparadas dos pacotes CocoaPods e Swift. Para a web são necessárias as ferramentas `wasm-pack` preparadas e a respetiva cache.
Mantenha também disponíveis `tools/.dart_tool` e as dependências do Pub instaladas para a ferramenta.
Execute o script diretamente como indicado acima para que o Dart não resolva dependências automaticamente durante a etapa offline.

A ferramenta substitui o hook de transferência do PDFium apenas na sua cache privada do Pub. Suporta os formatos de pacote de Android, Linux, Windows e macOS. O iOS mantém a implementação atual do Core Graphics e a versão web usa os recursos Wasm incluídos.
Na compilação offline, o Pub usa `--offline --enforce-lockfile`, o Gradle resolve as dependências do Android offline e o Cargo usa o modo offline com um grafo de dependências bloqueado.
Se alterar os ficheiros de bloqueio, a configuração de compilação ou os pacotes PDFium, repita a preparação.
Se faltarem dependências, a compilação falha. Para verificar se os SDKs e outras ferramentas não fazem pedidos de rede inesperados, compile com a rede desativada e permita ligações de loopback para os processos locais de compilação.

As tarefas de integração contínua para Android, Linux, Windows, macOS, iOS e web executam as etapas de preparação e compilação da ferramenta. O Android reutiliza a compilação com o formato de pacote antigo para a verificação offline. As tarefas de desktop x86_64 reutilizam as compilações de análise de tamanho. Os outros destinos fazem uma recompilação incremental offline na mesma tarefa. As verificações de Android, Linux e web usam apenas loopback. No Windows e nas plataformas Apple, a ferramenta resolve dependências offline com as caches preparadas das ferramentas nativas.

### PDFium compilado localmente

Quem cria pacotes pode fornecer os seus próprios arquivos PDFium em vez de transferir os binários do projeto original.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` é uma alternativa a `--pdfium-dir`. O diretório deve conter os arquivos tar comprimidos com gzip para o destino escolhido.

| Plataforma | Nomes dos arquivos                   | Biblioteca em cada arquivo |
| ---------- | ------------------------------------ | -------------------------- |
| Android    | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`         |
| Linux      | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`         |
| Windows    | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`           |
| macOS      | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`      |

Só são necessárias as arquiteturas selecionadas. Cada biblioteca deve ser um ficheiro normal para a ABI correspondente. O iOS e a versão web não precisam destes arquivos nativos. Compile o PDFium a partir do ramo do Chromium indicado por `_pdfiumRelease` em `hook/build.dart` da versão fixada de `pdfium_dart`. Atualmente é `chromium/7811`.

Durante a preparação, a ferramenta verifica o conteúdo dos arquivos e regista os hashes SHA-256.
Estes hashes detetam alterações entre as etapas, mas não comprovam a origem dos binários fornecidos. Continuam a aplicar-se as etapas específicas do F-Droid para compilar o PDFium a partir do código-fonte. A ferramenta exige que estes arquivos já existam durante a preparação.

Depois de usar a ferramenta, execute `flutter pub get` em `app` para restaurar a configuração normal das dependências de desenvolvimento. Volte a executar o comando de compilação para selecionar a cache privada da ferramenta.

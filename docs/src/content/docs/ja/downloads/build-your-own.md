---
title: "自分で作ってください"
---

1. Git と `app/pubspec.yaml` で指定されたバージョンの Flutter をインストールします
2. リポジトリを複製
3. アプリのディレクトリに移動します
4. Flutter ツールでアプリをコンパイルします
   - `flutter build apk`
   - `flutter build appbundle`
   - [OneNote とオフライン利用に対応したウェブ版のビルド](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   次に「Payload」というフォルダを作成し、Runner.app をその中にコピーしてから Payload フォルダを ZIP 形式で圧縮します。続いて拡張子を「.zip」から「.ipa」に変更します。
5. コンパイルされたファイルはビルドディレクトリにあります

## オフラインビルド

パッケージ作成ツールは、オンラインで依存関係を準備する工程と、ローカルの依存関係を使ってビルドする工程を分けています。 1 つの Dart コマンドで Android、Linux、Windows、macOS、iOS、ウェブに対応できます。 `app/pubspec.yaml` で指定されたバージョンの Flutter と [rustup](https://rustup.rs) に加え、対象プラットフォームに必要なツールをインストールしてください。

| `--platform` | ビルド環境                     | 追加の要件                                                          | `app/build/` 内の出力先                                 |
| ------------ | ------------------------- | -------------------------------------------------------------- | -------------------------------------------------- |
| `android`    | Linux、Windows、macOS のいずれか | Java とライセンスに同意済みの Android SDK                                  | `app/outputs/flutter-apk/app-<flavor>-release.apk` |
| `linux`      | Linux                     | Flutter の Linux 開発用ライブラリ、CMake、Ninja、Clang、libsecret のヘッダーファイル | `linux/<arch>/<flavor>/release/bundle/`            |
| `windows`    | Windows                   | Visual Studio の Flutter デスクトップアプリ用ビルドツール                       | `windows/<arch>/<flavor>/runner/Release/`          |
| `macos`      | macOS                     | Xcode とプロジェクトで使用する Apple 向けの依存関係管理ツール                          | `macos/Build/Products/Release/butterfly.app`       |
| `ios`        | macOS                     | Xcode とプロジェクトで使用する Apple 向けの依存関係管理ツール                          | `ios/iphoneos/Runner.app`（未署名）                     |
| `web`        | Linux、Windows、macOS のいずれか | PATH に登録した `wasm-pack` 0.15.0  | `web/`（OneNote の Wasm ライブラリとオフライン用サービスワーカーを含む）     |

リポジトリのルートで次のコマンドを実行し、両方の手順で同じプラットフォームを指定します。 `--platform` を省略すると、ホストの OS が使用されます。

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

たとえば、Linux デスクトップ向けのパッケージには `--platform linux`、ウェブアプリには `--platform web` を使います。ナイトリー版には `--flavor nightly` を指定します。既定は本番用です。ビルドコマンドは準備時のフレーバーとアーキテクチャを記憶します。変更する場合は準備をやり直してください。

追加の `--dart-define=KEY=VALUE` オプションも記憶されます。ビルドコマンドでは、サイズレポート用の `--analyze-size` と `--code-size-directory` も指定できます。

Android では既定で ARMv7、ARM64、x86_64 が含まれます。 APK のサイズを抑えるには `--target-platform android-arm64` を指定して準備します。 Linux と Windows では既定でホストのアーキテクチャを使用します。 Linux ではホストと一致するターゲットを明示することもできます。たとえば ARM64 ホストでは `--target-platform linux-arm64` を指定します。 Windows では Flutter が選択したホストのアーキテクチャを使います。 macOS では Intel と Apple シリコンの両方のライブラリを準備します。iOS では ARM64 デバイス向けにコード署名なしでビルドします。ウェブ版のビルドではパーサーで固定した Rust ツールチェーンと `wasm32-unknown-unknown` ターゲットを使います。

依存関係は `.offline-build/<platform>` に保存されます。専用の Pub キャッシュ、Cargo キャッシュ、必要な場合の PDFium アーカイブ、Android の Gradle キャッシュが含まれます。別の場所を使う場合は両方のコマンドで `--cache-dir /path/to/cache` を指定します。
Flutter とネイティブ SDK のコンポーネント、インストール済みの Rust ツールチェーン、ネイティブビルドツールのキャッシュは元の場所に残ります。 2 つの工程の間は、これらに加えて準備したキャッシュ、チェックアウトしたソース、各プラットフォームのビルドディレクトリを同じマシンに残してください。 Apple 向けのビルドには準備済みの CocoaPods と Swift パッケージの依存関係も必要です。ウェブ向けには準備済みの `wasm-pack` ツールとそのキャッシュが必要です。
`tools/.dart_tool` とツール用にインストールした Pub の依存関係も残してください。オフライン工程で Dart が依存関係を自動解決しないように、上記のとおりスクリプトを直接実行してください。

ツールが PDFium のダウンロードフックを置き換えるのは専用の Pub キャッシュ内だけです。 Android、Linux、Windows、macOS のアーカイブ構成に対応しています。iOS は既存の Core Graphics 実装を、ウェブは同梱の Wasm アセットを使用します。オフラインビルドでは、Pub は `--offline --enforce-lockfile` を使用し、Android の Gradle はオフラインで依存関係を解決します。Cargo はオフラインモードで固定済みの依存関係グラフを使用します。ロックファイル、ビルド設定、PDFium アーカイブを変更した場合は準備をやり直してください。依存関係が不足しているとビルドは失敗します。 SDK や他のビルドツールが予期しないネットワークリクエストを送らないことも確認するには、ローカルのビルドプロセスにループバック通信だけを許可し、ネットワークを無効にしてビルドします。

Android、Linux、Windows、macOS、iOS、ウェブの既存の CI ジョブでは、ツールの準備とビルドの両方を実行します。 Android のオフライン確認には従来方式のパッケージビルドを、x86_64 デスクトップのジョブにはサイズ分析用のビルドを再利用します。他のターゲットでは同じジョブ内でオフラインの増分リビルドを行います。 Android、Linux、ウェブの確認ではループバック通信のみを許可します。Windows と Apple 向けのビルドでは、準備済みのネイティブツールのキャッシュを使い、ツールがオフラインで依存関係を解決します。

### ローカルでビルドした PDFium

パッケージ作成者は、配布元のバイナリをダウンロードせずに独自の PDFium アーカイブを指定できます。

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` は `--pdfium-dir` の代わりに使用できます。このディレクトリには選択したターゲット用の gzip 圧縮 tar アーカイブが必要です。

| プラットフォーム | アーカイブ名                               | 各アーカイブ内のライブラリ         |
| -------- | ------------------------------------ | --------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`    |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`    |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`      |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib` |

選択したアーキテクチャの分だけ用意してください。各ライブラリは対応する ABI 用の通常ファイルである必要があります。 iOS とウェブにはこれらのネイティブアーカイブは不要です。 `_pdfiumRelease` で指定された Chromium ブランチから PDFium をビルドします。この値はバージョンを固定した `pdfium_dart` パッケージの `hook/build.dart` にあり、現在は `chromium/7811` です。

ツールは準備中にアーカイブの内容を確認し、SHA-256 ハッシュを記録します。このハッシュは 2 つの工程の間に生じた変更の検出に使います。提供されたバイナリの出所を証明するものではありません。 F-Droid では引き続き、ソースから PDFium をビルドする個別の手順が必要です。ツールの準備工程を実行する時点で、これらのアーカイブが必要です。

ツールを使用した後、`flutter pub get` を `app` で実行すると、開発用の通常の依存関係設定に戻ります。専用キャッシュに切り替えるには、ツールのビルドコマンドをもう一度実行します。

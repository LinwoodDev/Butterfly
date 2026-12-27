---
title: セルフホスティング
---

![安定版のバージョン](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![ナイトリー版のバージョン](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Butterfly のウェブサーバーは自分で簡単にホストできます。

## シンプルなサーバー

Flutter をインストールし、[rustup で Rust をインストール](https://rustup.rs)します。ウェブ用ツールを一度準備してから、リポジトリのルートでビルドします。 Flutter は生成された OneNote パーサーを `app/web/pkg` からリリース版にコピーします。

```bash
rustup target add wasm32-unknown-unknown
cargo install wasm-pack --version 0.15.0 --locked
dart pub get -C tools
cd app
flutter pub get
dart ../tools/build_onenote_web.dart
dart ../tools/build_onnx_web.dart
flutter build web --no-pub --wasm --no-deprecated-js-interop --release --no-web-resources-cdn
dart ../tools/build_web_service_worker.dart
```

`app/build/web` 内のファイルを配信し、URL に一致するファイルがない場合は `index.html` を返します。これにより、`/embed` や `/local/...` などの直接リンクを開いたり再読み込みしたりできます。 Wasm ビルドでは `.mjs` を `application/javascript`、`.wasm` を `application/wasm` として配信してください。

## Docker

### Docker Hub

次のコマンドで Docker Hub から最新のイメージを取得できます。

```bash
docker pull linwooddev/butterfly
```

利用できるタグは次のとおりです。

- `:latest` は現在の main ブランチです
- `:dev` は現在の develop ブランチです
- `:stable` は最新の安定版です（Git タグと同じ）
- `:nightly` は最新のナイトリー版です（Git タグと同じ）
- `:v` で始まるタグはリリース版です

`docker run -p 8080:80 -d linwooddev/butterfly` でサーバーを起動します。

### ソースからビルド

リポジトリをクローンし、ルートで `docker build -t linwood-butterfly .` を実行します。
`docker run -p 8080:80 -d linwood-butterfly` でサーバーを起動します。

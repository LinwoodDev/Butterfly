---
title: 自行架設
---

![穩定版版本號](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![每夜版版本號](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

自行架設 Butterfly 網頁伺服器相當簡單。

## 簡易伺服器

安裝 Flutter，並[透過 rustup 安裝 Rust](https://rustup.rs)。先準備好網頁版工具，再從存放庫根目錄建置。工具只需準備一次。 Flutter 會將產生的 OneNote 剖析器從 `app/web/pkg` 複製到發行版本中。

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

從 `app/build/web` 提供檔案。若沒有符合網址的檔案，則傳回 `index.html`。如此一來，使用者就能直接開啟及重新載入 `/embed` 和 `/local/...` 等連結。若為 Wasm 版本，請以 `.mjs` 的副檔名提供 `application/javascript` 類型的檔案，並以 `.wasm` 的副檔名提供 `application/wasm` 類型的檔案。

## Docker

### Docker Hub

您可以使用以下指令從 Docker Hub 下載最新映像檔。

```bash
docker pull linwooddev/butterfly
```

可用的標籤如下。

- `:latest` 對應目前的 main 分支
- `:dev` 對應目前的 develop 分支
- `:stable` 對應最新穩定版（與 Git 標籤相同）
- `:nightly` 對應最新每夜版（與 Git 標籤相同）
- 以 `:v` 開頭的標籤代表已發布的版本

執行 `docker run -p 8080:80 -d linwooddev/butterfly` 啟動伺服器。

### 自行建置

複製存放庫，在根目錄執行 `docker build -t linwood-butterfly .`。執行 `docker run -p 8080:80 -d linwood-butterfly` 啟動伺服器。

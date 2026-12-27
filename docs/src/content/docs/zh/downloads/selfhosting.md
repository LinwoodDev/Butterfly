---
title: 自行托管
---

![稳定版版本号](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![每夜版版本号](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

自行搭建 Butterfly Web 服务器非常简单。

## 简单服务器

安装 Flutter，并[使用 rustup 安装 Rust](https://rustup.rs)。先准备好 Web 工具，再从仓库根目录进行构建。工具只需准备一次。 Flutter 会将生成的 OneNote 解析器从 `app/web/pkg` 复制到发布版本中。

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

从 `app/build/web` 提供文件。如果没有与网址匹配的文件，则返回 `index.html`。这样用户就能直接打开和刷新 `/embed` 和 `/local/...` 等链接。对于 Wasm 构建，请将 `.mjs` 的类型设为 `application/javascript`，将 `.wasm` 的类型设为 `application/wasm`。

## Docker

### Docker Hub

可使用以下命令从 Docker Hub 拉取最新镜像。

```bash
docker pull linwooddev/butterfly
```

可用标签如下。

- `:latest` 对应当前的 main 分支
- `:dev` 对应当前的 develop 分支
- `:stable` 对应最新稳定版（与 Git 标签一致）
- `:nightly` 对应最新每夜版（与 Git 标签一致）
- 以 `:v` 开头的标签对应已发布的版本

运行 `docker run -p 8080:80 -d linwooddev/butterfly` 启动服务器。

### 自行构建

克隆仓库，在仓库根目录运行 `docker build -t linwood-butterfly .`。运行 `docker run -p 8080:80 -d linwood-butterfly` 启动服务器。

---
title: "建立你自己的"
---

1. 安装 Git 和 `app/pubspec.yaml` 中指定的 Flutter 版本
2. 复制资源库
3. 导航到应用目录
4. 使用 Flutter 工具编译应用
   - `flutter build apk`
   - `flutter build appbundle`
   - [构建支持 OneNote 和离线使用的 Web 版](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   然后新建一个名为“Payload”的文件夹，将 Runner.app 复制进去，并将 Payload 文件夹压缩为 ZIP 文件。再把扩展名从“.zip”改为“.ipa”。
5. 编译的文件在构建目录

## 离线构建

打包辅助工具将在线准备依赖项和使用本地依赖项构建分为两个独立步骤。只需一条 Dart 命令即可支持 Android、Linux、Windows、macOS、iOS 和 Web。安装 `app/pubspec.yaml` 中指定的 Flutter 版本、[rustup](https://rustup.rs) 以及目标平台所需的工具。

| `--platform` | 构建主机                  | 其他前提条件                                                       | `app/build/` 下的输出                                  |
| ------------ | --------------------- | ------------------------------------------------------------ | -------------------------------------------------- |
| `android`    | Linux、Windows 或 macOS | Java 和已接受许可协议的 Android SDK                                   | `app/outputs/flutter-apk/app-<flavor>-release.apk` |
| `linux`      | Linux                 | Flutter 的 Linux 开发库、CMake、Ninja、Clang 和 libsecret 头文件        | `linux/<arch>/<flavor>/release/bundle/`            |
| `windows`    | Windows               | Visual Studio 中用于构建 Flutter 桌面应用的工具                          | `windows/<arch>/<flavor>/runner/Release/`          |
| `macos`      | macOS                 | Xcode 和项目使用的 Apple 平台依赖管理工具                                  | `macos/Build/Products/Release/butterfly.app`       |
| `ios`        | macOS                 | Xcode 和项目使用的 Apple 平台依赖管理工具                                  | `ios/iphoneos/Runner.app`（未签名）                     |
| `web`        | Linux、Windows 或 macOS | PATH 中可用的 `wasm-pack` 0.15.0 | `web/`，包括 OneNote Wasm 库和支持离线使用的 Service Worker    |

在仓库根目录下运行以下命令，两个步骤都要选择同一平台。省略 `--platform` 时，默认使用主机操作系统。

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

例如，构建 Linux 桌面应用包时使用 `--platform linux`，构建 Web 应用时使用 `--platform web`。如需构建每夜版，请使用 `--flavor nightly`。默认构建生产版。构建命令会记住准备阶段选用的构建变体和架构。更改这些选项后，必须重新执行准备步骤。

额外的 `--dart-define=KEY=VALUE` 选项也会保留。构建命令也支持使用 `--analyze-size` 和 `--code-size-directory` 生成大小报告。

Android 默认包含 ARMv7、ARM64 和 x86_64。要准备更小的 APK，请传入 `--target-platform android-arm64`。 Linux 和 Windows 默认使用主机架构。在 Linux 上，也可以显式指定与主机匹配的目标架构，例如在 ARM64 主机上使用 `--target-platform linux-arm64`。 Windows 使用 Flutter 选择的主机架构。 macOS 会同时准备 Intel 和 Apple 芯片所需的库，iOS 则为 ARM64 设备构建，不进行代码签名。 Web 构建使用解析器锁定的 Rust 工具链，目标为 `wasm32-unknown-unknown`。

依赖项存放在 `.offline-build/<platform>` 中，包括专用的 Pub 缓存、Cargo 缓存、所用的 PDFium 压缩包和 Android 的 Gradle 缓存。要选择其他位置，请在两条命令中都指定 `--cache-dir /path/to/cache`。
Flutter 和原生 SDK 的组件、已安装的 Rust 工具链以及原生构建工具的缓存都保留在原安装位置。在两个步骤之间，请将这些内容、准备好的缓存、检出的源码和平台构建目录保留在同一台计算机上。 Apple 平台的构建还需要准备好的 CocoaPods 和 Swift 包依赖项。Web 构建需要准备好的 `wasm-pack` 工具及其缓存。还要保留 `tools/.dart_tool` 和辅助工具已安装的 Pub 依赖项。请按上文所示直接调用脚本，以免 Dart 在离线步骤中自动解析依赖项。

辅助工具仅在其专用 Pub 缓存中替换 PDFium 下载钩子。它支持 Android、Linux、Windows 和 macOS 的压缩包结构。iOS 继续使用现有的 Core Graphics 实现，Web 版则使用随包附带的 Wasm 资源。离线构建时，Pub 使用 `--offline --enforce-lockfile`，Android 的 Gradle 在离线状态下解析依赖项，Cargo 使用离线模式和锁定的依赖关系图。如果更改了锁文件、构建配置或 PDFium 压缩包，必须重新执行准备步骤。缺少依赖项会导致构建失败。要确认 SDK 和其他构建工具也不会发出意外的网络请求，请在禁用网络的情况下执行构建，同时允许本地构建工具进程使用环回连接。

现有的 Android、Linux、Windows、macOS、iOS 和 Web 持续集成任务都会运行辅助工具的准备和构建步骤。 Android 的离线检查复用采用旧版打包方式的构建，x86_64 桌面任务则复用用于分析大小的构建。其他目标平台会在同一任务中执行离线增量重建。 Android、Linux 和 Web 的检查仅允许环回连接。Windows 和 Apple 平台构建则通过辅助工具及准备好的原生工具缓存离线解析依赖项。

### 本地构建的 PDFium

打包人员可以提供自己的 PDFium 压缩包，无需下载上游的二进制文件。

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

可以用 `PDFIUM_ARCHIVE_DIR` 代替 `--pdfium-dir`。该目录必须包含所选目标平台对应的 gzip 压缩 tar 包。

| 平台      | 压缩包名称                                | 各压缩包内的库               |
| ------- | ------------------------------------ | --------------------- |
| Android | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`    |
| Linux   | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`    |
| Windows | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`      |
| macOS   | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib` |

只需提供所选架构的文件。每个库都必须是与相应 ABI 匹配的常规文件。 iOS 和 Web 构建不需要这些原生压缩包。请使用 `_pdfiumRelease` 指定的 Chromium 分支构建 PDFium。该值位于锁定版本的 `pdfium_dart` 包的 `hook/build.dart` 文件中，当前为 `chromium/7811`。

辅助工具会在准备阶段检查压缩包内容，并记录 SHA-256 哈希值。这些哈希值可用于检测两个步骤之间的变化，但无法证明所提供二进制文件的来源。 F-Droid 仍需单独执行从源码构建 PDFium 的步骤。辅助工具在准备阶段就需要这些压缩包。

使用辅助工具后，在 `app` 目录中运行 `flutter pub get` 即可恢复常规开发依赖配置。再次运行辅助工具的构建命令即可切换回其专用缓存。

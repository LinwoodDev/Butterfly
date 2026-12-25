---
title: "自行建置"
---

1. 安裝 Git 及 `app/pubspec.yaml` 中指定的 Flutter 版本
2. 複製存放庫
3. 切換至應用程式目錄
4. 使用 Flutter 工具編譯應用程式
   - `flutter build apk`
   - `flutter build appbundle`
   - [建置支援 OneNote 和離線使用的網頁版](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   接著建立名為「Payload」的資料夾，將 Runner.app 複製進去，再將 Payload 資料夾壓縮成 ZIP 檔。再將副檔名從「.zip」改成「.ipa」。
5. 編譯完成的檔案位於 build 目錄中

## 離線建置

封裝輔助工具將作業分成兩步驟，先在線上準備相依套件，再用本機的相依套件建置。只要一個 Dart 指令就能支援 Android、Linux、Windows、macOS、iOS 和網頁版。請安裝 `app/pubspec.yaml` 中指定的 Flutter 版本、[rustup](https://rustup.rs) 和目標平台所需的工具。

| `--platform` | 建置主機                  | 其他必要條件                                                       | `app/build/` 下的輸出項目                                |
| ------------ | --------------------- | ------------------------------------------------------------ | -------------------------------------------------- |
| `android`    | Linux、Windows 或 macOS | Java 及已接受授權條款的 Android SDK                                   | `app/outputs/flutter-apk/app-<flavor>-release.apk` |
| `linux`      | Linux                 | Flutter 的 Linux 開發程式庫、CMake、Ninja、Clang 和 libsecret 標頭檔      | `linux/<arch>/<flavor>/release/bundle/`            |
| `windows`    | Windows               | Visual Studio 中用於建置 Flutter 桌面應用程式的工具                        | `windows/<arch>/<flavor>/runner/Release/`          |
| `macos`      | macOS                 | Xcode 與專案使用的 Apple 平台相依套件管理工具                                | `macos/Build/Products/Release/butterfly.app`       |
| `ios`        | macOS                 | Xcode 與專案使用的 Apple 平台相依套件管理工具                                | `ios/iphoneos/Runner.app`（未簽署）                     |
| `web`        | Linux、Windows 或 macOS | PATH 中可用的 `wasm-pack` 0.15.0 | `web/`，包含 OneNote Wasm 程式庫與支援離線使用的 Service Worker  |

在存放庫根目錄執行以下指令，兩個步驟都要選用相同的平台。若省略 `--platform`，預設使用主機的作業系統。

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

例如，建置 Linux 桌面應用程式套件時使用 `--platform linux`，建置網頁應用程式時使用 `--platform web`。若要建置每夜版，請使用 `--flavor nightly`。預設建置正式版。建置指令會記住準備階段所選的版本類型和架構。若要變更，須重新執行準備步驟。

額外的 `--dart-define=KEY=VALUE` 選項也會保留。建置指令也支援使用 `--analyze-size` 和 `--code-size-directory` 產生大小報告。

Android 預設包含 ARMv7、ARM64 和 x86_64。若要準備較小的 APK，請傳入 `--target-platform android-arm64`。 Linux 和 Windows 預設使用主機架構。在 Linux 上也能明確指定符合主機架構的目標，例如在 ARM64 主機上使用 `--target-platform linux-arm64`。 Windows 使用 Flutter 選取的主機架構。 macOS 會同時準備 Intel 和 Apple 晶片所需的程式庫，iOS 則會為 ARM64 裝置建置，不進行程式碼簽署。網頁版使用剖析器鎖定的 Rust 工具鏈建置，目標為 `wasm32-unknown-unknown`。

相依套件存放在 `.offline-build/<platform>`，包括專用的 Pub 快取、Cargo 快取、用到的 PDFium 壓縮檔，以及 Android 的 Gradle 快取。若要指定其他位置，請在兩個指令中都加入 `--cache-dir /path/to/cache`。
Flutter 與原生 SDK 元件、已安裝的 Rust 工具鏈和原生建置工具的快取都保留在原本的安裝位置。兩個步驟之間，請將這些項目、準備好的快取、取出的原始碼與各平台的建置目錄保留在同一台電腦上。建置 Apple 平台版本還需要事先備妥的 CocoaPods 和 Swift 套件相依項目。網頁版則需要備妥的 `wasm-pack` 工具及其快取。也請保留 `tools/.dart_tool` 和輔助工具已安裝的 Pub 相依套件。請依上方範例直接執行指令碼，避免 Dart 在離線步驟中自動解析相依套件。

輔助工具只會在自己的專用 Pub 快取中替換 PDFium 下載掛鉤。它支援 Android、Linux、Windows 和 macOS 的壓縮檔結構。iOS 沿用現有的 Core Graphics 實作，網頁版則使用封裝內的 Wasm 資源。離線建置時，Pub 使用 `--offline --enforce-lockfile`，Android 的 Gradle 會離線解析相依性，Cargo 則使用離線模式與鎖定的相依關係圖。若鎖定檔、建置設定或 PDFium 壓縮檔有變更，就必須重新執行準備步驟。缺少相依套件會導致建置失敗。若要確認 SDK 和其他建置工具也不會發出非預期的網路要求，請停用網路後執行建置，並允許本機建置工具的程序使用回送連線。

現有的 Android、Linux、Windows、macOS、iOS 和網頁版 CI 工作都會執行輔助工具的準備與建置步驟。 Android 的離線檢查會重複使用採舊版封裝方式的建置，x86_64 桌面版工作則會重複使用分析大小時的建置。其他目標平台會在同一工作中執行離線增量重建。 Android、Linux 和網頁版的檢查僅允許回送連線。Windows 和 Apple 平台的建置則透過輔助工具和備妥的原生工具快取離線解析相依性。

### 在本機建置的 PDFium

封裝人員可自行提供 PDFium 壓縮檔，無須下載上游的二進位檔。

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

可用 `PDFIUM_ARCHIVE_DIR` 取代 `--pdfium-dir`。該目錄必須包含所選目標平台以 gzip 壓縮的 tar 封存檔。

| 平台      | 壓縮檔名稱                                | 各壓縮檔中的程式庫             |
| ------- | ------------------------------------ | --------------------- |
| Android | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`    |
| Linux   | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`    |
| Windows | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`      |
| macOS   | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib` |

只需提供所選架構的檔案。每個程式庫都必須是符合對應 ABI 的一般檔案。 iOS 和網頁版不需要這些原生壓縮檔。請使用 `_pdfiumRelease` 指定的 Chromium 分支建置 PDFium。此值位於已鎖定版本的 `pdfium_dart` 套件的 `hook/build.dart` 檔案中，目前為 `chromium/7811`。

輔助工具會在準備階段檢查壓縮檔內容，並記錄 SHA-256 雜湊值。這些雜湊值可偵測兩個步驟之間的變更，但無法證明所提供二進位檔的來源。 F-Droid 仍須另行執行從原始碼建置 PDFium 的步驟。輔助工具在準備階段就需要這些壓縮檔。

使用輔助工具後，在 `app` 目錄中執行 `flutter pub get` 即可還原一般開發用的相依套件設定。再次執行輔助工具的建置指令，即可切換回專用快取。

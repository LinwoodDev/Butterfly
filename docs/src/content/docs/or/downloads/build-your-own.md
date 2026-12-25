---
title: "ନିଜେ ବିଲ୍ଡ କରନ୍ତୁ"
---

1. git ଓ `app/pubspec.yaml` ରେ ଦିଆଯାଇଥିବା Flutter ସଂସ୍କରଣ ଇନଷ୍ଟଲ୍ କରନ୍ତୁ
2. ରିପୋଜିଟୋରୀ କ୍ଲୋନ୍ କରନ୍ତୁ
3. ଆପ୍ ଡିରେକ୍ଟୋରୀକୁ ଯାଆନ୍ତୁ
4. ଆପ୍ କମ୍ପାଇଲ୍ କରିବାକୁ Flutter ଉପକରଣ ବ୍ୟବହାର କରନ୍ତୁ
   - `flutter build apk`
   - `flutter build appbundle`
   - [OneNote ଓ ଅଫଲାଇନ୍ ସମର୍ଥନ ସହ ୱେବ୍ ପାଇଁ ବିଲ୍ଡ କରନ୍ତୁ](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   ତା’ପରେ “Payload” ନାମରେ ଫୋଲ୍ଡର୍ ତିଆରି କରି ସେଥିରେ Runner.app କପି କରନ୍ତୁ ଓ Payload ଫୋଲ୍ଡର୍ ZIP କରନ୍ତୁ। ତା’ପରେ ".zip" କୁ ".ipa" ନାମ ଦିଅନ୍ତୁ।
5. କମ୍ପାଇଲ୍ ହୋଇଥିବା ଫାଇଲ୍ ବିଲ୍ଡ ଡିରେକ୍ଟୋରିରେ ମିଳିବ

## ଅଫଲାଇନ୍ ବିଲ୍ଡ

ପ୍ୟାକେଜ୍ କରିବା ସହାୟକ ଅନଲାଇନ୍‌ରେ ନିର୍ଭରତା ପ୍ରସ୍ତୁତ କରିବା ଓ
ସ୍ଥାନୀୟ ନିର୍ଭରତା ସହ ବିଲ୍ଡ କରିବାକୁ ଅଲଗା ରଖେ। ଗୋଟିଏ Dart କମାଣ୍ଡରେ
Android, Linux, Windows, macOS, iOS ଓ ୱେବ୍ ସମର୍ଥିତ। `app/pubspec.yaml` ରେ ଦିଆଯାଇଥିବା Flutter ସଂସ୍କରଣ,
[rustup](https://rustup.rs) ଓ ନିଜ ଲକ୍ଷ୍ୟ ପାଇଁ ଆବଶ୍ୟକ ଉପକରଣ ଇନଷ୍ଟଲ୍ କରନ୍ତୁ:

| `--platform` | ବିଲ୍ଡ ହୋଷ୍ଟ             | ଅତିରିକ୍ତ ପୂର୍ବସର୍ତ୍ତ                                                   | `app/build/` ଭିତରେ ଆଉଟପୁଟ୍                                   |
| ------------ | ----------------------- | ---------------------------------------------------------------------- | ------------------------------------------------------------ |
| `android`    | Linux, Windows ବା macOS | Java ଓ ଲାଇସେନ୍ସ ଗ୍ରହଣ କରାଯାଇଥିବା Android SDK                           | `app/outputs/flutter-apk/app-<flavor>-release.apk`           |
| `linux`      | Linux                   | Flutter ର Linux ବିକାଶ ଲାଇବ୍ରେରି, CMake, Ninja, Clang ଓ libsecret ହେଡର୍ | `linux/<arch>/<flavor>/release/bundle/`                      |
| `windows`    | Windows                 | Visual Studio ର Flutter ଡେସ୍କଟପ୍ ବିଲ୍ଡ ଉପକରଣ                           | `windows/<arch>/<flavor>/runner/Release/`                    |
| `macos`      | macOS                   | Xcode ଓ ପ୍ରକଳ୍ପର Apple ନିର୍ଭରତା ଉପକରଣ                                  | `macos/Build/Products/Release/butterfly.app`                 |
| `ios`        | macOS                   | Xcode ଓ ପ୍ରକଳ୍ପର Apple ନିର୍ଭରତା ଉପକରଣ                                  | `ios/iphoneos/Runner.app` (ସ୍ୱାକ୍ଷର ବିନା) |
| `web`        | Linux, Windows ବା macOS | PATH ରେ `wasm-pack` 0.15.0             | `web/`, OneNote Wasm ଲାଇବ୍ରେରି ଓ ଅଫଲାଇନ୍ ସର୍ଭିସ୍ ୱର୍କର୍ ସହ   |

ଉଭୟ ପର୍ଯ୍ୟାୟ ପାଇଁ ସମାନ ପ୍ଲାଟଫର୍ମ ବାଛି
ରିପୋଜିଟୋରିର ମୂଳରୁ ଏହି କମାଣ୍ଡଗୁଡ଼ିକ ଚଲାନ୍ତୁ। ନ ଦେଲେ `--platform` ପାଇଁ ଡିଫଲ୍ଟ ହେଉଛି ହୋଷ୍ଟ OS:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

ଉଦାହରଣ ସ୍ୱରୂପ Linux ଡେସ୍କଟପ୍ ବଣ୍ଡଲ୍ ପାଇଁ `--platform linux` ବା ୱେବ୍ ଆପ୍ ପାଇଁ
`--platform web` ବ୍ୟବହାର କରନ୍ତୁ। ନାଇଟ୍‌ଲି ଆପ୍ ପାଇଁ `--flavor nightly` ବ୍ୟବହାର କରନ୍ତୁ।
ଡିଫଲ୍ଟ ହେଉଛି production। ବିଲ୍ଡ କମାଣ୍ଡ ପ୍ରସ୍ତୁତ ଫ୍ଲେଭର୍ ଓ ଆର୍କିଟେକ୍ଚର୍ ମନେ ରଖେ।
ସେଗୁଡ଼ିକ ବଦଳାଇଲେ ପୁଣି ପ୍ରସ୍ତୁତ କରିବାକୁ ପଡ଼େ।

ଅତିରିକ୍ତ `--dart-define=KEY=VALUE` ବିକଳ୍ପ ମଧ୍ୟ ମନେ ରହେ। ଆକାର ରିପୋର୍ଟ ପାଇଁ ବିଲ୍ଡ କମାଣ୍ଡ
`--analyze-size` ଓ `--code-size-directory` ମଧ୍ୟ ଗ୍ରହଣ କରେ।

Android ରେ ଡିଫଲ୍ଟ ଭାବେ ARMv7, ARM64 ଓ x86_64 ଥାଏ। ଛୋଟ APK ପ୍ରସ୍ତୁତ କରିବାକୁ
`--target-platform android-arm64` ଦିଅନ୍ତୁ। Linux ଓ Windows ରେ
ହୋଷ୍ଟ ଆର୍କିଟେକ୍ଚର୍ ଡିଫଲ୍ଟ ଥାଏ। Linux ରେ ମେଳ ଖାଉଥିବା ଲକ୍ଷ୍ୟ ସ୍ପଷ୍ଟ ଭାବେ ମଧ୍ୟ ଦେଇପାରିବେ,
ଯେପରି ARM64 ହୋଷ୍ଟରେ `--target-platform linux-arm64`। Windows ରେ Flutter ବାଛିଥିବା
ହୋଷ୍ଟ ଆର୍କିଟେକ୍ଚର୍ ବ୍ୟବହାର ହୁଏ। macOS ରେ Intel ଓ Apple Silicon ଉଭୟର ଲାଇବ୍ରେରି
ପ୍ରସ୍ତୁତ ହୁଏ ଓ iOS ରେ କୋଡ୍ ସ୍ୱାକ୍ଷର ବିନା ARM64 ଡିଭାଇସ୍ ପାଇଁ ବିଲ୍ଡ ହୁଏ। ୱେବ୍ ବିଲ୍ଡରେ
`wasm32-unknown-unknown` ଲକ୍ଷ୍ୟ ସହ ପାର୍ସର୍‌ର ନିର୍ଦ୍ଦିଷ୍ଟ Rust ଟୁଲ୍‌ଚେନ୍ ବ୍ୟବହାର ହୁଏ।

ନିର୍ଭରତା `.offline-build/<platform>` ରେ ସଞ୍ଚୟ ହୁଏ। ଏଥିରେ ନିଜସ୍ୱ Pub
କ୍ୟାଶ୍, Cargo କ୍ୟାଶ୍, ବ୍ୟବହାର ହେଉଥିବା ସ୍ଥାନରେ PDFium ଆର୍କାଇଭ୍ ଓ Android ର Gradle କ୍ୟାଶ୍ ଥାଏ।
ଅନ୍ୟ ସ୍ଥାନ ବାଛିବାକୁ ଉଭୟ କମାଣ୍ଡରେ `--cache-dir /path/to/cache` ବ୍ୟବହାର କରନ୍ତୁ।
Flutter ଓ ନେଟିଭ୍ SDK ଘଟକ, ଇନଷ୍ଟଲ୍ ହୋଇଥିବା Rust ଟୁଲ୍‌ଚେନ୍ ଓ ନେଟିଭ୍ ବିଲ୍ଡ
ଉପକରଣ କ୍ୟାଶ୍ ନିଜ ଇନଷ୍ଟଲ୍ ସ୍ଥାନରେ ରହେ। ଦୁଇ ପର୍ଯ୍ୟାୟ ମଧ୍ୟରେ ଏଗୁଡ଼ିକ, ପ୍ରସ୍ତୁତ କ୍ୟାଶ୍,
ଚେକଆଉଟ୍ ଓ ପ୍ଲାଟଫର୍ମ ବିଲ୍ଡ ଡିରେକ୍ଟୋରି ସେହି ଏକା ମେସିନ୍‌ରେ
ରଖନ୍ତୁ। Apple ବିଲ୍ଡ ପାଇଁ ପ୍ରସ୍ତୁତ CocoaPods/Swift ପ୍ୟାକେଜ୍ ନିର୍ଭରତା ମଧ୍ୟ ଦରକାର।
ୱେବ୍ ବିଲ୍ଡ ପାଇଁ ପ୍ରସ୍ତୁତ `wasm-pack` ଉପକରଣ ଓ ତାହାର କ୍ୟାଶ୍ ଦରକାର।
`tools/.dart_tool` ଓ ସହାୟକର ଇନଷ୍ଟଲ୍ ହୋଇଥିବା Pub ନିର୍ଭରତା ମଧ୍ୟ ଉପଲବ୍ଧ ରଖନ୍ତୁ।
ଉପରେ ଦେଖାଇଥିବା ପରି ସ୍କ୍ରିପ୍ଟ ସିଧାସଳଖ ଚଲାନ୍ତୁ ଯେପରି Dart ଅଫଲାଇନ୍ ପର୍ଯ୍ୟାୟରେ
ଆପେ ନିର୍ଭରତା ନିର୍ଣ୍ଣୟ କରିବ ନାହିଁ।

ସହାୟକ କେବଳ ନିଜସ୍ୱ Pub କ୍ୟାଶ୍ରେ PDFium ଡାଉନଲୋଡ୍ ହୁକ୍ ବଦଳାଏ। ଏହା
Android, Linux, Windows ଓ macOS ଆର୍କାଇଭ୍ ବିନ୍ୟାସ ସମର୍ଥନ କରେ। iOS ରେ ପୂର୍ବରୁ ଥିବା
Core Graphics କାର୍ଯ୍ୟକାରୀ ରହେ ଓ ୱେବ୍ରେ ପ୍ୟାକ୍ ହୋଇଥିବା Wasm ସମ୍ପଦ ବ୍ୟବହାର ହୁଏ।
ଅଫଲାଇନ୍ ବିଲ୍ଡ ବେଳେ Pub `--offline --enforce-lockfile` ବ୍ୟବହାର କରେ, Android ର Gradle
ଅଫଲାଇନ୍ରେ ନିର୍ଭରତା ନିର୍ଣ୍ଣୟ କରେ ଓ Cargo ଅଫଲାଇନ୍ ମୋଡ୍ ଓ ଲକ୍ ହୋଇଥିବା
ନିର୍ଭରତା ଗ୍ରାଫ୍ ବ୍ୟବହାର କରେ।
ଲକ୍‌ଫାଇଲ୍, ବିଲ୍ଡ ବିନ୍ୟାସ ବା PDFium ଆର୍କାଇଭ୍ ବଦଳିଲେ ପୁଣି ପ୍ରସ୍ତୁତ କରିବାକୁ ପଡ଼େ।
ନିର୍ଭରତା ନ ମିଳିଲେ ବିଲ୍ଡ ବିଫଳ ହୁଏ। SDK ଓ ଅନ୍ୟ ବିଲ୍ଡ
ଉପକରଣ ମଧ୍ୟ ଅପ୍ରତ୍ୟାଶିତ ନେଟୱର୍କ ଅନୁରୋଧ କରୁନାହାନ୍ତି ବୋଲି ଯାଞ୍ଚ କରିବାକୁ ନେଟୱର୍କ ବନ୍ଦ ରଖି
ସ୍ଥାନୀୟ ବିଲ୍ଡ ଉପକରଣ ପ୍ରକ୍ରିୟା ପାଇଁ ଲୁପ୍‌ବ୍ୟାକ୍ ଅନୁମତି ଦେଇ ବିଲ୍ଡ ଚଲାନ୍ତୁ।

ବର୍ତ୍ତମାନର Android, Linux, Windows, macOS, iOS ଓ ୱେବ୍ CI କାମରେ ସହାୟକର
prepare ଓ build ପର୍ଯ୍ୟାୟ ଚାଲେ। Android ଅଫଲାଇନ୍
ଯାଞ୍ଚ ପାଇଁ legacy-packaging ବିଲ୍ଡ ପୁଣି ବ୍ୟବହାର କରେ ଓ x86_64 ଡେସ୍କଟପ୍ କାମରେ ଆକାର ବିଶ୍ଳେଷଣ ବିଲ୍ଡ ପୁଣି ବ୍ୟବହାର ହୁଏ। ଅନ୍ୟ ଲକ୍ଷ୍ୟରେ
ସେହି କାମ ଭିତରେ ଅଫଲାଇନ୍ରେ କେବଳ ବଦଳିଥିବା ଅଂଶ ପୁଣି ବିଲ୍ଡ ହୁଏ। Android, Linux ଓ ୱେବ୍
ଯାଞ୍ଚ କେବଳ ଲୁପ୍‌ବ୍ୟାକ୍ ନେଟୱର୍କରେ ଚାଲେ। Windows ଓ Apple ବିଲ୍ଡ ପ୍ରସ୍ତୁତ ନେଟିଭ୍ ଉପକରଣ କ୍ୟାଶ୍ ସହ ସହାୟକର
ଅଫଲାଇନ୍ ନିର୍ଭରତା ନିର୍ଣ୍ଣୟ ବ୍ୟବହାର କରେ।

### ସ୍ଥାନୀୟ ଭାବେ ବିଲ୍ଡ ହୋଇଥିବା PDFium

ପ୍ୟାକେଜ୍ ପ୍ରସ୍ତୁତ କରୁଥିବା ବ୍ୟକ୍ତି ମୂଳ ଉତ୍ସର ବାଇନାରି ଡାଉନଲୋଡ୍ ନ କରି
ନିଜ PDFium ଆର୍କାଇଭ୍ ଦେଇପାରିବେ:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` ହେଉଛି `--pdfium-dir` ର ବିକଳ୍ପ। ଡିରେକ୍ଟୋରିରେ ବାଛିଥିବା ଲକ୍ଷ୍ୟର
gzip ଦ୍ୱାରା ସଙ୍କୁଚିତ tar ଆର୍କାଇଭ୍ ରହିବା ଦରକାର:

| ପ୍ଲାଟଫର୍ମ | ଆର୍କାଇଭ୍ର ନାମ                        | ପ୍ରତି ଆର୍କାଇଭ୍ ଭିତରର ଲାଇବ୍ରେରି |
| --------- | ------------------------------------ | ------------------------------ |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`             |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`             |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`               |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`          |

କେବଳ ବାଛିଥିବା ଆର୍କିଟେକ୍ଚର୍ ଆବଶ୍ୟକ। ପ୍ରତି ଲାଇବ୍ରେରି ସମ୍ପୃକ୍ତ ABI ପାଇଁ
ଏକ ସାଧାରଣ ଫାଇଲ୍ ହେବା ଆବଶ୍ୟକ। iOS ଓ ୱେବ୍ ପାଇଁ ଏହି ନେଟିଭ୍ ଆର୍କାଇଭ୍ ଦରକାର ନାହିଁ। ଲକ୍ ହୋଇଥିବା
`pdfium_dart` ପ୍ୟାକେଜ୍ର `hook/build.dart` ରେ `_pdfiumRelease` ଦ୍ୱାରା ନିର୍ଦ୍ଦିଷ୍ଟ Chromium ଶାଖାରୁ
PDFium ବିଲ୍ଡ କରନ୍ତୁ। ବର୍ତ୍ତମାନ ଏହା `chromium/7811`।

ପ୍ରସ୍ତୁତି ବେଳେ ସହାୟକ ଆର୍କାଇଭ୍ ବିଷୟବସ୍ତୁ ଯାଞ୍ଚ କରେ ଓ SHA-256 ହ୍ୟାଶ୍ ଲେଖି ରଖେ।
ଏହି ହ୍ୟାଶ୍ ଦୁଇ ପର୍ଯ୍ୟାୟ ମଧ୍ୟରେ ବଦଳ ଚିହ୍ନାଏ। ଯୋଗାଇଥିବା ବାଇନାରିର
ଉତ୍ସ ପ୍ରମାଣ କରେ ନାହିଁ। ଉତ୍ସ କୋଡ୍‌ରୁ PDFium ବିଲ୍ଡ କରିବାକୁ F-Droid ର
ସ୍ୱତନ୍ତ୍ର ପଦକ୍ଷେପ ଏବେ ବି ଲାଗୁ ହୁଏ। ପ୍ରସ୍ତୁତି ବେଳେ ସେହି ଆର୍କାଇଭ୍ ଉପଲବ୍ଧ ଥିବା ସହାୟକ ଆଶା କରେ।

ସହାୟକ ବ୍ୟବହାର ପରେ `app` ରେ `flutter pub get` ଚଲାଇଲେ ବିକାଶ ପାଇଁ ସାଧାରଣ
ନିର୍ଭରତା ବିନ୍ୟାସ ଫେରେ। ସହାୟକର ନିଜସ୍ୱ କ୍ୟାଶ୍ ବାଛିବାକୁ
ତାହାର ବିଲ୍ଡ କମାଣ୍ଡ ପୁଣି ଚଲାନ୍ତୁ।

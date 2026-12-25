---
title: "Bygg din egen"
---

1. Installera Git och den version av Flutter som anges i `app/pubspec.yaml`.
2. Klona förrådet
3. Navigera till app-katalogen
4. Kompilera appen med Flutter-verktyget
   - `flutter build apk`
   - `flutter build appbundle`
   - [Bygg för webben med stöd för OneNote och offlineanvändning](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Skapa sedan en mapp med namnet ”Payload”, kopiera Runner.app till den och komprimera mappen till en zip-fil. Byt sedan filändelsen från .zip till .ipa.
5. De kompilerade filerna finns i kompileringskatalogen

## Bygga offline

Paketeringsverktyget delar upp arbetet i två steg. Först förbereds beroendena online, sedan byggs appen med lokala beroenden. Med ett enda Dart-kommando kan du bygga för Android, Linux, Windows, macOS, iOS och webben. Installera den Flutter-version som anges i `app/pubspec.yaml`, [rustup](https://rustup.rs) och verktygen för målplattformen.

| `--platform` | Byggmiljö                  | Övriga krav                                                                               | Utdata under `app/build/`                                                                  |
| ------------ | -------------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `android`    | Linux, Windows eller macOS | Java och Android SDK med godkända licensvillkor                                           | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                         |
| `linux`      | Linux                      | Flutters utvecklingsbibliotek för Linux, CMake, Ninja, Clang och huvudfiler för libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                    |
| `windows`    | Windows                    | Visual Studios byggverktyg för Flutter-appar på datorn                                    | `windows/<arch>/<flavor>/runner/Release/`                                                  |
| `macos`      | macOS                      | Xcode och projektets verktyg för att hantera beroenden för Apple-plattformar              | `macos/Build/Products/Release/butterfly.app`                                               |
| `ios`        | macOS                      | Xcode och projektets verktyg för att hantera beroenden för Apple-plattformar              | `ios/iphoneos/Runner.app` (osignerad)                                   |
| `web`        | Linux, Windows eller macOS | `wasm-pack` 0.15.0 i PATH                                 | `web/`, inklusive OneNote-biblioteket för Wasm och en service worker för offlineanvändning |

Kör kommandona från kodförrådets rot och välj samma plattform i båda stegen. Om du utelämnar `--platform` används värddatorns operativsystem.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Använd till exempel `--platform linux` för ett skrivbordspaket till Linux eller `--platform web` för webbappen. Använd `--flavor nightly` för den nattliga versionen. Produktionsversionen är förvald. Byggkommandot kommer ihåg den förberedda varianten och arkitekturerna. Om du ändrar dem måste du göra om förberedelserna.

Även extra alternativ av typen `--dart-define=KEY=VALUE` sparas. Byggkommandot tar även emot `--analyze-size` och `--code-size-directory` för storleksrapporter.

Android-bygget omfattar som standard ARMv7, ARM64 och x86_64. Ange `--target-platform android-arm64` för att förbereda en mindre APK. Linux och Windows använder värddatorns arkitektur som standard. På Linux kan du även uttryckligen ange ett matchande mål, till exempel `--target-platform linux-arm64` på en ARM64-dator. Windows använder den värdarkitektur som Flutter väljer. För macOS förbereds bibliotek för både Intel och Apple Silicon. För iOS byggs appen för ARM64-enheter utan kodsignering. Webbversionen använder parserns låsta Rust-verktygskedja med målet `wasm32-unknown-unknown`.

Beroendena sparas i `.offline-build/<platform>`, inklusive en separat Pub-cache, Cargo-cachen, eventuella PDFium-arkiv och Androids Gradle-cache.
Använd `--cache-dir /path/to/cache` i båda kommandona för att välja en annan plats.
Komponenterna i Flutter och plattformarnas SDK:er, installerade Rust-verktygskedjor och plattformarnas byggcachar ligger kvar på sina ursprungliga platser. Behåll allt detta på samma dator mellan stegen, tillsammans med den förberedda cachen, arbetskopian och plattformarnas byggkataloger. För Apple behövs även de förberedda CocoaPods- och Swift-paketen. Webbversionen kräver de förberedda `wasm-pack`-verktygen och deras cache.
Se också till att `tools/.dart_tool` och verktygets installerade Pub-beroenden finns kvar.
Kör skriptet direkt enligt exemplet ovan så att Dart inte automatiskt försöker lösa beroenden under offlinesteget.

Verktyget ersätter endast nedladdningsfunktionen för PDFium i sin egen Pub-cache. Det stöder arkivstrukturerna för Android, Linux, Windows och macOS. iOS behåller den befintliga Core Graphics-lösningen och webbversionen använder medföljande Wasm-resurser.
Vid offlinebygget använder Pub `--offline --enforce-lockfile`, Gradle för Android löser beroenden offline och Cargo använder offlineläge och en låst beroendegraf.
Om låsfilerna, byggkonfigurationen eller PDFium-arkiven ändras måste du göra om förberedelserna.
Om beroenden saknas misslyckas bygget. Kontrollera att inte heller SDK:er eller andra byggverktyg gör oväntade nätverksanrop genom att bygga med nätverket avstängt. Tillåt loopback-trafik mellan lokala byggprocesser.

Befintliga CI-jobb för Android, Linux, Windows, macOS, iOS och webben kör verktygets förberedelse- och byggsteg. Android återanvänder bygget med äldre paketering för offlinekontrollen. Skrivbordsjobben för x86_64 återanvänder sina byggen för storleksanalys. Övriga mål byggs om inkrementellt offline i samma jobb. Vid kontrollerna för Android, Linux och webben tillåts bara loopback-trafik. För Windows och Apple löser verktyget beroenden offline med de förberedda cacharna för plattformarnas egna verktyg.

### Lokalt byggt PDFium

Paketansvariga kan tillhandahålla egna PDFium-arkiv i stället för att hämta binärfiler från ursprungsprojektet.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` är ett alternativ till `--pdfium-dir`. Katalogen måste innehålla gzip-komprimerade tar-arkiv för det valda målet.

| Plattform | Arkivnamn                            | Bibliotek i varje arkiv |
| --------- | ------------------------------------ | ----------------------- |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`      |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`      |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`        |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`   |

Endast valda arkitekturer behövs. Varje bibliotek måste vara en vanlig fil för motsvarande ABI. iOS och webben behöver inte dessa plattformsspecifika arkiv. Bygg PDFium från den Chromium-gren som anges av `_pdfiumRelease` i den låsta versionen av paketet `pdfium_dart` i filen `hook/build.dart`. För närvarande är det `chromium/7811`.

Under förberedelserna kontrollerar verktyget arkivens innehåll och sparar SHA-256-hashvärden.
Hashvärdena avslöjar ändringar mellan stegen men styrker inte de levererade binärfilernas ursprung. F-Droids separata steg för att bygga PDFium från källkod gäller fortfarande. Arkiven måste finnas tillgängliga under förberedelserna.

När du har använt verktyget återställer du de vanliga beroendeinställningarna för utveckling genom att köra `flutter pub get` i `app`. Kör verktygets byggkommando igen för att välja dess egen cache.

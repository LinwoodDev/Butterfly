---
title: "Bouw je eigen"
---

1. Installeer Git en de Flutter-versie die in `app/pubspec.yaml` staat
2. Kloon de repository
3. Navigeer naar de app directory
4. Gebruik Flutter om de toepassing te compileren
   - `flutter build apk`
   - `flutter build appbundle`
   - [Bouw voor het web met ondersteuning voor OneNote en offlinegebruik](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Maak vervolgens een map met de naam ‘Payload’, kopieer Runner.app ernaartoe en maak een zipbestand van de map. Wijzig daarna de extensie ‘.zip’ in ‘.ipa’.
5. De gecompileerde bestanden zijn in de build-map

## Offline compileren

Het verpakkingshulpmiddel bereidt de afhankelijkheden online voor en bouwt daarna met de lokale afhankelijkheden. Eén Dart-opdracht ondersteunt Android, Linux, Windows, macOS, iOS en het web. Installeer de Flutter-versie uit `app/pubspec.yaml`, [rustup](https://rustup.rs) en de hulpmiddelen voor je doelplatform.

| `--platform` | Bouwsysteem             | Aanvullende vereisten                                                                               | Uitvoer onder `app/build/`                                                                 |
| ------------ | ----------------------- | --------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `android`    | Linux, Windows of macOS | Java en de Android SDK met geaccepteerde licenties                                                  | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                         |
| `linux`      | Linux                   | De Linux-ontwikkelbibliotheken van Flutter, CMake, Ninja, Clang en de headerbestanden van libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                    |
| `windows`    | Windows                 | De Visual Studio-bouwhulpmiddelen voor Flutter-desktopapps                                          | `windows/<arch>/<flavor>/runner/Release/`                                                  |
| `macos`      | macOS                   | Xcode en de hulpmiddelen voor Apple-afhankelijkheden van het project                                | `macos/Build/Products/Release/butterfly.app`                                               |
| `ios`        | macOS                   | Xcode en de hulpmiddelen voor Apple-afhankelijkheden van het project                                | `ios/iphoneos/Runner.app` (niet ondertekend)                            |
| `web`        | Linux, Windows of macOS | `wasm-pack` 0.15.0 in PATH                                          | `web/`, inclusief de Wasm-bibliotheek voor OneNote en de serviceworker voor offlinegebruik |

Voer beide opdrachten vanuit de hoofdmap van de repository uit en kies voor beide stappen hetzelfde platform. Zonder `--platform` wordt het besturingssysteem van de host gebruikt.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Gebruik bijvoorbeeld `--platform linux` voor een Linux-desktoppakket of `--platform web` voor de webapp. Gebruik `--flavor nightly` voor de nachtelijke versie. Standaard wordt de productieversie gebouwd. De bouwopdracht onthoudt de voorbereide variant en architecturen. Bij wijzigingen moet je de voorbereiding herhalen.

Extra opties voor `--dart-define=KEY=VALUE` worden ook onthouden. De bouwopdracht accepteert ook `--analyze-size` en `--code-size-directory` voor rapporten over de grootte.

Android bevat standaard ARMv7, ARM64 en x86_64. Geef `--target-platform android-arm64` op voor een kleinere APK. Linux en Windows gebruiken standaard de architectuur van de host. Op Linux kun je ook een passend doel opgeven, bijvoorbeeld `--target-platform linux-arm64` op een ARM64-host. Windows gebruikt de hostarchitectuur die Flutter selecteert. macOS bereidt bibliotheken voor Intel en Apple Silicon voor. De iOS-build is voor ARM64-apparaten zonder codeondertekening. De webbuild gebruikt de door de parser vastgelegde Rust-toolchain met het doel `wasm32-unknown-unknown`.

Afhankelijkheden staan in `.offline-build/<platform>`, waaronder een eigen Pub-cache, de Cargo-cache, eventuele PDFium-archieven en de Gradle-cache voor Android.
Gebruik bij beide opdrachten `--cache-dir /path/to/cache` om een andere locatie te kiezen.
Flutter, onderdelen van de native SDK’s, de geïnstalleerde Rust-toolchains en de caches van native bouwhulpmiddelen blijven op hun oorspronkelijke locaties. Laat deze samen met de voorbereide cache, de werkmap en de bouwmappen van het platform op dezelfde computer staan tussen beide stappen. Apple-builds vereisen de voorbereide CocoaPods- en Swift-pakketafhankelijkheden. Webbuilds vereisen de voorbereide `wasm-pack`-hulpmiddelen en hun cache.
Houd ook `tools/.dart_tool` en de geïnstalleerde Pub-afhankelijkheden van het hulpprogramma beschikbaar.
Roep het script rechtstreeks aan zoals hierboven, zodat Dart tijdens de offlinestap niet automatisch afhankelijkheden oplost.

Het hulpprogramma vervangt de downloadhook voor PDFium alleen in zijn eigen Pub-cache. Het ondersteunt de archiefindelingen voor Android, Linux, Windows en macOS. iOS behoudt de bestaande Core Graphics-implementatie en de webapp gebruikt de meegeleverde Wasm-bestanden.
Bij offline bouwen gebruikt Pub `--offline --enforce-lockfile`. Gradle lost Android-afhankelijkheden offline op en Cargo gebruikt de offlinemodus met vastgelegde afhankelijkheden.
Herhaal de voorbereiding na wijzigingen in lockbestanden, de bouwconfiguratie of PDFium-archieven.
Ontbrekende afhankelijkheden laten de build mislukken. Controleer op onverwachte netwerkverzoeken van SDK’s en andere bouwhulpmiddelen door tijdens de build het netwerk uit te schakelen. Sta loopback toe voor lokale bouwprocessen.

De CI-taken voor Android, Linux, Windows, macOS, iOS en het web voeren de voorbereidings- en bouwstappen uit. Android hergebruikt de build met de oudere pakketindeling voor de offlinecontrole. De x86_64-desktoptaken hergebruiken hun builds voor grootteanalyse. Andere doelen voeren binnen dezelfde taak een incrementele offlinebuild uit. Controles voor Android, Linux en het web gebruiken alleen loopback. Windows- en Apple-builds lossen afhankelijkheden offline op met de voorbereide caches van de native hulpmiddelen.

### Lokaal gecompileerde PDFium

Pakketbeheerders kunnen eigen PDFium-archieven aanleveren in plaats van voorgebouwde bestanden te downloaden.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` is een alternatief voor `--pdfium-dir`. De map moet de met gzip gecomprimeerde tar-archieven voor het gekozen doel bevatten.

| Platform | Archiefnamen                         | Bibliotheek in elk archief |
| -------- | ------------------------------------ | -------------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`         |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`         |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`           |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`      |

Alleen de gekozen architecturen zijn vereist. Elke bibliotheek moet een gewoon bestand voor de bijbehorende ABI zijn. iOS en het web hebben deze native archieven niet nodig. Bouw PDFium vanuit de Chromium-branch die `_pdfiumRelease` in `hook/build.dart` van de vastgelegde versie van `pdfium_dart` opgeeft. Momenteel is dat `chromium/7811`.

Bij de voorbereiding controleert het hulpprogramma de inhoud van de archieven en legt het SHA-256-hashes vast.
Met deze hashes zie je wijzigingen tussen de stappen. Ze bewijzen niet waar de aangeleverde bestanden vandaan komen. De aparte stappen van F-Droid om PDFium uit broncode te bouwen blijven nodig. De archieven moeten bij de voorbereiding al beschikbaar zijn.

Voer na gebruik van het hulpprogramma `flutter pub get` uit in `app` om de gebruikelijke afhankelijkheden voor ontwikkeling te herstellen. Voer de bouwopdracht opnieuw uit om de eigen cache van het hulpprogramma te kiezen.

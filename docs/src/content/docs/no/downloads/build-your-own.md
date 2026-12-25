---
title: "Bygg selv"
---

1. Installer Git og Flutter-versjonen som er angitt i `app/pubspec.yaml`
2. Klon kodelageret
3. Gå til mappen app
4. Bruk Flutter-verktøyet til å kompilere appen
   - `flutter build apk`
   - `flutter build appbundle`
   - [Bygg for nett med støtte for OneNote og frakoblet bruk](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Opprett deretter en mappe med navnet «Payload», kopier Runner.app dit og pakk mappen i et ZIP-arkiv. Endre så filendelsen fra «.zip» til «.ipa».
5. De kompilerte filene ligger i mappen build

## Bygg uten nettilgang

Pakkeverktøyet skiller forberedelse av avhengigheter på nett fra bygging med
lokale avhengigheter. Det støtter Android, Linux, Windows, macOS, iOS og nettlesere med
én Dart-kommando. Installer Flutter-versjonen angitt i `app/pubspec.yaml` og
[rustup](https://rustup.rs), samt verktøyene for målplattformen:

| `--platform` | Byggemaskin                | Tilleggskrav                                                                                     | Resultat under `app/build/`                                                            |
| ------------ | -------------------------- | ------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows eller macOS | Java og Android SDK med godkjente lisenser                                                       | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                     |
| `linux`      | Linux                      | Flutters utviklingsbiblioteker for Linux, CMake, Ninja, Clang og deklarasjonsfiler for libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                |
| `windows`    | Windows                    | Byggeverktøy for Flutter-skrivebordsapper i Visual Studio                                        | `windows/<arch>/<flavor>/runner/Release/`                                              |
| `macos`      | macOS                      | Xcode og prosjektets verktøy for Apple-avhengigheter                                             | `macos/Build/Products/Release/butterfly.app`                                           |
| `ios`        | macOS                      | Xcode og prosjektets verktøy for Apple-avhengigheter                                             | `ios/iphoneos/Runner.app` (usignert)                                |
| `web`        | Linux, Windows eller macOS | `wasm-pack` 0.15.0 i PATH                                        | `web/`, inkludert Wasm-biblioteket for OneNote og en service worker for frakoblet bruk |

Kjør disse kommandoene fra rotmappen i kodelageret og velg samme plattform i begge
trinn. Utelater du `--platform`, brukes vertsmaskinens operativsystem:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Bruk for eksempel `--platform linux` for en skrivebordspakke til Linux eller `--platform web`
for nettappen. Bruk `--flavor nightly` for den nattlige appen. Produksjonsversjonen er
standardvalget. Byggekommandoen husker den klargjorte varianten og arkitekturene.
Hvis du endrer dem, må du kjøre klargjøringen på nytt.

Ekstra `--dart-define=KEY=VALUE`-valg huskes også. Byggekommandoen
godtar også `--analyze-size` og `--code-size-directory` for størrelsesrapporter.

Android inkluderer ARMv7, ARM64 og x86_64 som standard. Angi
`--target-platform android-arm64` for å klargjøre en mindre APK. Linux og Windows
bruker vertsmaskinens arkitektur som standard. På Linux kan du også angi et samsvarende mål eksplisitt,
for eksempel `--target-platform linux-arm64` på en ARM64-maskin. Windows bruker vertsarkitekturen
som Flutter velger. macOS klargjør biblioteker for både Intel og Apple Silicon,
og iOS bygger for ARM64-enheter uten kodesignering. Nettbygget
bruker parserens fastsatte Rust-verktøykjede med `wasm32-unknown-unknown` som mål.

Avhengigheter lagres i `.offline-build/<platform>`, inkludert en privat Pub-buffer,
Cargo-bufferen, PDFium-arkiver der de brukes, og Gradle-bufferen for Android.
Bruk `--cache-dir /path/to/cache` i begge kommandoene for å velge en annen plassering.
Flutter og plattformspesifikke SDK-komponenter, installerte Rust-verktøykjeder og buffere for plattformens
byggeverktøy blir liggende der de er installert. Behold disse, den klargjorte bufferen,
den utsjekkede koden og plattformens byggemapper på samme maskin mellom de to
trinnene. Apple-bygg trenger også de klargjorte CocoaPods- og Swift-pakkeavhengighetene.
Nettbygg trenger de klargjorte `wasm-pack`-verktøyene og bufferen deres.
La også `tools/.dart_tool` og pakkeverktøyets installerte Pub-avhengigheter være tilgjengelige.
Kjør skriptet direkte som vist ovenfor, slik at Dart ikke løser avhengigheter
automatisk i det frakoblede trinnet.

Pakkeverktøyet erstatter bare nedlastingsfunksjonen for PDFium i sin private Pub-buffer. Det
støtter arkivoppsettene for Android, Linux, Windows og macOS. iOS beholder den
eksisterende Core Graphics-implementasjonen, og nettversjonen bruker medfølgende Wasm-ressurser.
Ved frakoblet bygging bruker Pub `--offline --enforce-lockfile`, Gradle for Android
løser avhengigheter lokalt, og Cargo bruker frakoblet modus med en låst
avhengighetsgraf.
Endrer du låsefiler, byggekonfigurasjon eller PDFium-arkiver, må du kjøre klargjøringen på nytt.
Byggingen mislykkes hvis det mangler avhengigheter. For å kontrollere at heller ikke SDK-er og andre
byggeverktøy sender uventede nettverksforespørsler, kjører du byggingen med nettverket
avslått. Tillat lokal sløyfetrafikk for prosessene til byggeverktøyene.

De eksisterende CI-jobbene for Android, Linux, Windows, macOS, iOS og nett kjører både
klargjøring og bygging med pakkeverktøyet. Android bruker bygget med eldre pakkemetode på nytt til den frakoblede
kontrollen, og skrivebordsjobbene for x86_64 gjenbruker byggene fra størrelsesanalysen. Andre mål
utfører en inkrementell ombygging uten nettilgang i samme jobb. Kontrollene for Android, Linux og nett
tillater bare lokal sløyfetrafikk. Windows- og Apple-bygg bruker pakkeverktøyets
frakoblede avhengighetsoppløsning med klargjorte buffere for plattformverktøyene.

### Lokalt bygd PDFium

De som lager pakker, kan bruke egne PDFium-arkiver i stedet for å laste ned ferdigbygde
binærfiler fra oppstrømsprosjektet:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` er et alternativ til `--pdfium-dir`. Mappen må inneholde
gzip-komprimerte tar-arkiver for det valgte målet:

| Plattform | Arkivnavn                            | Bibliotek i hvert arkiv |
| --------- | ------------------------------------ | ----------------------- |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`      |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`      |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`        |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`   |

Bare de valgte arkitekturene er nødvendige. Hvert bibliotek må være en vanlig fil
for det aktuelle binærgrensesnittet (ABI). iOS og nettversjonen trenger ikke disse plattformspesifikke arkivene. Bygg
PDFium fra Chromium-grenen angitt av `_pdfiumRelease` i den låste
`pdfium_dart`-pakkens `hook/build.dart`. For tiden er dette `chromium/7811`.

Pakkeverktøyet kontrollerer arkivinnholdet og registrerer SHA-256-hashverdier under klargjøringen.
Disse hashverdiene oppdager endringer mellom trinnene, men bekrefter ikke
opprinnelsen til binærfilene du har lagt inn. F-Droids egne trinn for å bygge PDFium fra
kildekoden gjelder fortsatt. Pakkeverktøyet forventer at arkivene finnes under klargjøringen.

Etter bruk av pakkeverktøyet kan du kjøre `flutter pub get` i `app` for å gjenopprette det vanlige
avhengighetsoppsettet for utvikling. Kjør byggekommandoen til pakkeverktøyet på nytt for å
velge den private bufferen.

---
title: "Byg din egen"
---

1. Installér Git og den version af Flutter, der er angivet i `app/pubspec.yaml`.
2. Klon depotet
3. Navigér til app-mappen
4. Kompilér appen med Flutter-værktøjet
   - `flutter build apk`
   - `flutter build appbundle`
   - [Byg webversionen med understøttelse af OneNote og offlinebrug](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Opret derefter en mappe med navnet »Payload«, kopiér Runner.app ind i den, og pak mappen som en ZIP-fil. Skift derefter filendelsen fra ».zip« til ».ipa«.
5. De kompilerede filer er i byggemappen

## Byg uden netværk

Pakkeværktøjet deler arbejdet op i to trin. Først klargøres afhængighederne online, og derefter bygges appen med de lokale afhængigheder. Med én Dart-kommando kan du bygge til Android, Linux, Windows, macOS, iOS og web. Installér den version af Flutter, der er angivet i `app/pubspec.yaml`, samt [rustup](https://rustup.rs) og værktøjerne til din målplatform.

| `--platform` | Byggemiljø                 | Yderligere krav                                                                              | Resultat under `app/build/`                                                        |
| ------------ | -------------------------- | -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| `android`    | Linux, Windows eller macOS | Java og Android SDK med accepterede licensvilkår                                             | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                 |
| `linux`      | Linux                      | Flutters udviklingsbiblioteker til Linux, CMake, Ninja, Clang og headerfilerne til libsecret | `linux/<arch>/<flavor>/release/bundle/`                                            |
| `windows`    | Windows                    | Visual Studios værktøjer til at bygge Flutter-apps til computere                             | `windows/<arch>/<flavor>/runner/Release/`                                          |
| `macos`      | macOS                      | Xcode og projektets værktøjer til Apple-afhængigheder                                        | `macos/Build/Products/Release/butterfly.app`                                       |
| `ios`        | macOS                      | Xcode og projektets værktøjer til Apple-afhængigheder                                        | `ios/iphoneos/Runner.app` (usigneret)                           |
| `web`        | Linux, Windows eller macOS | `wasm-pack` 0.15.0 i PATH                                    | `web/` inklusive OneNote-biblioteket til Wasm og en service worker til offlinebrug |

Kør kommandoerne fra roden af kodelageret, og vælg samme platform i begge trin. Hvis du udelader `--platform`, bruges værtens operativsystem.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Brug f.eks. `--platform linux` til en skrivebordspakke til Linux eller `--platform web` til webappen. Brug `--flavor nightly` til den natlige udgave. Standardvalget er produktionsudgaven. Byggekommandoen husker den klargjorte variant og arkitekturerne. Hvis du ændrer dem, skal du gentage klargøringen.

Ekstra tilvalg af typen `--dart-define=KEY=VALUE` gemmes også. Byggekommandoen accepterer også `--analyze-size` og `--code-size-directory` til rapporter om størrelsen.

Android omfatter som standard ARMv7, ARM64 og x86_64. Angiv `--target-platform android-arm64` for at klargøre en mindre APK. Linux og Windows bruger som standard værtsmaskinens arkitektur. På Linux kan du også angive et mål, der svarer til værtsmaskinen, f.eks. `--target-platform linux-arm64` på en ARM64-maskine. Windows bruger den værtsarkitektur, som Flutter vælger. Til macOS klargøres biblioteker til både Intel og Apple Silicon. Til iOS bygges der til ARM64-enheder uden kodesignering. Webversionen bygges med den Rust-værktøjskæde, som parseren har fastlåst, og målet `wasm32-unknown-unknown`.

Afhængighederne gemmes i `.offline-build/<platform>`, herunder en separat Pub-cache, Cargo-cachen, eventuelle PDFium-arkiver og Androids Gradle-cache.
Brug `--cache-dir /path/to/cache` i begge kommandoer for at vælge en anden placering.
Flutter, komponenter fra de platformspecifikke SDK’er, installerede Rust-værktøjer og de lokale byggeværktøjers cacher bliver på deres oprindelige placeringer. Behold alt dette på samme maskine mellem de to trin sammen med den klargjorte cache, arbejdskopien og platformenes byggemapper. Apple-platforme kræver også de klargjorte CocoaPods- og Swift-pakker. Webversionen kræver de klargjorte `wasm-pack`-værktøjer og deres cache.
Sørg også for, at `tools/.dart_tool` og pakkeværktøjets installerede Pub-afhængigheder er tilgængelige.
Kør scriptet direkte som vist ovenfor, så Dart ikke automatisk forsøger at finde afhængigheder i offlinetrinnet.

Værktøjet erstatter kun den kode, der henter PDFium, i sin egen Pub-cache. Det understøtter arkivstrukturerne til Android, Linux, Windows og macOS. iOS beholder den eksisterende Core Graphics-løsning, og webversionen bruger de medfølgende Wasm-filer.
Ved offlinebygning bruger Pub `--offline --enforce-lockfile`, Gradle til Android finder afhængighederne offline, og Cargo arbejder offline med en låst afhængighedsgraf.
Hvis du ændrer låsefilerne, byggekonfigurationen eller PDFium-arkiverne, skal du gentage klargøringen.
Hvis en afhængighed mangler, mislykkes bygningen. Hvis du vil kontrollere, at SDK’er og andre byggeværktøjer heller ikke sender uventede netværksanmodninger, skal du bygge uden netværksadgang. Tillad dog loopback-trafik mellem lokale byggeprocesser.

De eksisterende CI-job til Android, Linux, Windows, macOS, iOS og web kører værktøjets klargørings- og byggetrin. Til offlinekontrollen genbruger Android versionen med ældre pakning, mens skrivebordsjob til x86_64 genbruger versionerne fra størrelsesanalysen. For de øvrige mål gentages bygningen trinvist og offline i samme job. Kontrollerne til Android, Linux og web tillader kun loopback-trafik. Til Windows og Apple finder værktøjet afhængighederne offline i de klargjorte cacher til de platformspecifikke værktøjer.

### Lokalt bygget PDFium

Pakkeansvarlige kan levere egne PDFium-arkiver i stedet for at hente binære filer fra det oprindelige projekt.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` kan bruges i stedet for `--pdfium-dir`. Mappen skal indeholde gzip-komprimerede tar-arkiver til det valgte mål.

| Platform | Arkivnavne                           | Bibliotek i hvert arkiv |
| -------- | ------------------------------------ | ----------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`      |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`      |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`        |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`   |

Kun de valgte arkitekturer kræves. Hvert bibliotek skal være en almindelig fil til den pågældende ABI. iOS og web kræver ikke disse platformspecifikke arkiver. Byg PDFium fra den Chromium-gren, der er angivet med `_pdfiumRelease` i den låste version af pakken `pdfium_dart` i filen `hook/build.dart`. Det er i øjeblikket `chromium/7811`.

Under klargøringen kontrollerer værktøjet arkivernes indhold og registrerer SHA-256-hashværdier.
Værdierne afslører ændringer mellem de to trin, men dokumenterer ikke de leverede binære filers oprindelse. F-Droids særskilte trin til at bygge PDFium fra kildekoden gælder stadig. Arkiverne skal være tilgængelige, når værktøjet begynder klargøringen.

Når du har brugt værktøjet, kan du køre `flutter pub get` i `app` for at gendanne den normale opsætning af afhængigheder til udvikling. Kør værktøjets byggekommando igen for at vælge dets egen cache.

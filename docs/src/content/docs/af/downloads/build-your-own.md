---
title: "Bou dit self"
---

1. Installeer Git en die Flutter-weergawe wat in `app/pubspec.yaml` aangedui word
2. Kloon die bewaarplek
3. Gaan na die appgids
4. Gebruik die Flutter-nutsprogram om die toepassing te kompileer
   - `flutter build apk`
   - `flutter build appbundle`
   - [Bou vir die web met ondersteuning vir OneNote en vanlyn gebruik](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Skep daarna ’n gids met die naam "Payload", kopieer Runner.app daarin en maak ’n ZIP-argief van die Payload-gids. Verander dan die uitbreiding van ".zip" na ".ipa".
5. Die gekompileerde lêers is in die build-gids

## Vanlyn bouwerk

Die verpakkingshulpmiddel skei die aanlyn voorbereiding van afhanklikhede van die bouproses
met plaaslike afhanklikhede. Dit ondersteun Android, Linux, Windows, macOS, iOS en die web met
een Dart-opdrag. Installeer die Flutter-weergawe wat in `app/pubspec.yaml` aangedui word,
[rustup](https://rustup.rs) en die nutsprogramme vir jou teiken:

| `--platform` | Boustelsel              | Bykomende vereistes                                                                     | Uitvoer onder `app/build/`                                               |
| ------------ | ----------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `android`    | Linux, Windows of macOS | Java en die Android SDK met aanvaarde lisensies                                         | `app/outputs/flutter-apk/app-<flavor>-release.apk`                       |
| `linux`      | Linux                   | Flutter se Linux-ontwikkelingsbiblioteke, CMake, Ninja, Clang en die libsecret-koplêers | `linux/<arch>/<flavor>/release/bundle/`                                  |
| `windows`    | Windows                 | Visual Studio se bounutsgoed vir Flutter-werkskermtoepassings                           | `windows/<arch>/<flavor>/runner/Release/`                                |
| `macos`      | macOS                   | Xcode en die projek se nutsgoed vir Apple-afhanklikhede                                 | `macos/Build/Products/Release/butterfly.app`                             |
| `ios`        | macOS                   | Xcode en die projek se nutsgoed vir Apple-afhanklikhede                                 | `ios/iphoneos/Runner.app` (ongeteken)                 |
| `web`        | Linux, Windows of macOS | `wasm-pack` 0.15.0 op PATH                              | `web/`, insluitend die OneNote-Wasm-biblioteek en die vanlyn dienswerker |

Voer hierdie opdragte vanuit die wortelgids van die repositorium uit en kies dieselfde platform vir albei
stappe. As jy `--platform` weglaat, word die gasheerstelsel se bedryfstelsel by verstek gebruik:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Gebruik byvoorbeeld `--platform linux` vir ’n Linux-werkskermpakket of `--platform web`
vir die webtoepassing. Gebruik `--flavor nightly` vir die nagtelike toepassing. Produksie is die
verstek. Die bouopdrag onthou die voorbereide variant en argitekture.
As jy dit verander, moet jy die voorbereiding herhaal.

Bykomende opsies vir `--dart-define=KEY=VALUE` word ook onthou. Die bouopdrag
aanvaar ook `--analyze-size` en `--code-size-directory` vir grootteverslae.

Android sluit ARMv7, ARM64 en x86_64 by verstek in. Gee
`--target-platform android-arm64` deur om ’n kleiner APK voor te berei. Linux en Windows
gebruik by verstek die gasheerstelsel se argitektuur. Linux aanvaar ook ’n uitdruklik aangeduide ooreenstemmende teiken,
soos `--target-platform linux-arm64` op ’n ARM64-gasheerstelsel. Windows gebruik die gasheerargitektuur
wat Flutter kies. macOS berei biblioteke vir Intel en Apple Silicon voor,
en iOS bou vir ARM64-toestelle sonder kodeondertekening. Die webbouproses
gebruik die ontleder se vasgestelde Rust-nutsketting met die `wasm32-unknown-unknown`-teiken.

Afhanklikhede word in `.offline-build/<platform>` gestoor, insluitend ’n private Pub-kas,
die Cargo-kas, PDFium-argiewe waar van toepassing en Android se Gradle-kas.
Gebruik `--cache-dir /path/to/cache` met albei opdragte om ’n ander ligging te kies.
Flutter- en platformspesifieke SDK-komponente, geïnstalleerde Rust-nutskettings en die kas van plaaslike
bounutsgoed bly waar hulle geïnstalleer is. Hou dit, die voorbereide kas,
die uitgeboekte bronkode en die bougidse vir die platform op dieselfde masjien tussen die twee
stappe. Apple-bouprosesse benodig ook die voorbereide CocoaPods- of Swift-pakketafhanklikhede.
Webbouprosesse benodig die voorbereide `wasm-pack`-nutsgoed en hul kas.
Hou `tools/.dart_tool` en die hulpmiddel se geïnstalleerde Pub-afhanklikhede ook beskikbaar.
Roep die skrip direk aan soos hier bo gewys sodat Dart nie tydens die vanlyn stap
outomaties afhanklikhede probeer oplos nie.

Die hulpmiddel vervang net die PDFium-aflaaihaak in sy private Pub-kas. Dit
ondersteun die argiefuitlegte van Android, Linux, Windows en macOS. iOS behou sy
bestaande Core Graphics-implementering en die web gebruik sy verpakte Wasm-bates.
Tydens die vanlyn bouproses gebruik Pub `--offline --enforce-lockfile`, Android se Gradle
los afhanklikhede vanlyn op en Cargo gebruik vanlyn modus en ’n geslote
afhanklikheidsgraaf.
Wanneer sluitlêers, die bouopstelling of PDFium-argiewe verander, moet jy die voorbereiding herhaal.
Ontbrekende afhanklikhede laat die bouproses misluk. Om te bevestig dat SDK’s en ander bounutsgoed
ook geen onverwagte netwerkversoeke rig nie, skakel die netwerk af terwyl jy bou,
maar laat teruglusverkeer vir plaaslike bouprosesse toe.

Die bestaande CI-take vir Android, Linux, Windows, macOS, iOS en die web voer die hulpmiddel se
voorbereidings- en boustappe uit. Android hergebruik die bouproses met die ou verpakkingsmetode vir die vanlyn
toets, en die x86_64-werkskermtake hergebruik hul bouprosesse vir grootteontleding. Ander teikens
voer in dieselfde taak ’n inkrementele vanlyn herbou uit. Die toetse vir Android, Linux en die web
laat slegs teruglusverkeer toe. Windows en Apple gebruik die hulpmiddel se vanlyn
afhanklikheidsoplossing met hul voorbereide kasse vir plaaslike nutsgoed.

### Plaaslik geboude PDFium

Pakketbouers kan hul eie PDFium-argiewe verskaf in plaas daarvan om die oorspronklike projek se
binêre lêers af te laai:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` is ’n alternatief vir `--pdfium-dir`. Die gids moet
die gekose teiken se gzip-saamgeperste tar-argiewe bevat:

| Platform | Argiefname                           | Biblioteek in elke argief |
| -------- | ------------------------------------ | ------------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`        |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`        |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`          |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`     |

Slegs die gekose argitekture is nodig. Elke biblioteek moet ’n gewone lêer
vir die betrokke ABI wees. iOS en die web het nie dié platformspesifieke argiewe nodig nie. Bou
PDFium uit die Chromium-tak wat `_pdfiumRelease` in die vasgestelde
`pdfium_dart`-pakket se `hook/build.dart` aandui. Tans is dit `chromium/7811`.

Die hulpmiddel gaan die inhoud van die argiewe na en teken SHA-256-hutswaardes tydens voorbereiding aan.
Dié hutswaardes wys veranderings tussen die twee stappe, maar bevestig nie die
herkoms van die verskafte binêre lêers nie. F-Droid se afsonderlike stappe om PDFium uit
bronkode te bou, geld steeds. Die hulpmiddel verwag dat dié argiewe reeds tydens voorbereiding bestaan.

Nadat jy die hulpmiddel gebruik het, voer `flutter pub get` in `app` uit om die gewone
afhanklikheidsopstelling vir ontwikkeling te herstel. Voer die hulpmiddel se bouopdrag weer uit om
sy private kas te kies.

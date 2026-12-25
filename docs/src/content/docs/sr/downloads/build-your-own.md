---
title: "Samostalno kompajliranje"
---

1. Instalirajte Git i verziju Fluttera navedenu u `app/pubspec.yaml`
2. Klonirajte repozitorijum
3. Pređite u direktorijum aplikacije
4. Koristite alat Flutter za prevođenje aplikacije u izvršni oblik
   - `flutter build apk`
   - `flutter build appbundle`
   - [Izgradnja za veb sa podrškom za OneNote i rad van mreže](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   zatim napravite fasciklu pod nazivom „Payload”, kopirajte u nju Runner.app i zapakujte fasciklu Payload u ZIP arhivu. Zatim promenite nastavak „.zip” u „.ipa”.
5. Prevedene datoteke nalaze se u direktorijumu za izgradnju

## Kompajliranje van mreže

Pomoćni alat za pakovanje razdvaja pripremu zavisnosti preko mreže od izgradnje sa
lokalnim zavisnostima. Podržava Android, Linux, Windows, macOS, iOS i veb pomoću
jedne Dart komande. Instalirajte verziju Fluttera navedenu u `app/pubspec.yaml` i
[rustup](https://rustup.rs), kao i alate za ciljnu platformu:

| `--platform` | Sistem za izgradnju      | Dodatni preduslovi                                                                          | Izlaz u `app/build/`                                                           |
| ------------ | ------------------------ | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| `android`    | Linux, Windows ili macOS | Java i Android SDK sa prihvaćenim licencama                                                 | `app/outputs/flutter-apk/app-<flavor>-release.apk`                             |
| `linux`      | Linux                    | Razvojne biblioteke Fluttera za Linux, CMake, Ninja, Clang i zaglavlja biblioteke libsecret | `linux/<arch>/<flavor>/release/bundle/`                                        |
| `windows`    | Windows                  | Alati iz okruženja Visual Studio za izgradnju Flutter aplikacija za računare                | `windows/<arch>/<flavor>/runner/Release/`                                      |
| `macos`      | macOS                    | Xcode i projektni alati za upravljanje zavisnostima na Apple platformama                    | `macos/Build/Products/Release/butterfly.app`                                   |
| `ios`        | macOS                    | Xcode i projektni alati za upravljanje zavisnostima na Apple platformama                    | `ios/iphoneos/Runner.app` (bez potpisa)                     |
| `web`        | Linux, Windows ili macOS | `wasm-pack` 0.15.0 u promenljivoj PATH                      | `web/`, uključujući OneNote Wasm biblioteku i servisni proces za rad van mreže |

Pokrenite ove komande iz korena repozitorijuma i izaberite istu platformu za oba
koraka. Ako izostavite `--platform`, koristi se operativni sistem domaćina:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Na primer, koristite `--platform linux` za paket za Linux računare ili `--platform web`
za veb-aplikaciju. Za noćnu verziju koristite `--flavor nightly`. Podrazumevana je
produkcijska verzija. Komanda za izgradnju pamti pripremljenu varijantu i arhitekture.
Ako ih promenite, ponovite pripremu.

Pamte se i dodatne opcije `--dart-define=KEY=VALUE`. Komanda za izgradnju
prihvata i `--analyze-size` i `--code-size-directory` za izveštaje o veličini.

Android podrazumevano uključuje ARMv7, ARM64 i x86_64. Prosledite
`--target-platform android-arm64` da biste pripremili manji APK. Linux i Windows
podrazumevano koriste arhitekturu računara domaćina. Linux prihvata i izričito naveden odgovarajući cilj,
na primer `--target-platform linux-arm64` na ARM64 računaru. Windows koristi arhitekturu
domaćina koju izabere Flutter. macOS priprema biblioteke i za Intel i za Apple Silicon,
a iOS se gradi za ARM64 uređaje bez potpisivanja koda. Izgradnja za veb
koristi fiksiranu verziju Rust alata iz parsera sa ciljem `wasm32-unknown-unknown`.

Zavisnosti se čuvaju u `.offline-build/<platform>`, uključujući privatni Pub
keš, Cargo keš, PDFium arhive gde se koriste i Gradle keš za Android.
Koristite `--cache-dir /path/to/cache` u obe komande da biste izabrali drugu lokaciju.
Komponente Fluttera i izvornih razvojnih paketa, instalirani skupovi Rust alata i keševi izvornih
alata za izgradnju ostaju na lokacijama na kojima su instalirani. Zadržite njih, pripremljeni keš,
radnu kopiju i direktorijume za izgradnju platforme na istom računaru između dva
koraka. Za Apple platforme potrebne su i pripremljene zavisnosti paketa CocoaPods/Swift.
Za veb su potrebni pripremljeni alati `wasm-pack` i njihov keš.
Ostavite dostupnim i `tools/.dart_tool` i instalirane Pub zavisnosti pomoćnog alata.
Pozovite skriptu direktno kao što je prikazano iznad da Dart ne bi automatski razrešavao zavisnosti
tokom koraka van mreže.

Pomoćni alat zamenjuje mehanizam preuzimanja PDFium-a samo u svom privatnom Pub kešu. Podržava
strukture arhiva za Android, Linux, Windows i macOS. iOS zadržava
postojeću implementaciju Core Graphics, a veb koristi zapakovane Wasm resurse.
Tokom izgradnje van mreže Pub koristi `--offline --enforce-lockfile`, Gradle za Android
razrešava zavisnosti van mreže, a Cargo radi van mreže uz zaključan
graf zavisnosti.
Izmenjene datoteke za zaključavanje, konfiguracija izgradnje ili PDFium arhive zahtevaju ponovnu pripremu.
Ako nedostaju zavisnosti, izgradnja neće uspeti. Da biste proverili da ni razvojni paketi ni drugi alati za
izgradnju ne šalju neočekivane mrežne zahteve, pokrenite izgradnju uz isključenu
mrežu i dozvolite komunikaciju preko povratne petlje za lokalne procese izgradnje.

Postojeći CI poslovi za Android, Linux, Windows, macOS, iOS i veb pokreću
korake pripreme i izgradnje pomoćnog alata. Android za proveru van mreže ponovo koristi izdanje napravljeno starijim načinom
pakovanja, a poslovi za x86_64 računare koriste izdanja za analizu veličine. Za ostale ciljeve
izgradnja se ponavlja inkrementalno van mreže u istom poslu. Provere za Android, Linux i veb
rade samo preko povratne petlje. Za Windows i Apple platforme pomoćni alat
razrešava zavisnosti van mreže uz pripremljene keševe izvornih alata.

### Lokalno kompajliran PDFium

Autori paketa mogu obezbediti sopstvene PDFium arhive umesto preuzimanja binarnih datoteka
iz izvornog projekta:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` je alternativa za `--pdfium-dir`. Direktorijum mora sadržati
tar arhive za izabrani cilj komprimovane pomoću gzip-a:

| Platforma | Nazivi arhiva                        | Biblioteka unutar svake arhive |
| --------- | ------------------------------------ | ------------------------------ |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`             |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`             |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`               |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`          |

Potrebne su samo izabrane arhitekture. Svaka biblioteka mora biti obična datoteka
za odgovarajući ABI. Za iOS i veb ove izvorne arhive nisu potrebne. Izgradite
PDFium iz Chromium grane koju određuje `_pdfiumRelease` u zaključanoj verziji
paketa `pdfium_dart` u datoteci `hook/build.dart`. Trenutno je to `chromium/7811`.

Pomoćni alat tokom pripreme proverava sadržaj arhiva i beleži SHA-256 heš vrednosti.
Ove vrednosti otkrivaju promene između dva koraka, ali ne potvrđuju
poreklo dostavljenih binarnih datoteka. I dalje važe zasebni koraci F-Droida za izgradnju PDFium-a iz
izvornog koda. Pomoćni alat očekuje da te arhive postoje tokom pripreme.

Posle korišćenja pomoćnog alata, pokretanjem `flutter pub get` u `app` vraćate uobičajenu
konfiguraciju zavisnosti za razvoj. Ponovo pokrenite komandu za izgradnju pomoćnog alata da biste
izabrali njegov privatni keš.

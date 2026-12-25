---
title: "Rakenna oma"
---

1. Asenna Git ja tiedostossa `app/pubspec.yaml` määritetty Flutter-versio.
2. Monista tietovarasto
3. Siirry sovelluksen hakemistoon
4. Käännä sovellus Flutter-työkalulla
   - `flutter build apk`
   - `flutter build appbundle`
   - [Käännä verkkoversio OneNote- ja offline-tuella](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Luo sitten kansio nimeltä Payload, kopioi Runner.app siihen ja pakkaa Payload-kansio ZIP-tiedostoksi. Vaihda lopuksi tiedostopääte .zip päätteeksi .ipa.
5. Käännetyt tiedostot ovat koostamishakemistossa

## Kääntäminen ilman verkkoyhteyttä

Paketointityökalu erottaa verkossa tehtävän riippuvuuksien valmistelun ja paikallisia riippuvuuksia käyttävän käännösvaiheen toisistaan. Samalla Dart-komennolla voi kääntää sovelluksen Androidille, Linuxille, Windowsille, macOS:lle, iOS:lle ja verkkoon. Asenna tiedostossa `app/pubspec.yaml` määritetty Flutter-versio, [rustup](https://rustup.rs) ja kohdealustan työkalut.

| `--platform` | Käännösympäristö         | Muut vaatimukset                                                                      | Tuloste hakemistossa `app/build/`                                                    |
| ------------ | ------------------------ | ------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `android`    | Linux, Windows tai macOS | Java ja Android SDK, joiden käyttöoikeusehdot on hyväksytty                           | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                   |
| `linux`      | Linux                    | Flutterin Linux-kehityskirjastot, CMake, Ninja, Clang ja libsecretin otsikkotiedostot | `linux/<arch>/<flavor>/release/bundle/`                                              |
| `windows`    | Windows                  | Visual Studion työkalut Flutter-työpöytäsovellusten kääntämiseen                      | `windows/<arch>/<flavor>/runner/Release/`                                            |
| `macos`      | macOS                    | Xcode ja projektin riippuvuustyökalut Applen alustoille                               | `macos/Build/Products/Release/butterfly.app`                                         |
| `ios`        | macOS                    | Xcode ja projektin riippuvuustyökalut Applen alustoille                               | `ios/iphoneos/Runner.app` (allekirjoittamaton)                    |
| `web`        | Linux, Windows tai macOS | `wasm-pack` 0.15.0 PATH-hakupolussa                   | `web/`, mukana OneNoten Wasm-kirjasto ja offline-käytön mahdollistava service worker |

Suorita nämä komennot koodivaraston juuresta. Valitse sama alusta molemmissa vaiheissa. Jos jätät valitsimen `--platform` pois, käytetään isäntäkoneen käyttöjärjestelmää.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Käytä esimerkiksi Linuxin työpöytäpaketille valitsinta `--platform linux` ja verkkosovellukselle valitsinta `--platform web`. Valitse yöversio valitsimella `--flavor nightly`. Oletuksena on tuotantoversio. Käännöskomento muistaa valmistellun version ja arkkitehtuurit. Jos muutat niitä, tee valmistelu uudelleen.

Myös ylimääräiset `--dart-define=KEY=VALUE`-valitsimet tallennetaan. Kokoraportteja varten käännöskomento hyväksyy myös valitsimet `--analyze-size` ja `--code-size-directory`.

Android-versio sisältää oletuksena ARMv7-, ARM64- ja x86_64-arkkitehtuurit. Saat pienemmän APK:n valitsimella `--target-platform android-arm64`. Linux ja Windows käyttävät oletuksena isäntäkoneen arkkitehtuuria. Linuxissa voit myös määrittää isäntäkoneen arkkitehtuuria vastaavan kohteen erikseen, esimerkiksi `--target-platform linux-arm64` ARM64-koneella. Windows käyttää Flutterin valitsemaa isäntäkoneen arkkitehtuuria. macOS:lle valmistellaan sekä Intelin että Applen piirien kirjastot. iOS-versio käännetään ARM64-laitteille ilman koodin allekirjoitusta. Verkkoversio käyttää jäsentimelle kiinnitettyä Rust-työkaluketjua ja kohdetta `wasm32-unknown-unknown`.

Riippuvuudet tallennetaan hakemistoon `.offline-build/<platform>`. Näitä ovat erillinen Pub-välimuisti, Cargo-välimuisti, mahdolliset PDFium-arkistot ja Androidin Gradle-välimuisti.
Voit valita toisen sijainnin lisäämällä `--cache-dir /path/to/cache` molempiin komentoihin.
Flutterin ja alustakohtaisten SDK:iden osat, asennetut Rust-työkaluketjut sekä alustakohtaisten käännöstyökalujen välimuistit pysyvät alkuperäisissä sijainneissaan. Pidä nämä, valmisteltu välimuisti, koodin työkopio ja alustakohtaiset käännöshakemistot samalla koneella vaiheiden välillä. Applen alustat tarvitsevat myös valmistellut CocoaPods- ja Swift-pakettien riippuvuudet. Verkkoversio tarvitsee valmistellut `wasm-pack`-työkalut ja niiden välimuistin.
Säilytä myös `tools/.dart_tool` ja apuohjelman asennetut Pub-riippuvuudet.
Kutsu komentosarjaa suoraan yllä olevan esimerkin mukaisesti, jotta Dart ei selvitä riippuvuuksia automaattisesti offline-vaiheessa.

Apuohjelma korvaa PDFiumin latauskoodin vain omassa Pub-välimuistissaan. Se tukee Androidin, Linuxin, Windowsin ja macOS:n arkistorakenteita. iOS käyttää edelleen Core Graphicsia ja verkkoversio mukana toimitettuja Wasm-resursseja.
Offline-käännöksessä Pub käyttää valitsimia `--offline --enforce-lockfile`, Androidin Gradle selvittää riippuvuudet ilman verkkoyhteyttä ja Cargo käyttää offline-tilaa ja lukittua riippuvuusgraafia.
Jos lukkotiedostot, käännösasetukset tai PDFium-arkistot muuttuvat, valmistelu on tehtävä uudelleen.
Jos riippuvuuksia puuttuu, käännös epäonnistuu. Voit tarkistaa, etteivät SDK:t tai muut käännöstyökalut tee odottamattomia verkkopyyntöjä, suorittamalla käännöksen ilman verkkoyhteyttä. Salli kuitenkin paikallisten käännösprosessien liikenne loopback-liitännän kautta.

Nykyiset Androidin, Linuxin, Windowsin, macOS:n, iOS:n ja verkkoversion CI-tehtävät suorittavat apuohjelman valmistelu- ja käännösvaiheet. Androidin offline-tarkistuksessa käytetään uudelleen vanhalla tavalla pakattua versiota. Työpöydän x86_64-tehtävät käyttävät kokoanalyysia varten käännettyjä versioita. Muille kohteille tehdään samassa tehtävässä uusi, vain muutokset huomioiva offline-käännös. Androidin, Linuxin ja verkkoversion tarkistukset sallivat vain loopback-liikenteen. Windowsissa ja Applen alustoilla apuohjelma selvittää riippuvuudet offline-tilassa alustakohtaisten työkalujen valmistelluista välimuisteista.

### Paikallisesti käännetty PDFium

Pakettien ylläpitäjät voivat toimittaa omat PDFium-arkistonsa sen sijaan, että lataisivat alkuperäisen projektin valmiit binaarit.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` on vaihtoehto valitsimelle `--pdfium-dir`. Hakemiston on sisällettävä valitun kohteen gzip-pakatut tar-arkistot.

| Alusta  | Arkistojen nimet                     | Kunkin arkiston sisältämä kirjasto |
| ------- | ------------------------------------ | ---------------------------------- |
| Android | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`                 |
| Linux   | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`                 |
| Windows | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`                   |
| macOS   | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`              |

Vain valitut arkkitehtuurit tarvitaan. Jokaisen kirjaston on oltava kyseisen ABI:n mukainen tavallinen tiedosto. iOS ja verkkoversio eivät tarvitse näitä alustakohtaisia arkistoja. Käännä PDFium arvon `_pdfiumRelease` määrittämästä Chromium-haarasta. Arvo löytyy lukitun `pdfium_dart`-paketin tiedostosta `hook/build.dart` ja on tällä hetkellä `chromium/7811`.

Valmistelun aikana apuohjelma tarkistaa arkistojen sisällön ja tallentaa SHA-256-tiivisteet.
Tiivisteet paljastavat vaiheiden välillä tapahtuneet muutokset, mutta eivät todista toimitettujen binaarien alkuperää. F-Droidissa PDFium on edelleen käännettävä erikseen lähdekoodista. Apuohjelma tarvitsee arkistot jo valmisteluvaiheessa.

Kun olet käyttänyt apuohjelmaa, palauta kehityksen tavalliset riippuvuusasetukset suorittamalla `flutter pub get` hakemistossa `app`. Valitse apuohjelman oma välimuisti suorittamalla sen käännöskomento uudelleen.

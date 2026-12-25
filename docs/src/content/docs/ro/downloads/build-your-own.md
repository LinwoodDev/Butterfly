---
title: "Construiți-vă propriul"
---

1. Instalează Git și versiunea Flutter indicată în `app/pubspec.yaml`
2. Clonează depozitul
3. Navigați în directorul de aplicații
4. Compilează aplicația cu Flutter
   - `flutter build apk`
   - `flutter build appbundle`
   - [Compilare pentru web cu suport pentru OneNote și funcționare offline](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   apoi creează un dosar numit „Payload”, copiază Runner.app în el și arhivează dosarul Payload în format ZIP. Schimbă apoi extensia „.zip” în „.ipa”.
5. Fișierele compilate sunt în directorul de construcții

## Compilări offline

Utilitarul de împachetare separă pregătirea online a dependențelor de compilarea cu
dependențe locale. Acceptă Android, Linux, Windows, macOS, iOS și web printr-o
singură comandă Dart. Instalează versiunea Flutter indicată în `app/pubspec.yaml` și
[rustup](https://rustup.rs), plus uneltele necesare pentru platforma țintă:

| `--platform` | Sistem gazdă pentru compilare | Cerințe suplimentare                                                                              | Rezultat în `app/build/`                                                                                 |
| ------------ | ----------------------------- | ------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows sau macOS      | Java și Android SDK cu licențele acceptate                                                        | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                                       |
| `linux`      | Linux                         | Bibliotecile Flutter pentru dezvoltare pe Linux, CMake, Ninja, Clang și fișierele antet libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                                  |
| `windows`    | Windows                       | Uneltele Visual Studio pentru compilarea aplicațiilor desktop Flutter                             | `windows/<arch>/<flavor>/runner/Release/`                                                                |
| `macos`      | macOS                         | Xcode și uneltele proiectului pentru gestionarea dependențelor Apple                              | `macos/Build/Products/Release/butterfly.app`                                                             |
| `ios`        | macOS                         | Xcode și uneltele proiectului pentru gestionarea dependențelor Apple                              | `ios/iphoneos/Runner.app` (nesemnat)                                                  |
| `web`        | Linux, Windows sau macOS      | `wasm-pack` 0.15.0 în PATH                                        | `web/`, inclusiv biblioteca Wasm pentru OneNote și componenta service worker pentru funcționarea offline |

Rulează comenzile din rădăcina depozitului, alegând aceeași platformă pentru ambele
etape. Dacă omiți `--platform`, se folosește implicit sistemul de operare gazdă:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

De exemplu, folosește `--platform linux` pentru un pachet desktop Linux sau `--platform web`
pentru aplicația web. Folosește `--flavor nightly` pentru versiunea nightly. Implicit se compilează varianta
de producție. Comanda de compilare reține varianta și arhitecturile pregătite.
Dacă le schimbi, trebuie să repeți pregătirea.

Se rețin și opțiunile suplimentare `--dart-define=KEY=VALUE`. Comanda de compilare
acceptă și `--analyze-size` și `--code-size-directory` pentru rapoarte de dimensiune.

Pe Android se includ implicit ARMv7, ARM64 și x86_64. Transmite
`--target-platform android-arm64` pentru a pregăti un APK mai mic. Linux și Windows
folosesc implicit arhitectura gazdei. Pe Linux poți indica explicit și o țintă compatibilă,
precum `--target-platform linux-arm64` pe o gazdă ARM64. Pe Windows se folosește arhitectura
gazdei selectată de Flutter. Pentru macOS se pregătesc biblioteci atât pentru Intel, cât și pentru Apple Silicon,
iar pentru iOS se compilează fără semnarea codului pentru dispozitive ARM64. Compilarea web
folosește versiunea fixată a uneltelor Rust ale analizorului cu ținta `wasm32-unknown-unknown`.

Dependențele se stochează în `.offline-build/<platform>`, inclusiv un cache Pub
privat, cache-ul Cargo, arhivele PDFium unde sunt folosite și cache-ul Gradle pentru Android.
Folosește `--cache-dir /path/to/cache` în ambele comenzi pentru a alege altă locație.
Componentele Flutter și ale SDK-urilor native, seturile de unelte Rust instalate și cache-urile uneltelor native de
compilare rămân în locurile unde au fost instalate. Între cele două etape, păstrează pe același calculator toate acestea, cache-ul pregătit,
copia locală a codului și directoarele de compilare ale
platformelor. Compilările pentru Apple necesită și dependențele CocoaPods/Swift pregătite.
Cele pentru web necesită uneltele `wasm-pack` pregătite și cache-ul lor.
Păstrează disponibile și `tools/.dart_tool` și dependențele Pub instalate ale utilitarului.
Apelează scriptul direct, așa cum se arată mai sus, pentru ca Dart să nu rezolve automat dependențele
în etapa offline.

Utilitarul înlocuiește rutina de descărcare PDFium doar în cache-ul său Pub privat. Acesta
acceptă structurile de arhivă pentru Android, Linux, Windows și macOS. iOS păstrează
implementarea Core Graphics existentă, iar versiunea web folosește resursele Wasm incluse.
La compilarea offline, Pub folosește `--offline --enforce-lockfile`, Gradle pentru Android
rezolvă dependențele offline, iar Cargo folosește modul offline și un graf
fix de dependențe.
Dacă modifici fișierele de blocare a versiunilor, configurația de compilare sau arhivele PDFium, repetă pregătirea.
Compilarea eșuează dacă lipsesc dependențe. Pentru a verifica dacă SDK-urile și celelalte unelte de
compilare fac cereri de rețea neprevăzute, rulează compilarea cu rețeaua
dezactivată, permițând conexiunile loopback pentru procesele locale de compilare.

Sarcinile CI existente pentru Android, Linux, Windows, macOS, iOS și web execută etapele de
pregătire și compilare ale utilitarului. Pentru verificarea offline, Android refolosește compilarea în format Legacy,
iar sarcinile desktop x86_64 refolosesc compilările pentru analiza dimensiunii. Celelalte ținte
repetă compilarea incremental, offline, în cadrul aceleiași sarcini. Verificările pentru Android, Linux și web
permit doar conexiuni loopback. Compilările pentru Windows și Apple folosesc rezolvarea offline
a dependențelor de către utilitar, cu cache-urile pregătite ale uneltelor native.

### PDFium compilat local

Cei care pregătesc pachetele pot furniza propriile arhive PDFium în loc să descarce fișierele binare
din proiectul de origine:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` este o alternativă la `--pdfium-dir`. Directorul trebuie să conțină
arhivele tar comprimate cu gzip pentru ținta selectată:

| Platformă | Numele arhivelor                     | Biblioteca din fiecare arhivă |
| --------- | ------------------------------------ | ----------------------------- |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`            |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`            |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`              |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`         |

Sunt necesare doar arhitecturile selectate. Fiecare bibliotecă trebuie să fie un fișier obișnuit
pentru interfața ABI corespunzătoare. Versiunile pentru iOS și web nu necesită aceste arhive native. Compilează
PDFium din ramura Chromium indicată de `_pdfiumRelease` în `hook/build.dart` din versiunea fixată
a pachetului `pdfium_dart`. În prezent, aceasta este `chromium/7811`.

În timpul pregătirii, utilitarul verifică conținutul arhivelor și înregistrează valorile hash SHA-256.
Aceste valori detectează modificările dintre cele două etape, fără a stabili
proveniența fișierelor binare furnizate. Rămân valabili pașii separați ai F-Droid pentru compilarea PDFium din
codul sursă. Utilitarul presupune că aceste arhive există în timpul pregătirii.

După utilizarea utilitarului, rulează `flutter pub get` în `app` pentru a restabili configurația obișnuită
a dependențelor pentru dezvoltare. Rulează din nou comanda de compilare a utilitarului pentru a
selecta cache-ul său privat.

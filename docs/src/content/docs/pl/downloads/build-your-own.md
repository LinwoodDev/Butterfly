---
title: "Zbuduj swój własny"
---

1. Zainstaluj git i wersję Flutter określoną w `app/pubspec.yaml`
2. Sklonuj repozytorium
3. Przejdź do katalogu aplikacji
4. Skompiluj aplikację za pomocą narzędzia Flutter
   - `flutter build apk`
   - `flutter build appbundle`
   - [Kompilacja wersji internetowej z obsługą OneNote i trybu offline](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   później utwórz folder o nazwie "Payload", skopiuj do niego Runner.app i zarchiwizuj do zip folder payload. Następnie nazwę rozszerzenia z ".zip" na ".ipa".
5. Skompilowane pliki są w katalogu kompilacji

## Kompilacje offline

Narzędzie do tworzenia pakietów oddziela przygotowanie zależności online od kompilacji z lokalnymi zależnościami. Jedno polecenie Dart obsługuje Androida, Linux, Windows, macOS, iOS i wersję internetową. Zainstaluj wersję Fluttera podaną w `app/pubspec.yaml`, [rustup](https://rustup.rs) i narzędzia dla platformy docelowej.

| `--platform` | Zbuduj host              | Dodatkowe wymagania                                                         | Wyjście w pliku `app/build/`                                          |
| ------------ | ------------------------ | --------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| `android`    | Linux, Windows lub macOS | SDK Java i Android z zaakceptowanymi licencjami                             | `app/outputs/flutter-apk/app-<flavor>-release.apk`                    |
| `linux`      | Linux                    | Biblioteki programistyczne Flutter's Linux, CMake, Ninja, Clang i libsecret | `linux/<arch>/<flavor>/release/bundle/`                               |
| `windows`    | Windows                  | Narzędzia do kompilacji Flutter Visual Studio                               | `windows/<arch>/<flavor>/runner/Release/`                             |
| `macos`      | macOS                    | Xcode i narzędzia zależności projektu Apple                                 | `macos/Build/Products/Release/butterfly.app`                          |
| `ios`        | macOS                    | Xcode i narzędzia zależności projektu Apple                                 | `ios/iphoneos/Runner.app` (niepodpisany)           |
| `web`        | Linux, Windows lub macOS | `wasm-pack` 0.15.0 w PATH                   | `web/`, łącznie z biblioteką OneNote Wasm oraz offline service worker |

Uruchom te polecenia w katalogu głównym repozytorium i wybierz tę samą platformę w obu krokach. Jeśli pominiesz `--platform`, zostanie użyty system operacyjny komputera kompilującego.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Na przykład użyj `--platform linux` dla pakietu na Linux lub `--platform web` dla aplikacji internetowej. Użyj `--flavor nightly` do wersji nocnej. Domyślnie tworzona jest wersja produkcyjna. Polecenie kompilacji zapamiętuje przygotowany wariant i architektury. Po ich zmianie powtórz przygotowanie.

Dodatkowe opcje `--dart-define=KEY=VALUE` są również zapamiętywane. Polecenie przyjmuje też `--analyze-size` i `--code-size-directory` do tworzenia raportów o rozmiarze.

Wersja na Androida domyślnie obejmuje ARMv7, ARM64 i x86_64. Użyj `--target-platform android-arm64`, aby przygotować mniejszy plik APK. Linux i Windows domyślnie używają architektury komputera kompilującego. W systemie Linux można też jawnie wskazać zgodną architekturę, np. `--target-platform linux-arm64` na komputerze ARM64. Windows używa architektury komputera wybranej przez Fluttera. macOS przygotowuje biblioteki dla Intel i Apple Silicon. Kompilacja iOS jest przeznaczona dla urządzeń ARM64 bez podpisywania kodu. Kompilacja internetowa używa zestawu narzędzi Rust wskazanego przez parser z platformą docelową `wasm32-unknown-unknown`.

Zależności są przechowywane w `.offline-build/<platform>` wraz z prywatną pamięcią podręczną Pub, pamięcią Cargo, używanymi archiwami PDFium i pamięcią Gradle dla Androida.
Aby wybrać inne miejsce, dodaj `--cache-dir /path/to/cache` do obu poleceń.
Flutter, komponenty natywnych SDK, zainstalowane zestawy narzędzi Rust i pamięci podręczne natywnych narzędzi kompilacji pozostają w pierwotnych lokalizacjach. Między krokami pozostaw je, przygotowaną pamięć podręczną, kopię repozytorium i katalogi kompilacji platformy na tym samym komputerze. Kompilacje Apple wymagają przygotowanych zależności CocoaPods i pakietów Swift. Wersja internetowa wymaga przygotowanych narzędzi `wasm-pack` i ich pamięci podręcznej.
Zachowaj też `tools/.dart_tool` oraz zależności Pub zainstalowane dla narzędzia.
Wywołaj skrypt bezpośrednio, jak pokazano wyżej, aby Dart nie rozwiązywał automatycznie zależności podczas etapu offline.

Narzędzie zastępuje mechanizm pobierania PDFium tylko w swojej prywatnej pamięci podręcznej Pub. Obsługuje układy archiwów dla Androida, Linuksa, Windows i macOS. iOS zachowuje implementację Core Graphics, a wersja internetowa używa dołączonych zasobów Wasm.
Podczas kompilacji offline Pub używa `--offline --enforce-lockfile`, Gradle rozwiązuje zależności Androida offline, a Cargo działa offline z zablokowanym grafem zależności.
Zmiana plików blokad, konfiguracji kompilacji lub archiwów PDFium wymaga ponownego przygotowania.
Brakujące zależności powodują błąd kompilacji. Aby sprawdzić, czy SDK i inne narzędzia nie wysyłają nieoczekiwanych żądań sieciowych, wyłącz sieć podczas kompilacji, pozostawiając lokalnym procesom dostęp do interfejsu zwrotnego.

Zadania CI dla Androida, Linuksa, Windows, macOS, iOS i wersji internetowej wykonują etapy przygotowania i kompilacji. Android wykorzystuje do kontroli offline kompilację ze starszym formatem pakietu, a zadania komputerowe x86_64 korzystają z kompilacji do analizy rozmiaru. Dla innych platform to samo zadanie ponownie kompiluje projekt przyrostowo w trybie offline. Kontrole Androida, Linuksa i wersji internetowej używają tylko interfejsu zwrotnego. Windows i Apple rozwiązują zależności offline za pomocą przygotowanych pamięci podręcznych narzędzi natywnych.

### Lokalnie skompilowany PDFium

Twórcy pakietów mogą dostarczyć własne archiwa PDFium zamiast pobierać gotowe pliki binarne z projektu źródłowego.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` jest alternatywą dla `--pdfium-dir`. Katalog musi zawierać archiwa tar skompresowane za pomocą gzip dla wybranej platformy.

| Platforma | Nazwy archiwów                       | Biblioteka w każdym archiwum |
| --------- | ------------------------------------ | ---------------------------- |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`           |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`           |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`             |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`        |

Wymagane są tylko wybrane architektury. Każda biblioteka musi być zwykłym plikiem dla odpowiedniego ABI. iOS i wersja internetowa nie potrzebują tych natywnych archiwów. Skompiluj PDFium z gałęzi Chromium wskazanej przez `_pdfiumRelease` w `hook/build.dart` zablokowanej wersji pakietu `pdfium_dart`. Obecnie jest to `chromium/7811`.

W trakcie przygotowania narzędzie sprawdza zawartość archiwów i zapisuje skróty SHA-256.
Skróty wykrywają zmiany między etapami, ale nie potwierdzają pochodzenia dostarczonych plików binarnych. Nadal obowiązują osobne kroki F-Droida do kompilacji PDFium ze źródeł. Narzędzie wymaga tych archiwów już na etapie przygotowania.

Po użyciu narzędzia wykonaj `flutter pub get` w katalogu `app`, aby przywrócić standardową konfigurację zależności programistycznych. Ponownie uruchom polecenie kompilacji narzędzia, aby wybrać jego prywatną pamięć podręczną.

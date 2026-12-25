---
title: "Butterfly selbst kompilieren"
---

1. Installieren Sie Git und die in `app/pubspec.yaml` angegebene Flutter-Version
2. Repository klonen
3. Wechseln Sie in das Verzeichnis `app`.
4. Kompilieren Sie die Anwendung mit Flutter.
   - `flutter build apk`
   - `flutter build appbundle`
   - [Web-App mit OneNote- und Offline-Unterstützung erstellen](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Erstellen Sie danach einen Ordner namens "Payload", kopiere Runner.app hinein und zippe den Payload-Ordner. Benennen Sie anschließend „.zip“ in „.ipa“ um.
5. Die kompilierten Dateien befinden sich im Build-Verzeichnis

## Offline-Builds

Das Paketierungswerkzeug bereitet die Abhängigkeiten online vor. Der anschließende Build verwendet die lokal gespeicherten Abhängigkeiten. Ein einziger Dart-Befehl unterstützt Android, Linux, Windows, macOS, iOS und das Web. Installieren Sie die in `app/pubspec.yaml` angegebene Flutter-Version, [rustup](https://rustup.rs) und die Werkzeuge für Ihre Zielplattform.

| `--platform` | Build-System              | Weitere Voraussetzungen                                                                                 | Ausgabe unter `app/build/`                                                                            |
| ------------ | ------------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows oder macOS | Java und das Android SDK mit akzeptierten Lizenzbedingungen                                             | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                                    |
| `linux`      | Linux                     | Die Linux-Entwicklungsbibliotheken für Flutter, CMake, Ninja, Clang und die Headerdateien für libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                               |
| `windows`    | Windows                   | Die Build-Tools von Visual Studio für Flutter-Desktopanwendungen                                        | `windows/<arch>/<flavor>/runner/Release/`                                                             |
| `macos`      | macOS                     | Xcode und die Projektwerkzeuge zur Verwaltung der Apple-Abhängigkeiten                                  | `macos/Build/Products/Release/butterfly.app`                                                          |
| `ios`        | macOS                     | Xcode und die Projektwerkzeuge zur Verwaltung der Apple-Abhängigkeiten                                  | `ios/iphoneos/Runner.app` (unsigniert)                                             |
| `web`        | Linux, Windows oder macOS | `wasm-pack` 0.15.0 im Suchpfad PATH                                     | `web/`, einschließlich der Wasm-Bibliothek für OneNote und des Service Workers für den Offlinebetrieb |

Führen Sie die folgenden Befehle im Stammverzeichnis des Repositorys aus. Wählen Sie für beide Schritte dieselbe Plattform. Ohne Angabe von `--platform` wird das Betriebssystem des Build-Rechners verwendet.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Verwenden Sie zum Beispiel `--platform linux` für ein Linux-Desktoppaket oder `--platform web` für die Web-App. Mit `--flavor nightly` erstellen Sie die Nightly-Version. Standardmäßig wird die Produktionsversion erstellt. Der Build-Befehl merkt sich die vorbereitete Variante und die Architekturen. Bei Änderungen müssen Sie die Vorbereitung wiederholen.

Auch zusätzliche Optionen im Format `--dart-define=KEY=VALUE` werden gespeichert. Für Berichte zur Größe unterstützt der Build-Befehl außerdem `--analyze-size` und `--code-size-directory`.

Android-Builds enthalten standardmäßig ARMv7, ARM64 und x86_64. Geben Sie für eine kleinere APK-Datei `--target-platform android-arm64` an. Unter Linux und Windows wird standardmäßig die Architektur des Build-Rechners verwendet. Unter Linux können Sie ein passendes Ziel auch ausdrücklich angeben, etwa `--target-platform linux-arm64` auf einem ARM64-Rechner. Windows verwendet die von Flutter gewählte Architektur des Build-Rechners. Für macOS werden Bibliotheken für Intel und Apple Silicon vorbereitet. Für iOS wird ohne Codesignatur für ARM64-Geräte gebaut. Der Web-Build verwendet die für den Parser festgelegte Rust-Toolchain mit dem Ziel `wasm32-unknown-unknown`.

Die Abhängigkeiten werden in `.offline-build/<platform>` gespeichert. Dazu gehören eigene Caches für Pub und Cargo, gegebenenfalls PDFium-Archive sowie der Gradle-Cache für Android.
Mit `--cache-dir /path/to/cache` können Sie für beide Befehle einen anderen Speicherort angeben.
Flutter und native SDK-Komponenten, installierte Rust-Toolchains und die Caches der nativen Build-Werkzeuge verbleiben an ihren ursprünglichen Speicherorten. Belassen Sie diese Komponenten, den vorbereiteten Cache, die ausgecheckten Quellen und die Build-Verzeichnisse der Plattform zwischen den beiden Schritten auf demselben Rechner. Für Apple-Builds benötigen Sie außerdem die vorbereiteten CocoaPods- und Swift-Paketabhängigkeiten. Web-Builds benötigen die vorbereiteten `wasm-pack`-Werkzeuge und deren Cache.
Auch `tools/.dart_tool` und die installierten Pub-Abhängigkeiten des Hilfsprogramms müssen verfügbar bleiben.
Rufen Sie das Skript wie oben gezeigt direkt auf. So verhindern Sie, dass Dart während des Offline-Schritts automatisch Abhängigkeiten auflöst.

Das Hilfsprogramm ersetzt den Download-Hook für PDFium nur in seinem eigenen Pub-Cache. Es unterstützt die Archivstrukturen von Android, Linux, Windows und macOS. iOS verwendet weiterhin die vorhandene Core-Graphics-Implementierung, die Web-App die mitgelieferten Wasm-Dateien.
Beim Offline-Build verwendet Pub `--offline --enforce-lockfile`. Unter Android löst Gradle die Abhängigkeiten offline auf. Cargo arbeitet im Offline-Modus mit festgeschriebenen Abhängigkeiten.
Wenn Sie Lockdateien, die Build-Konfiguration oder PDFium-Archive ändern, müssen Sie die Vorbereitung wiederholen.
Bei fehlenden Abhängigkeiten schlägt der Build fehl. Um unerwartete Netzwerkanfragen der SDKs und anderer Build-Werkzeuge auszuschließen, deaktivieren Sie für den Build das Netzwerk. Lassen Sie Loopback-Verbindungen für die lokalen Build-Prozesse zu.

Die bestehenden CI-Jobs für Android, Linux, Windows, macOS, iOS und das Web führen die Vorbereitungs- und Build-Schritte des Hilfsprogramms aus. Android verwendet für die Offline-Prüfung den Build mit dem älteren Paketformat. Die x86_64-Desktop-Jobs verwenden ihre Builds für die Größenanalyse. Für andere Ziele wird im selben Job ein inkrementeller Offline-Build wiederholt. Bei den Prüfungen für Android, Linux und das Web sind nur Loopback-Verbindungen möglich. Die Windows- und Apple-Builds verwenden die Offline-Abhängigkeitsauflösung des Hilfsprogramms mit den vorbereiteten Caches der nativen Werkzeuge.

### PDFium lokal kompilieren

Wer Pakete erstellt, kann eigene PDFium-Archive bereitstellen, um den Download vorkompilierter Binärdateien zu vermeiden.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

Anstelle von `--pdfium-dir` können Sie `PDFIUM_ARCHIVE_DIR` verwenden. Das Verzeichnis muss die gzip-komprimierten tar-Archive für die ausgewählte Zielplattform enthalten.

| Plattform | Archivnamen                          | Bibliothek im jeweiligen Archiv |
| --------- | ------------------------------------ | ------------------------------- |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`              |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`              |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`                |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`           |

Sie benötigen nur die ausgewählten Architekturen. Jede Bibliothek muss als reguläre Datei für die entsprechende ABI vorliegen. Für iOS und das Web benötigen Sie diese nativen Archive nicht. Kompilieren Sie PDFium aus dem Chromium-Branch, den `_pdfiumRelease` in `hook/build.dart` der festgeschriebenen `pdfium_dart`-Version angibt. Derzeit ist das `chromium/7811`.

Bei der Vorbereitung prüft das Hilfsprogramm den Inhalt der Archive und erfasst SHA-256-Hashwerte.
Mit diesen Hashwerten lassen sich Änderungen zwischen den beiden Schritten erkennen. Sie belegen nicht die Herkunft der bereitgestellten Binärdateien. Für F-Droid gelten weiterhin die separaten Schritte zum Kompilieren von PDFium aus dem Quellcode. Die Archive müssen bei der Vorbereitung bereits vorliegen.

Führen Sie anschließend im Verzeichnis `app` den Befehl `flutter pub get` aus, um die normale Abhängigkeitskonfiguration für die Entwicklung wiederherzustellen. Führen Sie den Build-Befehl des Hilfsprogramms erneut aus, um wieder dessen eigenen Cache zu verwenden.

---
title: "Compilazione"
---

1. Installa Git e la versione di Flutter indicata in `app/pubspec.yaml`
2. Clona il repository
3. Apri la cartella app del repository
4. Usa lo strumento Flutter per compilare l’applicazione
   - `flutter build apk`
   - `flutter build appbundle`
   - [Compilare per il web con supporto per OneNote e uso offline](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Poi crea una cartella chiamata «Payload», copiaci Runner.app e comprimi la cartella in formato ZIP. Quindi cambia l’estensione da «.zip» a «.ipa».
5. I file compilati si trovano nella cartella build

## Compilazione offline

Lo strumento di creazione dei pacchetti separa la preparazione online delle dipendenze dalla compilazione con le dipendenze locali. Un unico comando Dart supporta Android, Linux, Windows, macOS, iOS e il web. Installa la versione di Flutter indicata in `app/pubspec.yaml`, [rustup](https://rustup.rs) e gli strumenti per la piattaforma di destinazione.

| `--platform` | Sistema di compilazione | Requisiti aggiuntivi                                                                            | Risultato in `app/build/`                                                     |
| ------------ | ----------------------- | ----------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| `android`    | Linux, Windows o macOS  | Java e SDK Android con le licenze accettate                                                     | `app/outputs/flutter-apk/app-<flavor>-release.apk`                            |
| `linux`      | Linux                   | Librerie di sviluppo Flutter per Linux, CMake, Ninja, Clang e file di intestazione di libsecret | `linux/<arch>/<flavor>/release/bundle/`                                       |
| `windows`    | Windows                 | Strumenti di compilazione di Visual Studio per le app desktop Flutter                           | `windows/<arch>/<flavor>/runner/Release/`                                     |
| `macos`      | macOS                   | Xcode e gli strumenti del progetto per le dipendenze Apple                                      | `macos/Build/Products/Release/butterfly.app`                                  |
| `ios`        | macOS                   | Xcode e gli strumenti del progetto per le dipendenze Apple                                      | `ios/iphoneos/Runner.app` (senza firma)                    |
| `web`        | Linux, Windows o macOS  | `wasm-pack` 0.15.0 nel PATH                                     | `web/`, con la libreria Wasm di OneNote e il service worker per l’uso offline |

Esegui questi comandi dalla radice del repository scegliendo la stessa piattaforma per entrambi i passaggi. Se ometti `--platform`, viene usato il sistema operativo del computer di compilazione.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Per esempio, usa `--platform linux` per un pacchetto desktop Linux o `--platform web` per l’app web. Usa `--flavor nightly` per la versione notturna. L’impostazione predefinita è la versione di produzione. Il comando di compilazione memorizza la variante e le architetture preparate. Se le modifichi, ripeti la preparazione.

Vengono memorizzate anche le opzioni aggiuntive `--dart-define=KEY=VALUE`. Il comando di compilazione accetta anche `--analyze-size` e `--code-size-directory` per i rapporti sulle dimensioni.

Android include ARMv7, ARM64 e x86_64 per impostazione predefinita. Passa `--target-platform android-arm64` per creare un APK più piccolo. Linux e Windows usano per impostazione predefinita l’architettura del computer di compilazione. Linux accetta anche una destinazione compatibile esplicita, come `--target-platform linux-arm64` su un computer ARM64. Windows usa l’architettura del computer selezionata da Flutter. macOS prepara le librerie per Intel e Apple Silicon. Per iOS la compilazione è destinata ai dispositivi ARM64 senza firma del codice. La compilazione web usa la toolchain Rust fissata dal parser con la destinazione `wasm32-unknown-unknown`.

Le dipendenze sono salvate in `.offline-build/<platform>`, incluse le cache private di Pub e Cargo, gli archivi PDFium quando necessari e la cache Gradle di Android.
Usa `--cache-dir /path/to/cache` in entrambi i comandi per scegliere un’altra posizione.
I componenti Flutter e degli SDK nativi, le toolchain Rust installate e le cache degli strumenti di compilazione nativi restano nelle posizioni originali. Tra i due passaggi, mantienili sullo stesso computer insieme alla cache preparata, alla copia del repository e alle directory di compilazione della piattaforma. Le build Apple richiedono anche le dipendenze preparate dei pacchetti CocoaPods e Swift. Per il web servono gli strumenti `wasm-pack` preparati e la loro cache.
Mantieni disponibili anche `tools/.dart_tool` e le dipendenze Pub installate per lo strumento.
Esegui direttamente lo script come mostrato sopra per evitare che Dart risolva automaticamente le dipendenze nella fase offline.

Lo strumento sostituisce l’hook di download di PDFium solo nella propria cache Pub privata. Supporta i formati di archivio per Android, Linux, Windows e macOS. iOS mantiene l’implementazione Core Graphics esistente e il web usa le risorse Wasm incluse.
Durante la compilazione offline, Pub usa `--offline --enforce-lockfile`, Gradle risolve le dipendenze Android offline e Cargo opera offline con un grafo delle dipendenze bloccato.
Se modifichi i file di blocco, la configurazione di compilazione o gli archivi PDFium, ripeti la preparazione.
Se mancano dipendenze, la compilazione non riesce. Per verificare che gli SDK e gli altri strumenti non effettuino richieste di rete impreviste, esegui la compilazione con la rete disattivata, consentendo il loopback ai processi di compilazione locali.

I processi di integrazione continua per Android, Linux, Windows, macOS, iOS e web eseguono le fasi di preparazione e compilazione dello strumento. Android riutilizza la build con il formato di pacchetto precedente per il controllo offline. I processi desktop x86_64 riutilizzano le build di analisi delle dimensioni. Le altre destinazioni eseguono una ricompilazione incrementale offline nello stesso processo. I controlli su Android, Linux e web consentono solo connessioni di loopback. Su Windows e Apple lo strumento risolve le dipendenze offline con le cache preparate degli strumenti nativi.

### PDFium compilato localmente

Chi crea i pacchetti può fornire i propri archivi PDFium senza scaricare i binari del progetto originale.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` è un’alternativa a `--pdfium-dir`. La directory deve contenere gli archivi tar compressi con gzip per la destinazione scelta.

| Piattaforma | Nomi degli archivi                   | Libreria in ciascun archivio |
| ----------- | ------------------------------------ | ---------------------------- |
| Android     | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`           |
| Linux       | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`           |
| Windows     | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`             |
| macOS       | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`        |

Servono solo le architetture selezionate. Ogni libreria deve essere un file regolare per l’ABI corrispondente. iOS e il web non richiedono questi archivi nativi. Compila PDFium dal ramo Chromium indicato da `_pdfiumRelease` in `hook/build.dart` della versione bloccata di `pdfium_dart`. Attualmente è `chromium/7811`.

Lo strumento controlla il contenuto degli archivi e registra gli hash SHA-256 durante la preparazione.
Questi hash rilevano le modifiche tra le due fasi. Non attestano la provenienza dei binari forniti. Restano validi i passaggi separati di F-Droid per compilare PDFium dai sorgenti. Lo strumento richiede che gli archivi esistano già durante la preparazione.

Dopo aver usato lo strumento, esegui `flutter pub get` in `app` per ripristinare la configurazione abituale delle dipendenze di sviluppo. Per selezionare la cache privata, esegui nuovamente il comando di compilazione dello strumento.

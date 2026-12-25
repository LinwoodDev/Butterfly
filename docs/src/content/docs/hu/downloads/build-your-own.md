---
title: "Saját verzió készítése"
---

1. Telepítse a Gitet és a Flutter `app/pubspec.yaml` fájlban megadott verzióját
2. A tároló klónozása
3. Lépjen az alkalmazás könyvtárába
4. Fordítsa le az alkalmazást a Flutter eszközével
   - `flutter build apk`
   - `flutter build appbundle`
   - [Webes verzió összeállítása OneNote-támogatással és offline működéssel](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   ezután hozzon létre egy „Payload” nevű mappát, másolja bele a Runner.app fájlt, és tömörítse a Payload mappát ZIP-formátumba. Ezután módosítsa a „.zip” kiterjesztést „.ipa” kiterjesztésre.
5. A lefordított fájlok a build könyvtárban találhatók

## Offline fordítás

A csomagolási segédeszköz különválasztja a függőségek online előkészítését és a
helyi függőségekkel való összeállítást. Az Android, a Linux, a Windows, a macOS, az iOS és a webes verzió összeállításához is
ugyanazt a Dart-parancsot használhatja. Telepítse a Flutter `app/pubspec.yaml` fájlban megadott verzióját és a
[rustup](https://rustup.rs) eszközt, valamint a célplatformhoz szükséges eszközöket:

| `--platform` | Az összeállítást végző rendszer | További előfeltételek                                                                     | Kimenet az `app/build/` könyvtárban                                                            |
| ------------ | ------------------------------- | ----------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows vagy macOS       | Java és Android SDK elfogadott licencekkel                                                | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                             |
| `linux`      | Linux                           | A Flutter linuxos fejlesztői könyvtárai, CMake, Ninja, Clang és a libsecret fejlécfájljai | `linux/<arch>/<flavor>/release/bundle/`                                                        |
| `windows`    | Windows                         | A Visual Studio asztali Flutter-alkalmazások összeállítására szolgáló eszközei            | `windows/<arch>/<flavor>/runner/Release/`                                                      |
| `macos`      | macOS                           | Xcode és a projekt Apple-függőségeit kezelő eszközök                                      | `macos/Build/Products/Release/butterfly.app`                                                   |
| `ios`        | macOS                           | Xcode és a projekt Apple-függőségeit kezelő eszközök                                      | `ios/iphoneos/Runner.app` (aláírás nélkül)                                  |
| `web`        | Linux, Windows vagy macOS       | A `wasm-pack` 0.15.0 verziója elérhető a PATH útvonalon   | `web/`, benne a OneNote Wasm-könyvtárával és az offline működéshez szükséges service workerrel |

A tároló gyökérkönyvtárából futtassa ezeket a parancsokat, mindkét
lépéshez ugyanazt a platformot választva. Ha elhagyja a `--platform` kapcsolót, az alapértelmezés a gazdagép operációs rendszere:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Linuxos asztali csomaghoz például a `--platform linux`, a webalkalmazáshoz
a `--platform web` kapcsolót használja. Az éjszakai verzióhoz használja a `--flavor nightly` kapcsolót. Alapértelmezés szerint az éles
változat készül el. Az összeállítási parancs megjegyzi az előkészített változatot és architektúrákat.
Módosításukkor meg kell ismételni az előkészítést.

A további `--dart-define=KEY=VALUE` beállításokat is megjegyzi. Az összeállítási parancs
méretjelentésekhez az `--analyze-size` és a `--code-size-directory` kapcsolót is elfogadja.

Az Android alapértelmezés szerint tartalmazza az ARMv7, ARM64 és x86_64 architektúrákat. Kisebb APK előkészítéséhez adja meg a
`--target-platform android-arm64` kapcsolót. Linuxon és Windowson
a gazdagép architektúrája az alapértelmezett. Linuxon külön is megadhat egyező célarchitektúrát,
például ARM64-es gazdagépen a `--target-platform linux-arm64` kapcsolóval. A Windows a Flutter által kiválasztott
gazdagép-architektúrát használja. A macOS Intel- és Apple Silicon-könyvtárakat is
előkészít, az iOS-verzió pedig ARM64-eszközökre készül kódaláírás nélkül. A webes összeállítás
az elemzőhöz rögzített Rust-eszközkészletet használja a `wasm32-unknown-unknown` célplatformmal.

A függőségek az `.offline-build/<platform>` könyvtárba kerülnek, beleértve a saját Pub-gyorsítótárat,
a Cargo gyorsítótárát, szükség esetén a PDFium-archívumokat és az Android Gradle-gyorsítótárát.
Másik hely megadásához mindkét parancsnál használja a `--cache-dir /path/to/cache` kapcsolót.
A Flutter és a natív SDK összetevői, a telepített Rust-eszközkészletek és a natív összeállító
eszközök gyorsítótárai a telepítési helyükön maradnak. A két lépés között tartsa ugyanazon a gépen ezeket, az előkészített gyorsítótárat,
a forráskód helyi példányát és a platformok összeállítási
könyvtárait. Az Apple-platformokhoz az előkészített CocoaPods- és Swift-csomagfüggőségekre is szükség van,
a webes verzióhoz pedig az előkészített `wasm-pack` eszközökre és gyorsítótárukra.
Az `tools/.dart_tool` könyvtár és a segédeszköz telepített Pub-függőségei is maradjanak elérhetők.
A szkriptet a fentiek szerint közvetlenül hívja meg, hogy a Dart az offline lépésben ne oldja fel
automatikusan a függőségeket.

A segédeszköz csak a saját Pub-gyorsítótárában cseréli le a PDFium letöltési rutinját. Támogatja
az Android, Linux, Windows és macOS archívumszerkezetét. Az iOS megtartja a
meglévő Core Graphics-megvalósítást, a webes verzió a csomagolt Wasm-erőforrásait használja.
Offline összeállításkor a Pub az `--offline --enforce-lockfile` kapcsolókat használja, az Android Gradle-je
offline oldja fel a függőségeket, a Cargo pedig offline módban, rögzített
függőségi gráffal működik.
A verziórögzítő fájlok, az összeállítási beállítások vagy a PDFium-archívumok módosításakor ismételje meg az előkészítést.
Hiányzó függőségek esetén az összeállítás sikertelen. Ha ellenőrizni szeretné, hogy az SDK-k és más összeállító
eszközök sem küldenek váratlan hálózati kéréseket, tiltsa le a hálózatot az összeállítás
idejére, de engedélyezze a helyi folyamatoknak a visszacsatolási felület használatát.

A meglévő Android-, Linux-, Windows-, macOS-, iOS- és webes CI-feladatok futtatják a segédeszköz
előkészítési és összeállítási lépéseit. Az Android az offline ellenőrzéshez a régi csomagolási móddal készült összeállítást használja újra,
az x86_64 asztali feladatok pedig a méretelemzéshez készült összeállításokat. A többi célplatformon
ugyanazon a feladaton belül növekményes offline újraépítés történik. Az Android-, Linux- és webes
ellenőrzések csak a visszacsatolási felületet használhatják. A Windows- és Apple-összeállítások a segédeszköz
offline függőségfeloldását és az előkészített natív gyorsítótárakat használják.

### Helyben fordított PDFium

A csomagok készítői saját PDFium-archívumokat is megadhatnak az eredeti binárisok
letöltése helyett:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

A `PDFIUM_ARCHIVE_DIR` a `--pdfium-dir` alternatívája. A könyvtárnak a kiválasztott célplatformhoz tartozó,
gzip-pel tömörített tar-archívumokat kell tartalmaznia:

| Célplatform | Archívumnevek                        | Az egyes archívumokban található programkönyvtár |
| ----------- | ------------------------------------ | ------------------------------------------------ |
| Android     | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`                               |
| Linux       | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`                               |
| Windows     | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`                                 |
| macOS       | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`                            |

Csak a kiválasztott architektúrákra van szükség. Minden programkönyvtárnak az adott ABI-nak
megfelelő normál fájlnak kell lennie. Az iOS-hez és a webes verzióhoz nincs szükség ezekre a natív archívumokra. A PDFiumot
a rögzített verziójú `pdfium_dart` csomag `hook/build.dart` fájljában az `_pdfiumRelease` által megadott
Chromium-ágból fordítsa le. Ez jelenleg a `chromium/7811`.

Előkészítéskor a segédeszköz ellenőrzi az archívumok tartalmát, és rögzíti az SHA-256-kivonatokat.
Ezek a kivonatok a két lépés közötti változásokat jelzik, a megadott bináris fájlok
eredetét nem igazolják. A PDFium forrásból való fordítására szolgáló külön
F-Droid-lépések továbbra is érvényesek. A segédeszköz az előkészítéskor már meglévő archívumokra számít.

A segédeszköz használata után az `flutter pub get` parancsot a `app` könyvtárban futtatva visszaállíthatja a szokásos
fejlesztői függőségbeállításokat. A saját gyorsítótár kiválasztásához futtassa újra
a segédeszköz összeállítási parancsát.

---
title: "Vytvořte si vlastní"
---

1. Nainstalujte Git a verzi Flutteru uvedenou v `app/pubspec.yaml`.
2. Klonovat repozitář
3. Přejít do adresáře aplikace
4. Aplikaci zkompilujte pomocí nástroje Flutter
   - `flutter build apk`
   - `flutter build appbundle`
   - [Sestavení webové aplikace s podporou OneNotu a práce offline](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Poté vytvořte složku „Payload“, zkopírujte do ní Runner.app a složku Payload zabalte do archivu ZIP. Pak změňte příponu „.zip“ na „.ipa“.
5. Kompilované soubory jsou v adresáři sestavení

## Sestavení bez připojení

Pomocný nástroj pro balení odděluje online přípravu závislostí od sestavení s místními závislostmi. Jediným příkazem v Dartu můžete sestavit verze pro Android, Linux, Windows, macOS, iOS i web. Nainstalujte verzi Flutteru uvedenou v `app/pubspec.yaml`, [rustup](https://rustup.rs) a nástroje pro cílovou platformu.

| `--platform` | Systém pro sestavení      | Další požadavky                                                                          | Výstup v adresáři `app/build/`                                              |
| ------------ | ------------------------- | ---------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| `android`    | Linux, Windows nebo macOS | Java a Android SDK s přijatými licenčními podmínkami                                     | `app/outputs/flutter-apk/app-<flavor>-release.apk`                          |
| `linux`      | Linux                     | Vývojové knihovny Flutteru pro Linux, CMake, Ninja, Clang a hlavičkové soubory libsecret | `linux/<arch>/<flavor>/release/bundle/`                                     |
| `windows`    | Windows                   | Nástroje Visual Studia pro sestavení desktopových aplikací ve Flutteru                   | `windows/<arch>/<flavor>/runner/Release/`                                   |
| `macos`      | macOS                     | Xcode a nástroje projektu pro správu závislostí na platformách Apple                     | `macos/Build/Products/Release/butterfly.app`                                |
| `ios`        | macOS                     | Xcode a nástroje projektu pro správu závislostí na platformách Apple                     | `ios/iphoneos/Runner.app` (bez podpisu)                  |
| `web`        | Linux, Windows nebo macOS | `wasm-pack` 0.15.0 dostupný přes PATH                    | `web/` včetně knihovny OneNote pro Wasm a service workeru pro práci offline |

Spusťte tyto příkazy z kořenového adresáře repozitáře. V obou krocích zvolte stejnou platformu. Pokud parametr `--platform` vynecháte, použije se operační systém hostitele.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Například pro desktopový balíček pro Linux použijte `--platform linux` a pro webovou aplikaci `--platform web`. Pro noční sestavení použijte `--flavor nightly`. Výchozí je produkční verze. Příkaz pro sestavení si pamatuje připravenou variantu a architektury. Pokud je změníte, musíte přípravu zopakovat.

Uloží se také další volby `--dart-define=KEY=VALUE`. Příkaz pro sestavení přijímá i volby `--analyze-size` a `--code-size-directory` pro přehledy velikosti.

Sestavení pro Android ve výchozím nastavení zahrnuje ARMv7, ARM64 a x86_64. Pro menší APK zadejte `--target-platform android-arm64`. Linux a Windows ve výchozím nastavení používají architekturu hostitele. V Linuxu můžete také výslovně zadat odpovídající cíl, například `--target-platform linux-arm64` na hostiteli ARM64. Windows používá architekturu hostitele vybranou Flutterem. Pro macOS se připraví knihovny pro Intel i Apple Silicon. Sestavení pro iOS cílí na zařízení ARM64 bez podepisování kódu. Webové sestavení používá sadu nástrojů Rustu ve verzi určené analyzátorem a cíl `wasm32-unknown-unknown`.

Závislosti se ukládají do `.offline-build/<platform>`. Patří sem vlastní mezipaměť Pubu, mezipaměť Carga, případné archivy PDFium a mezipaměť Gradlu pro Android.
Jiné umístění zvolíte přidáním `--cache-dir /path/to/cache` k oběma příkazům.
Součásti Flutteru a nativních SDK, nainstalované sady nástrojů Rustu a mezipaměti nativních sestavovacích nástrojů zůstávají na původních místech. Mezi oběma kroky ponechte tyto součásti, připravenou mezipaměť, pracovní kopii repozitáře a adresáře sestavení pro dané platformy na stejném počítači. Sestavení pro Apple potřebují i připravené závislosti CocoaPods a balíčků Swift. Webová sestavení vyžadují připravené nástroje `wasm-pack` a jejich mezipaměť.
Ponechte také `tools/.dart_tool` a nainstalované závislosti pomocného nástroje z Pubu.
Spusťte skript přímo podle ukázky výše, aby Dart v offline kroku automaticky neřešil závislosti.

Pomocný nástroj nahrazuje skript pro stažení PDFium pouze ve své vlastní mezipaměti Pubu. Podporuje struktury archivů pro Android, Linux, Windows a macOS. iOS nadále používá stávající implementaci Core Graphics a web přibalené soubory Wasm.
Při offline sestavení používá Pub `--offline --enforce-lockfile`, Gradle pro Android řeší závislosti offline a Cargo pracuje offline s uzamčeným grafem závislostí.
Po změně souborů zámků, konfigurace sestavení nebo archivů PDFium musíte přípravu zopakovat.
Pokud některá závislost chybí, sestavení selže. Chcete-li ověřit, že ani SDK a další nástroje neposílají nečekané síťové požadavky, spusťte sestavení s vypnutou sítí. Místním procesům sestavení povolte komunikaci přes rozhraní zpětné smyčky.

Stávající úlohy CI pro Android, Linux, Windows, macOS, iOS a web spouštějí přípravu i sestavení pomocí tohoto nástroje. Android při offline kontrole znovu využívá sestavení se starším způsobem balení. Desktopové úlohy pro x86_64 využívají sestavení pro analýzu velikosti. Ostatní cíle ve stejné úloze zopakují sestavení přírůstkově a offline. Kontroly pro Android, Linux a web povolují jen komunikaci přes zpětnou smyčku. U Windows a platforem Apple nástroj řeší závislosti offline pomocí připravených mezipamětí nativních nástrojů.

### Místně sestavené PDFium

Tvůrci balíčků mohou dodat vlastní archivy PDFium namísto stahování binárních souborů z původního projektu.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` lze použít místo `--pdfium-dir`. Adresář musí obsahovat archivy tar pro vybraný cíl komprimované pomocí gzip.

| Platforma | Názvy archivů                        | Knihovna v každém archivu |
| --------- | ------------------------------------ | ------------------------- |
| Android   | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`        |
| Linux     | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`        |
| Windows   | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`          |
| macOS     | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`     |

Stačí pouze vybrané architektury. Každá knihovna musí být běžným souborem pro odpovídající ABI. iOS a web tyto nativní archivy nepotřebují. Sestavte PDFium z větve Chromia určené hodnotou `_pdfiumRelease` v uzamčené verzi balíčku `pdfium_dart` v souboru `hook/build.dart`. Aktuálně jde o `chromium/7811`.

Během přípravy nástroj zkontroluje obsah archivů a zaznamená jejich hashe SHA-256.
Tyto hashe odhalí změny mezi oběma kroky, ale nedokládají původ dodaných binárních souborů. Pro F-Droid je stále nutné samostatně sestavit PDFium ze zdrojového kódu. Nástroj očekává, že tyto archivy budou při přípravě již k dispozici.

Po použití pomocného nástroje obnovíte běžnou konfiguraci závislostí pro vývoj spuštěním `flutter pub get` v adresáři `app`. Chcete-li vybrat vlastní mezipaměť nástroje, spusťte znovu jeho příkaz pro sestavení.

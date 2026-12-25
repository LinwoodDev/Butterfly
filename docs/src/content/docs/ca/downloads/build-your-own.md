---
title: "Compilació pròpia"
---

1. Instal·la Git i la versió de Flutter indicada a `app/pubspec.yaml`
2. Cloneu el repositori
3. Aneu al directori de l’aplicació
4. Fes servir l’eina de Flutter per compilar l’aplicació
   - `flutter build apk`
   - `flutter build appbundle`
   - [Compilació per al web amb OneNote i funcionament sense connexió](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   després, crea una carpeta anomenada «Payload», copia-hi Runner.app i comprimeix la carpeta Payload en format ZIP. A continuació, canvia l’extensió «.zip» per «.ipa».
5. Els fitxers compilats són al directori de compilació

## Compilació sense connexió

L’eina d’empaquetament separa la preparació de dependències en línia de la compilació amb
dependències locals. Amb una sola ordre de Dart permet compilar per a l’Android, el Linux, el Windows, el macOS, l’iOS i
el web. Instal·la la versió de Flutter indicada a `app/pubspec.yaml` i
[rustup](https://rustup.rs), a més de les eines per a la plataforma de destinació:

| `--platform` | Sistema de compilació  | Requisits addicionals                                                                                            | Sortida dins de `app/build/`                                                                       |
| ------------ | ---------------------- | ---------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows o macOS | Java i l’SDK d’Android amb les llicències acceptades                                                             | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                                 |
| `linux`      | Linux                  | Biblioteques de desenvolupament de Flutter per al Linux, CMake, Ninja, Clang i fitxers de capçalera de libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                            |
| `windows`    | Windows                | Eines de compilació de Visual Studio per a aplicacions d’escriptori de Flutter                                   | `windows/<arch>/<flavor>/runner/Release/`                                                          |
| `macos`      | macOS                  | Xcode i les eines del projecte per gestionar dependències d’Apple                                                | `macos/Build/Products/Release/butterfly.app`                                                       |
| `ios`        | macOS                  | Xcode i les eines del projecte per gestionar dependències d’Apple                                                | `ios/iphoneos/Runner.app` (sense signar)                                        |
| `web`        | Linux, Windows o macOS | `wasm-pack` 0.15.0 al PATH                                                       | `web/`, amb la biblioteca Wasm del OneNote i el treballador de servei per funcionar sense connexió |

Executa aquestes ordres des de l’arrel del repositori i tria la mateixa plataforma per a tots dos
passos. Si omets `--platform`, es fa servir el sistema operatiu de l’equip de compilació:

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Per exemple, fes servir `--platform linux` per a un paquet d’escriptori del Linux o `--platform web`
per a l’aplicació web. Fes servir `--flavor nightly` per a la versió nocturna. Per defecte, es compila la versió
de producció. L’ordre de compilació recorda la variant i les arquitectures preparades.
Si les canvies, hauràs de repetir la preparació.

També es recorden les opcions addicionals de `--dart-define=KEY=VALUE`. L’ordre de compilació
també admet `--analyze-size` i `--code-size-directory` per generar informes de mida.

Per defecte, l’Android inclou ARMv7, ARM64 i x86_64. Passa
`--target-platform android-arm64` per preparar un APK més petit. El Linux i el Windows
fan servir per defecte l’arquitectura de l’equip de compilació. El Linux també permet indicar explícitament una destinació compatible,
com ara `--target-platform linux-arm64` en un equip ARM64. El Windows fa servir l’arquitectura de l’equip
que selecciona Flutter. El macOS prepara biblioteques per a Intel i Apple Silicon,
i l’iOS compila per a dispositius ARM64 sense signar el codi. La compilació web
fa servir la cadena d’eines de Rust fixada per l’analitzador amb la destinació `wasm32-unknown-unknown`.

Les dependències es desen a `.offline-build/<platform>`, incloses una memòria cau privada de Pub,
la memòria cau de Cargo, els arxius de PDFium quan calen i la memòria cau de Gradle de l’Android.
Fes servir `--cache-dir /path/to/cache` en totes dues ordres per triar una altra ubicació.
Els components de Flutter i dels SDK natius, les cadenes d’eines de Rust instal·lades i les memòries cau de les eines natives
de compilació es mantenen a les ubicacions d’instal·lació. Conserva aquests elements, la memòria cau preparada,
la còpia de treball i els directoris de compilació de les plataformes al mateix equip entre tots dos
passos. Les compilacions per a Apple també necessiten les dependències de CocoaPods o de paquets Swift ja preparades.
Les del web necessiten les eines `wasm-pack` preparades i la seva memòria cau.
Mantén disponibles també `tools/.dart_tool` i les dependències de Pub instal·lades per a l’eina.
Executa l’script directament com s’indica més amunt perquè Dart no resolgui les dependències
automàticament durant el pas sense connexió.

L’eina només substitueix el mecanisme de baixada de PDFium a la seva memòria cau privada de Pub. Admet
els formats d’arxiu de l’Android, el Linux, el Windows i el macOS. L’iOS conserva
la implementació actual de Core Graphics i el web fa servir els recursos Wasm empaquetats.
Durant la compilació sense connexió, Pub fa servir `--offline --enforce-lockfile`, el Gradle de l’Android
resol les dependències sense connexió i Cargo treballa sense connexió amb un graf
de dependències fixat.
Si canvien els fitxers de bloqueig, la configuració de compilació o els arxius de PDFium, cal repetir la preparació.
Si falta cap dependència, la compilació falla. Per comprovar que els SDK i les altres eines de
compilació tampoc no facin peticions de xarxa inesperades, compila amb la xarxa
desactivada i permet només les connexions de bucle local per als processos de compilació locals.

Les tasques d’integració contínua per a l’Android, el Linux, el Windows, el macOS, l’iOS i el web executen els passos
de preparació i compilació de l’eina. L’Android reutilitza la compilació amb empaquetament antic per a la comprovació
sense connexió i les tasques d’escriptori x86_64 reutilitzen les compilacions d’anàlisi de mida. La resta de destinacions
tornen a compilar de manera incremental i sense connexió dins la mateixa tasca. Les comprovacions de l’Android, el Linux i el web
només permeten connexions de bucle local. Les compilacions del Windows i d’Apple resolen les dependències
sense connexió mitjançant l’eina i les memòries cau preparades de les eines natives.

### PDFium compilat localment

Qui prepara els paquets pot proporcionar arxius propis de PDFium en lloc de baixar els binaris
del projecte original:

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

Pots fer servir `PDFIUM_ARCHIVE_DIR` com a alternativa a `--pdfium-dir`. El directori ha de contenir
els arxius tar comprimits amb gzip de la destinació seleccionada:

| Plataforma | Noms dels arxius                     | Biblioteca dins de cada arxiu |
| ---------- | ------------------------------------ | ----------------------------- |
| Android    | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`            |
| Linux      | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`            |
| Windows    | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`              |
| macOS      | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`         |

Només calen les arquitectures seleccionades. Cada biblioteca ha de ser un fitxer normal
per a l’ABI corresponent. L’iOS i el web no necessiten aquests arxius natius. Compila
PDFium a partir de la branca de Chromium que indica `_pdfiumRelease` al paquet
`pdfium_dart` de versió fixada, dins de `hook/build.dart`. Actualment és `chromium/7811`.

Durant la preparació, l’eina comprova el contingut dels arxius i en registra els resums SHA-256.
Aquests resums permeten detectar canvis entre els dos passos, però no acrediten la
procedència dels binaris proporcionats. Els passos específics d’F-Droid per compilar PDFium a partir del codi
font continuen sent aplicables. L’eina espera trobar aquests arxius durant la preparació.

Després de fer servir l’eina, executa `flutter pub get` a `app` per restaurar la configuració
habitual de les dependències de desenvolupament. Torna a executar l’ordre de compilació de l’eina per
seleccionar-ne la memòria cau privada.

---
title: "Compilar Butterfly"
---

1. Instala Git y la versión de Flutter indicada en `app/pubspec.yaml`
2. Clona el repositorio
3. Abre la carpeta app del repositorio
4. Usa la herramienta Flutter para compilar la aplicación
   - `flutter build apk`
   - `flutter build appbundle`
   - [Compilar para la web con compatibilidad con OneNote y el modo sin conexión](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Después, crea una carpeta llamada «Payload», copia Runner.app en ella y comprime la carpeta en formato ZIP. Después, cambia la extensión «.zip» por «.ipa».
5. Los archivos compilados están en la carpeta build

## Compilación sin conexión

La herramienta de empaquetado separa la preparación de dependencias en línea de la compilación con dependencias locales. Un solo comando de Dart sirve para Android, Linux, Windows, macOS, iOS y la web. Instala la versión de Flutter indicada en `app/pubspec.yaml`, [rustup](https://rustup.rs) y las herramientas de la plataforma de destino.

| `--platform` | Equipo de compilación  | Requisitos adicionales                                                                        | Salida en `app/build/`                                                                  |
| ------------ | ---------------------- | --------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows o macOS | Java y el SDK de Android con las licencias aceptadas                                          | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                      |
| `linux`      | Linux                  | Bibliotecas de desarrollo de Flutter para Linux, CMake, Ninja, Clang y cabeceras de libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                 |
| `windows`    | Windows                | Herramientas de compilación de Visual Studio para aplicaciones de escritorio de Flutter       | `windows/<arch>/<flavor>/runner/Release/`                                               |
| `macos`      | macOS                  | Xcode y las herramientas del proyecto para las dependencias de Apple                          | `macos/Build/Products/Release/butterfly.app`                                            |
| `ios`        | macOS                  | Xcode y las herramientas del proyecto para las dependencias de Apple                          | `ios/iphoneos/Runner.app` (sin firmar)                               |
| `web`        | Linux, Windows o macOS | `wasm-pack` 0.15.0 en PATH                                    | `web/`, con la biblioteca Wasm de OneNote y el service worker para el modo sin conexión |

Ejecuta estos comandos desde la raíz del repositorio con la misma plataforma para ambos pasos. Si omites `--platform`, se usa el sistema operativo del equipo de compilación.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Por ejemplo, usa `--platform linux` para un paquete de escritorio de Linux o `--platform web` para la aplicación web. Usa `--flavor nightly` para la versión nocturna. Por defecto se genera la versión de producción. El comando de compilación recuerda la variante y las arquitecturas preparadas. Si las cambias, repite la preparación.

También se guardan las opciones adicionales `--dart-define=KEY=VALUE`. El comando de compilación también admite `--analyze-size` y `--code-size-directory` para generar informes de tamaño.

Android incluye ARMv7, ARM64 y x86_64 de forma predeterminada. Usa `--target-platform android-arm64` para generar un APK más pequeño. Linux y Windows usan por defecto la arquitectura del equipo de compilación. Linux también admite un destino compatible explícito, como `--target-platform linux-arm64` en un equipo ARM64. Windows usa la arquitectura del equipo seleccionada por Flutter. macOS prepara bibliotecas para Intel y Apple Silicon. En iOS se compila para dispositivos ARM64 sin firmar el código. La compilación web usa la cadena de herramientas de Rust fijada por el analizador con el destino `wasm32-unknown-unknown`.

Las dependencias se guardan en `.offline-build/<platform>`, incluidas las cachés privadas de Pub y Cargo, los archivos de PDFium cuando corresponda y la caché de Gradle de Android.
Usa `--cache-dir /path/to/cache` en ambos comandos para elegir otra ubicación.
Los componentes de Flutter y los SDK nativos, las cadenas de herramientas de Rust y las cachés de las herramientas de compilación nativas permanecen en sus ubicaciones originales. Entre ambos pasos, mantenlos en el mismo equipo junto con la caché preparada, la copia del repositorio y los directorios de compilación de la plataforma. Las compilaciones de Apple también necesitan las dependencias preparadas de CocoaPods y Swift. Las de la web requieren las herramientas `wasm-pack` preparadas y su caché.
Mantén disponibles también `tools/.dart_tool` y las dependencias de Pub instaladas para la herramienta.
Ejecuta el script directamente como se indica arriba para que Dart no resuelva automáticamente las dependencias durante el paso sin conexión.

La herramienta solo sustituye el hook de descarga de PDFium en su caché privada de Pub. Admite las estructuras de archivos de Android, Linux, Windows y macOS. iOS conserva su implementación de Core Graphics y la web usa los recursos Wasm incluidos.
Durante la compilación sin conexión, Pub usa `--offline --enforce-lockfile`, Gradle resuelve las dependencias de Android sin conexión y Cargo trabaja sin conexión con un grafo de dependencias bloqueado.
Si cambias los archivos de bloqueo, la configuración de compilación o los archivos de PDFium, repite la preparación.
La compilación falla si faltan dependencias. Para comprobar que los SDK y otras herramientas de compilación no hagan solicitudes de red inesperadas, desactiva la red y permite las conexiones de bucle local para los procesos de compilación.

Las tareas de integración continua de Android, Linux, Windows, macOS, iOS y la web ejecutan los pasos de preparación y compilación de la herramienta. Android reutiliza la compilación con empaquetado antiguo para la comprobación sin conexión. Las tareas de escritorio x86_64 reutilizan sus compilaciones de análisis de tamaño. Los demás destinos ejecutan una recompilación incremental sin conexión en la misma tarea. Las comprobaciones de Android, Linux y la web solo admiten conexiones de bucle local. En Windows y Apple, la herramienta resuelve las dependencias sin conexión con las cachés preparadas de las herramientas nativas.

### PDFium compilado localmente

Quienes preparan los paquetes pueden proporcionar sus propios archivos de PDFium en lugar de descargar los binarios del proyecto original.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` es una alternativa a `--pdfium-dir`. El directorio debe contener los archivos tar comprimidos con gzip del destino seleccionado.

| Plataforma | Nombres de los archivos              | Biblioteca de cada archivo |
| ---------- | ------------------------------------ | -------------------------- |
| Android    | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`         |
| Linux      | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`         |
| Windows    | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`           |
| macOS      | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`      |

Solo se requieren las arquitecturas seleccionadas. Cada biblioteca debe ser un archivo normal para la ABI correspondiente. iOS y la web no necesitan estos archivos nativos. Compila PDFium desde la rama de Chromium indicada por `_pdfiumRelease` en `hook/build.dart` de la versión bloqueada de `pdfium_dart`. Actualmente es `chromium/7811`.

La herramienta comprueba el contenido de los archivos y registra los hashes SHA-256 durante la preparación.
Estos hashes detectan cambios entre los dos pasos. No acreditan la procedencia de los binarios proporcionados. Siguen siendo necesarios los pasos específicos de F-Droid para compilar PDFium desde el código fuente. La herramienta necesita estos archivos durante la preparación.

Después de usar la herramienta, ejecuta `flutter pub get` en `app` para restaurar la configuración habitual de dependencias de desarrollo. Para seleccionar la caché privada, vuelve a ejecutar el comando de compilación de la herramienta.

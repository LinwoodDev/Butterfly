---
title: "Construisez la vôtre"
---

1. Installez Git et la version de Flutter indiquée dans `app/pubspec.yaml`
2. Cloner le dépôt
3. Naviguer vers le répertoire de l'application
4. Compilez l’application avec Flutter
   - `flutter build apk`
   - `flutter build appbundle`
   - [Compiler pour le Web avec prise en charge de OneNote et du mode hors ligne](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Créez ensuite un dossier « Payload », copiez-y Runner.app et compressez le dossier au format ZIP. Remplacez ensuite l’extension « .zip » par « .ipa ».
5. Les fichiers compilés sont dans le répertoire de compilation

## Compilation hors ligne

L’outil de création de paquets sépare la préparation en ligne des dépendances de la compilation avec les dépendances locales. Une seule commande Dart prend en charge Android, Linux, Windows, macOS, iOS et le Web. Installez la version de Flutter indiquée dans `app/pubspec.yaml`, [rustup](https://rustup.rs) et les outils nécessaires à votre plateforme cible.

| `--platform` | Hôte de compilation     | Autres prérequis                                                                                        | Résultat dans `app/build/`                                                                |
| ------------ | ----------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| `android`    | Linux, Windows ou macOS | Java et le SDK Android avec les licences acceptées                                                      | `app/outputs/flutter-apk/app-<flavor>-release.apk`                                        |
| `linux`      | Linux                   | Bibliothèques de développement Linux de Flutter, CMake, Ninja, Clang et fichiers d’en-tête de libsecret | `linux/<arch>/<flavor>/release/bundle/`                                                   |
| `windows`    | Windows                 | Outils de compilation de Visual Studio pour les applications de bureau Flutter                          | `windows/<arch>/<flavor>/runner/Release/`                                                 |
| `macos`      | macOS                   | Xcode et les outils du projet pour les dépendances Apple                                                | `macos/Build/Products/Release/butterfly.app`                                              |
| `ios`        | macOS                   | Xcode et les outils du projet pour les dépendances Apple                                                | `ios/iphoneos/Runner.app` (non signé)                                  |
| `web`        | Linux, Windows ou macOS | `wasm-pack` 0.15.0 dans le PATH                                         | `web/`, avec la bibliothèque Wasm de OneNote et le service worker pour le mode hors ligne |

Exécutez ces commandes à la racine du dépôt en choisissant la même plateforme pour les deux étapes. Sans `--platform`, le système d’exploitation de l’hôte est utilisé par défaut.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Par exemple, utilisez `--platform linux` pour un paquet de bureau Linux ou `--platform web` pour l’application web. Pour la version nocturne, utilisez `--flavor nightly`. La version de production est utilisée par défaut. La commande de compilation mémorise la variante et les architectures préparées. Pour les modifier, relancez la préparation.

Les options `--dart-define=KEY=VALUE` supplémentaires sont également mémorisées. La commande de compilation accepte aussi `--analyze-size` et `--code-size-directory` pour les rapports de taille.

Android inclut par défaut ARMv7, ARM64 et x86_64. Passez `--target-platform android-arm64` pour préparer un APK plus petit. Linux et Windows utilisent par défaut l’architecture de l’hôte. Sous Linux, vous pouvez aussi préciser une cible compatible, par exemple `--target-platform linux-arm64` sur un hôte ARM64. Windows utilise l’architecture de l’hôte choisie par Flutter. macOS prépare les bibliothèques Intel et Apple Silicon. La compilation iOS cible les appareils ARM64 sans signature de code. La compilation web utilise la chaîne d’outils Rust fixée par l’analyseur avec la cible `wasm32-unknown-unknown`.

Les dépendances sont stockées dans `.offline-build/<platform>`, y compris les caches privés de Pub et de Cargo, les archives PDFium si nécessaire et le cache Gradle d’Android.
Utilisez `--cache-dir /path/to/cache` dans les deux commandes pour choisir un autre emplacement.
Les composants de Flutter et des SDK natifs, les chaînes d’outils Rust installées et les caches des outils de compilation natifs restent à leur emplacement d’origine. Entre les deux étapes, conservez-les sur la même machine avec le cache préparé, la copie de travail et les répertoires de compilation de la plateforme. Pour Apple, les dépendances CocoaPods et Swift doivent aussi être prêtes. Pour le Web, il faut les outils `wasm-pack` préparés et leur cache.
Gardez également `tools/.dart_tool` et les dépendances Pub installées de l’utilitaire à disposition.
Appelez le script directement comme indiqué plus haut pour éviter que Dart ne résolve automatiquement les dépendances pendant l’étape hors ligne.

L’utilitaire ne remplace le hook de téléchargement de PDFium que dans son cache Pub privé. Il prend en charge les formats d’archives Android, Linux, Windows et macOS. iOS conserve son implémentation Core Graphics et le Web utilise les ressources Wasm fournies.
Pendant la compilation hors ligne, Pub utilise `--offline --enforce-lockfile`, Gradle résout les dépendances Android hors ligne et Cargo utilise le mode hors ligne avec un graphe de dépendances verrouillé.
Si vous modifiez les fichiers de verrouillage, la configuration de compilation ou les archives PDFium, relancez la préparation.
La compilation échoue si des dépendances manquent. Pour vérifier que les SDK et les outils de compilation ne font aucune requête réseau imprévue, désactivez le réseau pendant la compilation et autorisez le bouclage local pour les processus de compilation.

Les tâches d’intégration continue pour Android, Linux, Windows, macOS, iOS et le Web exécutent les étapes de préparation et de compilation de l’utilitaire. Android réutilise la compilation avec l’ancien format de paquet pour le contrôle hors ligne. Les tâches de bureau x86_64 réutilisent leurs compilations d’analyse de taille. Pour les autres cibles, la même tâche effectue une nouvelle compilation incrémentielle hors ligne. Les contrôles Android, Linux et Web n’autorisent que le bouclage local. Sous Windows et sur les plateformes Apple, l’utilitaire résout les dépendances hors ligne avec les caches préparés des outils natifs.

### PDFium compilé localement

Les responsables de paquets peuvent fournir leurs propres archives PDFium au lieu de télécharger les binaires du projet d’origine.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` peut remplacer `--pdfium-dir`. Le répertoire doit contenir les archives tar compressées avec gzip pour la cible choisie.

| Plateforme | Noms des archives                    | Bibliothèque dans chaque archive |
| ---------- | ------------------------------------ | -------------------------------- |
| Android    | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`               |
| Linux      | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`               |
| Windows    | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`                 |
| macOS      | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`            |

Seules les architectures sélectionnées sont nécessaires. Chaque bibliothèque doit être un fichier ordinaire pour l’ABI correspondante. iOS et le Web n’ont pas besoin de ces archives natives. Compilez PDFium depuis la branche Chromium indiquée par `_pdfiumRelease` dans `hook/build.dart` de la version verrouillée du paquet `pdfium_dart`. Il s’agit actuellement de `chromium/7811`.

L’utilitaire vérifie le contenu des archives et enregistre les empreintes SHA-256 pendant la préparation.
Ces empreintes détectent les modifications entre les deux étapes. Elles ne prouvent pas l’origine des binaires fournis. Les étapes distinctes de F-Droid pour compiler PDFium à partir des sources restent nécessaires. L’utilitaire exige que ces archives soient disponibles pendant la préparation.

Après utilisation de l’outil, exécutez `flutter pub get` dans `app` pour rétablir la configuration habituelle des dépendances de développement. Pour sélectionner le cache privé, relancez la commande de compilation de l’utilitaire.

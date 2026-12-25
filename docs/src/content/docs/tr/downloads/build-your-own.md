---
title: "Kendiniz Geliştirin"
---

1. Git’i ve `app/pubspec.yaml` dosyasında belirtilen Flutter sürümünü yükleyin
2. Bu depoyu klonla
3. Uygulama dizinine gidin
4. Uygulamayı derlemek için Flutter aracını kullanın
   - `flutter build apk`
   - `flutter build appbundle`
   - [OneNote ve çevrimdışı kullanım desteğiyle web sürümünü derleme](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Ardından “Payload” adlı bir klasör oluşturun, Runner.app dosyasını içine kopyalayın ve Payload klasörünü ZIP biçiminde sıkıştırın. Ardından “.zip” uzantısını “.ipa” olarak değiştirin.
5. Derlenmiş dosyalar derleme dizinindedir

## Çevrimdışı derlemeler

Paketleme aracı, bağımlılıkları çevrimiçi hazırlama ve yerel bağımlılıklarla derleme işlemlerini iki ayrı adımda gerçekleştirir. Tek bir Dart komutuyla Android, Linux, Windows, macOS, iOS ve web için derleme yapabilirsiniz. `app/pubspec.yaml` dosyasında belirtilen Flutter sürümünü, [rustup](https://rustup.rs) aracını ve hedef platformunuz için gereken araçları yükleyin.

| `--platform` | Derleme sistemi           | Ek gereksinimler                                                                            | `app/build/` altındaki çıktı                                      |
| ------------ | ------------------------- | ------------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `android`    | Linux, Windows veya macOS | Java ve lisansları kabul edilmiş Android SDK                                                | `app/outputs/flutter-apk/app-<flavor>-release.apk`                |
| `linux`      | Linux                     | Flutter’ın Linux geliştirme kitaplıkları, CMake, Ninja, Clang ve libsecret başlık dosyaları | `linux/<arch>/<flavor>/release/bundle/`                           |
| `windows`    | Windows                   | Visual Studio’nun Flutter masaüstü derleme araçları                                         | `windows/<arch>/<flavor>/runner/Release/`                         |
| `macos`      | macOS                     | Xcode ve projenin Apple platformları için kullandığı bağımlılık araçları                    | `macos/Build/Products/Release/butterfly.app`                      |
| `ios`        | macOS                     | Xcode ve projenin Apple platformları için kullandığı bağımlılık araçları                    | `ios/iphoneos/Runner.app` (imzasız)            |
| `web`        | Linux, Windows veya macOS | PATH üzerinde `wasm-pack` 0.15.0                            | OneNote Wasm kitaplığı ve çevrimdışı hizmet çalışanı dahil `web/` |

Bu komutları depo kök dizininde çalıştırın. Her iki adımda da aynı platformu seçin. `--platform` belirtilmezse varsayılan olarak derleme sisteminin işletim sistemi kullanılır.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Örneğin Linux masaüstü paketi için `--platform linux`, web uygulaması için `--platform web` kullanın. Gecelik sürüm için `--flavor nightly` kullanın. Varsayılan olarak üretim sürümü derlenir. Derleme komutu hazırlanan sürüm türünü ve mimarileri hatırlar. Bunları değiştirirseniz hazırlığı yinelemeniz gerekir.

Ek `--dart-define=KEY=VALUE` seçenekleri de kaydedilir. Derleme komutu boyut raporları için `--analyze-size` ve `--code-size-directory` seçeneklerini de kabul eder.

Android derlemesi varsayılan olarak ARMv7, ARM64 ve x86_64 içerir. Daha küçük bir APK hazırlamak için `--target-platform android-arm64` seçeneğini kullanın. Linux ve Windows varsayılan olarak derleme sisteminin mimarisini kullanır. Linux’ta sistemle eşleşen bir hedefi açıkça da belirtebilirsiniz. Örneğin ARM64 bir sistemde `--target-platform linux-arm64` kullanabilirsiniz. Windows, Flutter’ın seçtiği ana sistem mimarisini kullanır. macOS için hem Intel hem Apple Silicon kitaplıkları hazırlanır. iOS sürümü ise ARM64 cihazlar için kod imzalanmadan derlenir. Web derlemesi, ayrıştırıcının sabitlenmiş Rust araç zincirini `wasm32-unknown-unknown` hedefiyle kullanır.

Bağımlılıklar `.offline-build/<platform>` dizininde saklanır. Buna özel Pub önbelleği, Cargo önbelleği, gerektiğinde PDFium arşivleri ve Android’in Gradle önbelleği dahildir.
Başka bir konum seçmek için her iki komutta da `--cache-dir /path/to/cache` kullanın.
Flutter ve yerel SDK bileşenleri, kurulu Rust araç zincirleri ve yerel derleme araçlarının önbellekleri kurulu oldukları konumlarda kalır. İki adım arasında bunları, hazırlanan önbelleği, deponun çalışma kopyasını ve platform derleme dizinlerini aynı makinede tutun. Apple derlemeleri için hazırlanan CocoaPods ve Swift paketi bağımlılıkları, web derlemeleri için de hazırlanan `wasm-pack` araçları ve önbellekleri gerekir.
`tools/.dart_tool` dizinini ve yardımcı aracın kurulu Pub bağımlılıklarını da erişilebilir tutun.
Dart’ın çevrimdışı adımda bağımlılıkları otomatik olarak çözümlememesi için betiği yukarıdaki gibi doğrudan çalıştırın.

Yardımcı araç PDFium indirme kancasını yalnızca kendi Pub önbelleğinde değiştirir. Android, Linux, Windows ve macOS arşiv düzenlerini destekler. iOS mevcut Core Graphics uygulamasını, web sürümü ise paketlenmiş Wasm kaynaklarını kullanır.
Çevrimdışı derlemede Pub `--offline --enforce-lockfile` kullanır, Android’de Gradle bağımlılıkları çevrimdışı çözümler. Cargo ise çevrimdışı modda kilitli bağımlılık grafiğini kullanır.
Kilit dosyaları, derleme yapılandırması veya PDFium arşivleri değişirse hazırlığı yinelemeniz gerekir.
Eksik bağımlılıklar derlemenin başarısız olmasına neden olur. SDK’ların ve diğer derleme araçlarının da beklenmedik ağ istekleri göndermediğini doğrulamak için ağ erişimini kapatarak derleyin. Yerel derleme süreçleri için geri döngü bağlantılarına izin verin.

Android, Linux, Windows, macOS, iOS ve web için mevcut CI görevleri, yardımcı aracın hazırlık ve derleme adımlarını çalıştırır. Çevrimdışı denetimde Android eski paketleme yöntemiyle oluşturulan derlemeyi, x86_64 masaüstü görevleri ise boyut analizi derlemelerini yeniden kullanır. Diğer hedefler aynı görev içinde çevrimdışı olarak artımlı yeniden derleme yapar. Android, Linux ve web denetimlerinde yalnızca geri döngü bağlantılarına izin verilir. Windows ve Apple derlemelerinde yardımcı araç, hazırlanan yerel araç önbelleklerini kullanarak bağımlılıkları çevrimdışı çözümler.

### Yerel olarak derlenen PDFium

Paket hazırlayanlar, kaynak projenin ikili dosyalarını indirmek yerine kendi PDFium arşivlerini sağlayabilir.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR`, `--pdfium-dir` seçeneğine alternatiftir. Dizin, seçilen hedef için gzip ile sıkıştırılmış tar arşivlerini içermelidir.

| Platform | Arşiv adları                         | Her arşivdeki kitaplık |
| -------- | ------------------------------------ | ---------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`     |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`     |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`       |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`  |

Yalnızca seçilen mimariler gereklidir. Her kitaplık, ilgili ABI için normal bir dosya olmalıdır. iOS ve web için bu yerel arşivler gerekmez. PDFium’u `_pdfiumRelease` ile belirtilen Chromium dalından derleyin. Bu değer, sürümü kilitlenmiş `pdfium_dart` paketinin `hook/build.dart` dosyasında yer alır ve şu anda `chromium/7811` olarak ayarlıdır.

Yardımcı araç hazırlık sırasında arşiv içeriklerini denetler ve SHA-256 özetlerini kaydeder.
Bu özetler iki adım arasındaki değişiklikleri algılar ancak sağlanan ikili dosyaların kaynağını doğrulamaz. F-Droid için PDFium’u kaynak koddan derlemeye yönelik ayrı adımlar hâlâ geçerlidir. Hazırlık sırasında bu arşivlerin yardımcı araca hazır olması gerekir.

Yardımcı aracı kullandıktan sonra `flutter pub get` komutunu `app` dizininde çalıştırarak geliştirme için normal bağımlılık yapılandırmasını geri yükleyebilirsiniz. Özel önbelleği seçmek için yardımcı aracın derleme komutunu tekrar çalıştırın.

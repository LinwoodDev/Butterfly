---
title: "Kompilasi sendiri"
---

1. Pasang Git dan versi Flutter yang ditentukan di `app/pubspec.yaml`.
2. Klon repositori
3. Buka direktori aplikasi
4. Gunakan alat Flutter untuk mengompilasi aplikasi.
   - `flutter build apk`
   - `flutter build appbundle`
   - [Build untuk web dengan dukungan OneNote dan penggunaan luring](/downloads/selfhosting#simple-server)
   - `flutter build linux`
   - `flutter build windows`
   - `flutter build ios --release --no-codesign`\
   Setelah itu, buat folder bernama “Payload”, salin Runner.app ke dalamnya, lalu kompres folder Payload menjadi ZIP. Kemudian, ubah ekstensi “.zip” menjadi “.ipa”.
5. Berkas hasil kompilasi ada di direktori build.

## Kompilasi luring

Alat bantu pengemasan memisahkan persiapan dependensi secara daring dari proses build dengan
dependensi lokal. Alat ini mendukung Android, Linux, Windows, macOS, iOS, dan web melalui
satu perintah Dart. Pasang versi Flutter yang ditentukan di `app/pubspec.yaml` dan
[rustup](https://rustup.rs), beserta alat berikut untuk platform target Anda.

| `--platform` | Sistem tempat build dijalankan | Prasyarat tambahan                                                                         | Keluaran di bawah `app/build/`                                    |
| ------------ | ------------------------------ | ------------------------------------------------------------------------------------------ | ----------------------------------------------------------------- |
| `android`    | Linux, Windows, atau macOS     | Java dan Android SDK yang lisensinya sudah disetujui                                       | `app/outputs/flutter-apk/app-<flavor>-release.apk`                |
| `linux`      | Linux                          | Pustaka pengembangan Linux untuk Flutter, CMake, Ninja, Clang, dan berkas header libsecret | `linux/<arch>/<flavor>/release/bundle/`                           |
| `windows`    | Windows                        | Alat build Flutter untuk desktop dari Visual Studio                                        | `windows/<arch>/<flavor>/runner/Release/`                         |
| `macos`      | macOS                          | Xcode dan alat pengelolaan dependensi Apple yang digunakan proyek                          | `macos/Build/Products/Release/butterfly.app`                      |
| `ios`        | macOS                          | Xcode dan alat pengelolaan dependensi Apple yang digunakan proyek                          | `ios/iphoneos/Runner.app` (tanpa tanda tangan) |
| `web`        | Linux, Windows, atau macOS     | `wasm-pack` 0.15.0 tersedia di PATH                        | `web/`, termasuk pustaka Wasm OneNote dan service worker luring   |

Jalankan perintah berikut dari direktori akar repositori dan pilih platform yang sama untuk kedua
tahap. Jika `--platform` dihilangkan, sistem operasi komputer tempat build dijalankan akan digunakan.

```sh
# Network access is needed for this step, including an initial release build.
dart pub get -C tools --enforce-lockfile
dart tools/build_offline.dart prepare --platform android --flavor production

# Disconnect networking. This step uses the prepared local dependencies.
dart tools/build_offline.dart build --platform android
```

Misalnya, gunakan `--platform linux` untuk paket desktop Linux atau `--platform web`
untuk aplikasi web. Gunakan `--flavor nightly` untuk aplikasi nightly. Secara bawaan, versi
produksi yang digunakan. Perintah build mengingat varian dan arsitektur yang disiapkan.
Jika mengubahnya, Anda harus mengulangi persiapan.

Opsi `--dart-define=KEY=VALUE` tambahan juga diingat. Perintah build
juga menerima `--analyze-size` dan `--code-size-directory` untuk laporan ukuran.

Secara bawaan, Android mencakup ARMv7, ARM64, dan x86_64. Berikan opsi
`--target-platform android-arm64` untuk menyiapkan APK yang lebih kecil. Linux dan Windows
secara bawaan menggunakan arsitektur komputer tempat build dijalankan. Linux juga menerima target yang cocok secara eksplisit,
misalnya `--target-platform linux-arm64` pada komputer ARM64. Windows menggunakan arsitektur
komputer yang dipilih Flutter. macOS menyiapkan pustaka untuk Intel dan Apple Silicon,
sedangkan iOS dibangun untuk perangkat ARM64 tanpa penandatanganan kode. Build web
menggunakan rantai alat Rust yang versinya ditetapkan oleh pengurai dengan target `wasm32-unknown-unknown`.

Dependensi disimpan di `.offline-build/<platform>`, termasuk tembolok Pub
khusus, tembolok Cargo, arsip PDFium jika digunakan, dan tembolok Gradle Android.
Gunakan `--cache-dir /path/to/cache` pada kedua perintah untuk memilih lokasi lain.
Komponen Flutter dan SDK asli, rantai alat Rust yang terpasang, serta tembolok alat build
asli tetap di lokasi pemasangan masing-masing. Pertahankan semua itu, tembolok yang sudah disiapkan,
salinan repositori, dan direktori build platform di komputer yang sama selama kedua
tahap. Build Apple juga membutuhkan dependensi paket CocoaPods/Swift yang sudah disiapkan.
Build web memerlukan alat `wasm-pack` beserta temboloknya yang sudah disiapkan.
Pastikan `tools/.dart_tool` dan dependensi Pub yang dipasang oleh alat bantu juga tetap tersedia.
Jalankan skrip secara langsung seperti di atas agar Dart tidak otomatis menyelesaikan dependensi
selama tahap luring.

Alat bantu hanya mengganti kait unduhan PDFium di tembolok Pub khusus miliknya. Alat ini
mendukung tata letak arsip Android, Linux, Windows, dan macOS. iOS tetap menggunakan
implementasi Core Graphics yang ada, sedangkan web menggunakan aset Wasm dalam paket.
Saat build luring, Pub menggunakan `--offline --enforce-lockfile`, Gradle Android
menyelesaikan dependensi secara luring, dan Cargo menggunakan mode luring serta graf
dependensi terkunci.
Jika berkas pengunci, konfigurasi build, atau arsip PDFium berubah, ulangi persiapan.
Build gagal jika ada dependensi yang hilang. Untuk memastikan SDK dan alat build
lain juga tidak mengirim permintaan jaringan tak terduga, jalankan build tanpa koneksi
jaringan dan tetap izinkan loopback untuk proses alat build lokal.

Tugas CI Android, Linux, Windows, macOS, iOS, dan web yang ada menjalankan tahap
persiapan dan build dari alat bantu. Android menggunakan kembali build dengan pengemasan lama untuk pemeriksaan
luring, sedangkan tugas desktop x86_64 menggunakan kembali build analisis ukuran. Target lain
menjalankan build ulang inkremental secara luring dalam tugas yang sama. Pemeriksaan Android, Linux, dan web
hanya mengizinkan jaringan loopback. Build Windows dan Apple menggunakan penyelesaian
dependensi luring dari alat bantu beserta tembolok alat asli yang sudah disiapkan.

### PDFium yang dikompilasi secara lokal

Pembuat paket dapat menyediakan arsip PDFium sendiri sebagai pengganti unduhan
biner dari proyek asal.

```sh
dart tools/build_offline.dart prepare --platform android \
  --pdfium-dir /path/to/pdfium/archives
dart tools/build_offline.dart build --platform android
```

`PDFIUM_ARCHIVE_DIR` dapat digunakan sebagai pengganti `--pdfium-dir`. Direktori harus memuat
arsip tar yang dikompresi dengan gzip untuk target pilihan.

| Platform | Nama arsip                           | Pustaka dalam setiap arsip |
| -------- | ------------------------------------ | -------------------------- |
| Android  | `pdfium-android-{arm,arm64,x64}.tgz` | `lib/libpdfium.so`         |
| Linux    | `pdfium-linux-{arm64,x64}.tgz`       | `lib/libpdfium.so`         |
| Windows  | `pdfium-win-{arm64,x64}.tgz`         | `bin/pdfium.dll`           |
| macOS    | `pdfium-mac-{arm64,x64}.tgz`         | `lib/libpdfium.dylib`      |

Hanya arsitektur yang dipilih yang diperlukan. Setiap pustaka harus berupa berkas biasa
untuk ABI yang bersangkutan. iOS dan web tidak memerlukan arsip asli ini. Bangun
PDFium dari cabang Chromium yang ditentukan oleh `_pdfiumRelease` dalam paket
`pdfium_dart` yang versinya dikunci, di berkas `hook/build.dart`. Saat ini cabangnya adalah `chromium/7811`.

Alat bantu memeriksa isi arsip dan mencatat hash SHA-256 selama persiapan.
Hash ini mendeteksi perubahan di antara kedua tahap dan tidak membuktikan
asal biner yang disediakan. Langkah terpisah F-Droid untuk membangun PDFium dari
kode sumber tetap berlaku. Arsip tersebut harus sudah tersedia saat alat bantu menjalankan persiapan.

Setelah menggunakan alat bantu, jalankan `flutter pub get` di `app` untuk memulihkan konfigurasi
dependensi normal untuk pengembangan. Jalankan kembali perintah build alat bantu untuk
memilih tembolok khususnya.

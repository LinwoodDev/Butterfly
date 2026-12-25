---
title: Dukungan pena digital
---

Halaman ini merangkum cara kerja masukan pena digital di Butterfly saat ini.

## Platform yang didukung

- **Android / seluler:** Masukan pena digital bekerja paling baik di sini dan dukungannya menjadi prioritas saat ini.
- **Desktop (Linux):** Masukan pena digital saat ini dibatasi oleh dukungan masukan Flutter.
- **Web:** Sering menjadi alternatif yang baik jika pena digital tidak bekerja secara konsisten di desktop.

## Pengaturan pena digital

Opsi pena digital berikut tersedia di **Pengaturan → Masukan → Pena digital**.

Lihat [Pengaturan](../settings/#inputs-and-view) untuk kontrol masukan dan tampilan lainnya.

- **Hanya pena digital** (berubah pada versi 2.5) membantu mencegah coretan tidak disengaja akibat sentuhan jari saat menggunakan pena digital.
- **Sakelar khusus pena saat pena digital terdeteksi:** Saat pena digital terdeteksi, sakelar cepat untuk mode Hanya pena digital diaktifkan. Anda tetap dapat menonaktifkannya di **Pengaturan → Masukan → Pena digital**.
- **Abaikan tekanan:** Berguna saat data tekanan tidak dapat diandalkan. Pengaturan ini membantu mengatasi kesalahan pelaporan tekanan oleh Firefox pada masukan pertama.
- **Tes masukan:** Memungkinkan Anda memeriksa peristiwa penunjuk atau pena digital yang sedang dilaporkan perangkat.

## Pintasan pena digital dan tes penunjuk

Butterfly mendukung pintasan pena digital. Pemetaan tombol bisa berbeda menurut perangkat atau sistem operasi. Jika pintasan tidak berfungsi sesuai harapan, buka **Tes masukan** terlebih dahulu dan periksa nilai tombol berikut.

Anda dapat menghubungkan tombol ke [pengaktif alat dan tindakan dokumen](../shortcuts/#tool-activators).

- **Tombol utama** biasanya muncul sebagai `10` (`2`)
- **Tombol sekunder** biasanya muncul sebagai `100` (`4`) atau `100000` (`32`)

Nilai ini merupakan pemetaan bit dari penanda tombol penunjuk.

## Keterbatasan kerangka kerja yang diketahui

Sebagian masalah pena digital bersumber dari penanganan masukan Flutter dan bukan langsung dari Butterfly.

- Laporan masalah S Pen di Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Masalah pena digital di Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Jika Anda mengalaminya, harap tetap laporkan di pelacak masalah Butterfly dengan menyertakan platform, model perangkat, dan versi aplikasi.

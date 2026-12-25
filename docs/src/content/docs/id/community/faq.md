---
title: Pertanyaan umum
---

Berikut beberapa pertanyaan yang sering diajukan.

## Web

### Bagaimana cara memasang versi web?

Anda dapat memasang versi web dengan mengeklik tombol pasang di bilah judul.
Setelah itu, aplikasi dapat digunakan secara luring.

### Butterfly tidak dimuat di Brave

Pengguna Brave yang mengatur “Blokir sidik jari” di Shields ke “Agresif” perlu mengubahnya ke “Standar” atau cukup “Blokir sidik jari”.
Klik ikon perisai di bilah alamat untuk mengubah pengaturan ini.
Coba perbarui peramban Anda ke versi terbaru.

## Seluler

### S Pen tidak terdeteksi

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Lihat [Dukungan pena digital](/docs/v2/stylus-support/) untuk mengetahui perilaku saat ini dan cara mengatasi kendala.

Saya menggunakan sistem masukan yang disediakan oleh kerangka kerja Flutter.
Perkembangannya dapat diikuti di [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly berjalan lambat

Butterfly dioptimalkan dalam setiap pembaruan, tetapi terkadang masalahnya berasal dari perangkat Anda.

1. Pertama, matikan mode hemat daya perangkat.
2. Kemudian, atur laju penyegaran layar ke nilai tertinggi yang tersedia jika perangkat Anda mendukungnya.

Dengan begitu, Butterfly dapat memperbarui tampilan lebih cepat dan terasa lebih responsif.

Jika langkah ini belum membantu, silakan laporkan masalahnya di Matrix (disarankan), Discord, atau GitHub.

### Butterfly dimulai ulang di latar belakang

Nonaktifkan pengoptimalan baterai untuk Butterfly.  
Untuk menghemat daya, pengoptimalan baterai membatasi operasi normal aplikasi di latar belakang.

Samsung dan beberapa merek lain biasanya sangat membatasi penggunaan baterai oleh aplikasi yang sering berhenti sendiri atau membuat perangkat terlalu panas.

Jika Anda belum tahu cara menonaktifkan pengoptimalan baterai untuk Butterfly, lihat [Dont kill my app!](https://dontkillmyapp.com/).

### Dukungan iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly tersedia di iOS dalam versi pratinjau. Klik [di sini](https://butterfly.linwood.dev/downloads/ios) untuk mengunduhnya. Lihat alasan aplikasi ini belum tersedia di App Store [di sini](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878).

## Komputer desktop

### Masukan pena digital tidak terdeteksi

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Lihat [Dukungan pena digital](/docs/v2/stylus-support/) untuk mengetahui perilaku saat ini, pengaturan, dan tautan ke laporan masalah.

Saya menggunakan sistem masukan yang disediakan oleh kerangka kerja Flutter.
Masalah ini sudah dilaporkan untuk dipantau.
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Masalah ini sudah cukup lama dilaporkan. Untuk saat ini, versi web seharusnya berfungsi dengan baik.

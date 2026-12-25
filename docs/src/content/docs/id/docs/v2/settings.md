---
title: Pengaturan
---

Buka **Pengaturan** melalui tombol roda gigi di Beranda atau dari menu Butterfly dalam dokumen. Gunakan kolom pencarian untuk menemukan pengaturan berdasarkan nama. Banyak halaman pengaturan juga menyediakan tindakan atur ulang untuk memulihkan nilai bawaan bagian tersebut.

## Umum dan Personalisasi

**Umum** menampilkan versi saat ini dan tautan ke catatan rilis, dukungan, kode sumber, serta informasi proyek. **Personalisasi** mengatur tema, desain, bahasa, kepadatan antarmuka, mode kontras tinggi, serta bilah judul asli jika tersedia.

Gunakan **Salin informasi sistem** untuk menyalin versi Butterfly, rincian perangkat dan sistem operasi yang tersedia, serta RAM yang dilaporkan. **Laporkan bug** memungkinkan Anda meninjau rincian ini dan memilih apakah akan menyertakannya dalam formulir GitHub. Kolom **Keluaran log yang relevan** memuat rincian sistem, kesalahan saat ini dan jejak tumpukan jika tersedia, serta hingga tiga peringatan atau kesalahan dari lima menit terakhir. Entri yang panjang dipersingkat. Hapus informasi pribadi dari pratinjau sebelum membuka GitHub. Tautan ini mengirimkan rincian yang disertakan ke Linwood dan GitHub.

## Perilaku

Pilih apakah Butterfly menyimpan secara otomatis, menyimpan setelah jeda, tetap menampilkan tombol Simpan, atau mengharuskan penyimpanan manual. Jika memilih penyimpanan otomatis tertunda, atur juga lama penundaan di sini. Anda juga dapat memilih apa yang dibuka saat aplikasi dimulai dan apakah aplikasi dimulai dalam layar penuh.

Halaman **Status dokumen** di bagian Perilaku menentukan status penyunting yang diingat Butterfly dari satu sesi ke sesi berikutnya. Butterfly dapat mengingat halaman saat ini, posisi kamera, kunci, alat terpilih, navigator, lapisan, dan area. Preferensi tampilan dan penyuntingan ini terpisah dari konten dokumen.

**Pembingkaian gambar mini otomatis** menentukan cara **Perbarui gambar mini saat ditutup** mengambil gambar halaman yang terakhir aktif. **Seluruh isi halaman** adalah pilihan bawaan yang memuat semua konten yang terlihat ke dalam gambar mini. Pilih **Tampilan terakhir** untuk mengambil gambar tampilan yang terakhir terlihat di layar. Pembaruan otomatis aktif untuk dokumen baru. Mengambil gambar mini secara manual menonaktifkannya untuk dokumen tersebut.

**Opsi kolaborasi** mengatur perilaku bawaan bilah alat, halaman, area, kursor, dan pratinjau langsung untuk [sesi kolaborasi](../collaboration/#collaboration-options) baru.

Pengaturan Perilaku lainnya mengontrol navigasi kanvas, render, dan penempatan materi yang diimpor. Misalnya, **Sebarkan ke halaman** memengaruhi impor berbasis halaman, sedangkan **Skala gambar** mengubah ukuran gambar yang diimpor.

### Ukuran tembolok gambar

**Pengaturan → Perilaku → Ukuran tembolok gambar** membatasi memori yang digunakan Butterfly untuk menyimpan tembolok gambar **per dokumen yang terbuka**. Tembolok yang lebih besar dapat memperlancar pengguliran catatan yang memuat banyak gambar.

Secara bawaan, **Otomatis** memilih batas berdasarkan RAM yang dilaporkan perangkat. Nilai ini bisa sedikit lebih kecil daripada kapasitas yang diiklankan.

| RAM perangkat pada umumnya | RAM yang dilaporkan          | Batas otomatis per dokumen |
| -------------------------- | ---------------------------- | -------------------------: |
| 4 GB atau kurang           | Di bawah 5 GiB               |                    128 MiB |
| 6 GB                       | 5 hingga kurang dari 7 GiB   |                    192 MiB |
| 8 GB                       | 7 hingga kurang dari 10 GiB  |                    256 MiB |
| 12 GB                      | 10 hingga kurang dari 14 GiB |                    384 MiB |
| 16 GB atau lebih           | 14 GiB atau lebih            |                    512 MiB |

Jika Butterfly tidak dapat mendeteksi RAM perangkat, batasnya adalah 128 MiB.

Untuk mengatur batas sendiri, seret penggeser atau masukkan nilai pasti dalam MiB. **Rentang diperluas** memungkinkan Anda menyeret penggeser ke nilai lebih tinggi tanpa mengubah pilihan saat ini. Pilih **Otomatis** untuk memulihkan batas yang disarankan, lalu pilih **Simpan**.

## Masukan dan Tampilan {#inputs-and-view}

**Masukan** menyediakan halaman terpisah untuk Tetikus, Sentuh, Papan ketik, dan Pena digital. Tetapkan pengaktif alat dan tindakan dokumen, sesuaikan sensitivitas masukan, dan gunakan tes penunjuk untuk memeriksa peristiwa masukan. Lihat [Pintasan](../shortcuts/) dan [Dukungan pena digital](../stylus-support/) untuk rincian kontrol.

**Tampilan** mengubah tata letak penyunting, termasuk kontrol zum, panel properti, posisi dan ukuran bilah alat, rel navigasi, serta pratinjau navigator. Bagian Beranda mengatur gambar mini berkas dan apakah ekstensi berkas ditampilkan. Pengaturan ini memengaruhi antarmuka semua dokumen, sedangkan [tab Kamera di Utilitas](../utilities/#camera) mengubah tampilan dokumen saat ini.

**Kontrol kamera** dapat diatur ke **Sementara di perangkat seluler** (bawaan), **Tersembunyi**, **Sementara**, atau **Selalu**. Kontrol sementara muncul saat Anda mengubah zum atau memutar tampilan dan memudar setelah lima detik tanpa aktivitas. Kontrol tetap terlihat selama Anda menggunakannya atau menyunting nilai. Opsi Sementara di perangkat seluler menjaga kontrol selalu terlihat di layar yang lebih besar. Atur posisi, tata letak, dan tampilan rotasinya secara terpisah di Tampilan.

## Data dan Koneksi {#data-and-connections}

**Data** berisi opsi pencadangan dan direktori data, pengelolaan templat dan paket, ekspor berkas, serta impor, ekspor, atau pengaturan ulang konfigurasi. Sebelum mengubah direktori data, lihat [Penyimpanan](../storage/#data-directory) untuk mengetahui lokasi penyimpanan dokumen dan aset yang dapat digunakan kembali di Butterfly.

**Koneksi** mengelola penyimpanan eksternal pada platform asli yang didukung. Tambahkan koneksi, pilih koneksi bawaan, atau buka koneksi untuk mengelolanya. Lihat [Penyimpanan jarak jauh](../storage/#remote) untuk langkah penyiapan WebDAV dan cara kerja sinkronisasi luring. Koneksi tidak tersedia di aplikasi web.

## Eksperimen dan Log

**Eksperimen** berisi fitur opsional yang masih dapat berubah, termasuk [Kolaborasi](../collaboration/). **Log** menyediakan informasi diagnostik saat Anda perlu menyelidiki masalah atau melaporkan bug.

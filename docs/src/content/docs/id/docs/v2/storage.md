---
title: Penyimpanan
sidebar_position: 2
---

Ada beberapa cara untuk menyimpan catatan di Butterfly.
Anda dapat menggunakan penyimpanan perangkat atau penyimpanan awan (WebDAV).

## Direktori data {#data-directory}

Direktori data adalah tempat penyimpanan dokumen, templat, dan paket.
Di desktop, lokasinya adalah `~/Documents/Linwood/Butterfly`.
Di perangkat seluler, lokasinya adalah `getExternalFilesDir(null)/Linwood/Butterfly`.
Anda juga dapat mengubahnya di [Pengaturan → Data](../settings/#data-and-connections).

Di dalam direktori ini terdapat folder `Documents`, `Templates`, dan `Packs`.

Mengubah **Pengaturan → Data → Direktori data** akan memindahkan data aplikasi yang ada
ke direktori baru. Untuk menjelajahi folder tambahan sambil mempertahankan direktori ini,
tambahkan koneksi lokal.

## Koneksi lokal {#local}

Pada aplikasi asli perangkat, buka **Pengaturan → Koneksi → Tambah koneksi → Lokal**.
Pilih nama dan direktori dasar, lalu pilih **Buat**. Tambahkan satu koneksi untuk
setiap lokasi penyimpanan yang ingin dijelajahi. Gunakan **Sumber** di tampilan berkas untuk
beralih antara penyimpanan bawaan dan koneksi Anda. Anda juga dapat memilih
koneksi bawaan di Pengaturan.

Secara bawaan, koneksi dengan direktori dasar `/mnt/data/notes` menyimpan catatan di
`/mnt/data/notes/Documents`, templat di `/mnt/data/notes/Templates`, dan paket
di `/mnt/data/notes/Packs`. Buka **Lanjutan** untuk mengubah direktori berikut.

| Direktori dokumen                                     | Lokasi penyimpanan catatan              |
| ----------------------------------------------------- | --------------------------------------- |
| Kosong                                                | Dokumen dinonaktifkan untuk koneksi ini |
| `Documents` (Bawaan)               | `/mnt/data/notes/Documents`             |
| `myfolder`                                            | `/mnt/data/notes/myfolder`              |
| `.`                                                   | Langsung di `/mnt/data/notes`           |
| `/mnt/other/notes` (jalur absolut) | `/mnt/other/notes`                      |

Aturan yang sama berlaku untuk kolom direktori Templat dan Paket. Mengosongkan kolom
akan menonaktifkan jenis direktori tersebut untuk koneksi ini tanpa membuat
folder pengganti. Gunakan `.` untuk menyimpan berkas langsung di folder dasar.
Jika direktori dasar dibiarkan kosong, semua direktori yang diaktifkan harus menggunakan jalur absolut.
Memilih direktori memberikan akses ke folder tersebut tanpa mengimpor atau memindahkan
berkas yang sudah ada. Koneksi yang ada tetap menggunakan susunan direktori yang sudah dikonfigurasi.

Jalur **di dalam tampilan berkas** bersifat relatif terhadap direktori Documents
dari sumber yang dipilih. Misalnya, `/myfolder/note.bfly` pada koneksi dengan direktori Documents
di `/mnt/data/notes` merujuk ke `/mnt/data/notes/myfolder/note.bfly` pada disk.
Jangan masukkan jalur lengkap perangkat di tampilan berkas atau direktori catatan pada templat.
Masukkan jalur perangkat di pengaturan direktori koneksi.

### Membuka dan menghapus koneksi

Catatan yang dibuka dari koneksi menampilkan `@connection_name` setelah jalurnya untuk
menunjukkan sumbernya. Catatan `.bfly` atau `.tbfly` yang dibuka dari pengelola berkas
perangkat menggunakan jalur perangkat dan disimpan kembali ke berkas tersebut. Nama koneksi
tidak diperlukan. Mengimpor format lain akan membuat catatan Butterfly baru saat disimpan.

Menghapus koneksi hanya menghapus konfigurasinya dari Butterfly. Tindakan ini tidak
menghapus atau memindahkan catatan, templat, maupun paket di direktori terhubung. Tambahkan kembali
koneksi untuk menjelajahinya. Dokumen terbuka yang koneksinya telah dihapus
tidak dapat disimpan ke koneksi itu. Hubungkan kembali atau ekspor catatan ke folder lain.

## Web {#web}

Data aplikasi disimpan di peramban Anda. Data tersebut tersimpan di penyimpanan lokal.
Buka alat pengembang peramban untuk melihat datanya.

## Platform asli

Secara bawaan, aplikasi menyimpan data di subfolder “Linwood/Butterfly” dalam folder dokumen Anda. Folder ini dibuat saat pertama kali Anda menyimpan data. Folder ini dapat diubah di pengaturan.

## Penyimpanan jarak jauh {#remote}

:::note

Fitur ini tidak tersedia di web.

:::

Data aplikasi dapat disimpan di server jarak jauh. Ini berguna jika Anda ingin membagikan data kepada orang lain atau menggunakan beberapa komputer. Saat ini hanya protokol `WebDAV` yang didukung.

Untuk menambahkan server jarak jauh, buka [Pengaturan → Koneksi](../settings/#data-and-connections) dan tambahkan koneksi.
Masukkan URL server jarak jauh, nama pengguna, dan kata sandi. Setelah itu, Anda dapat menentukan folder penyimpanan data.

Untuk memperoleh URL WebDAV, lihat dokumentasi berikut.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (formatnya seperti `https://nextcloud.example.com/remote.php/dav/files/username/`. Ganti `username` dan `nextcloud.example.com` dengan nilai yang benar.)

### Petunjuk untuk Nextcloud

#### Cara mendapatkan URL

1. Buka Berkas (`Files`).
  ![](@assets/img/webDAV/URLstep1.png)
2. Tekan tombol Pengaturan berkas (`Files settings`) di bagian bawah bilah sisi.
  ![](@assets/img/webDAV/URLstep2.png)
3. Gulir ke bawah ke bagian `WebDAV`, lalu salin URL lengkap yang ditampilkan.
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Beralih ke Butterfly dan tempelkan URL ke kolom URL di Butterfly.
  ![](@assets/img/webDAV/URLstep5.png)

#### Cara mendapatkan kata sandi dan nama pengguna

1. Tekan foto profil di sudut layar untuk membuka informasi akun Nextcloud Anda.
2. Kemudian, tekan Pengaturan (`Settings`).
  ![](@assets/img/webDAV/Name1.png)
3. Di tab Keamanan, gulir ke bawah ke Perangkat dan sesi (`Devices & sessions`).
4. Masukkan nama apa pun di kolom nama aplikasi.
   - “Butterfly Connection” adalah pilihan nama yang jelas dan mudah dikenali.
5. Tekan tombol Buat kata sandi aplikasi baru (`Create new app password`).
  ![](@assets/img/webDAV/Name2.png)
6. Setelah autentikasi, salin nama pengguna untuk kata sandi aplikasi yang ditampilkan di halaman itu dan tempelkan ke kolom nama pengguna di Butterfly.
  ![](@assets/img/webDAV/Name3.png)
7. Terakhir, salin kata sandi dan tempelkan ke kolom kata sandi di Butterfly.
  ![](@assets/img/webDAV/Name4.png)

#### Menyelesaikan pengaturan koneksi

Setelah menyelesaikan langkah di atas, tekan tombol Hubungkan (`Connect`).

Jika semua langkah sudah benar, beberapa item baru akan muncul di bagian bawah jendela pop-up.
![Dua kolom baru muncul di bagian bawah daftar dalam jendela pop-up](@assets/img/webDAV/Directory1.jpg)

Ketik nama koneksi ini di kolom Nama (`Name`). Anda bebas memilih namanya.

Kemudian, di kolom Direktori (`Directory`), tentukan lokasi penyimpanan berkas Butterfly di penyimpanan awan ini.

Sebagai contoh,
jika Anda mengetik `ButterflyDocs` di kolom Direktori (`Directory`), Butterfly akan menyimpan semua berkas Anda di folder `ButterflyDocs` pada penyimpanan awan.

:::note

- Hindari simbol dalam nama folder untuk mencegah masalah.
- Butterfly akan membuat folder tersebut jika belum ada.
:::

Terakhir, setelah mengetik nama folder untuk menyimpan catatan Butterfly, tekan Buat (`Create`).

Selesai. Sinkronisasi dengan penyimpanan awan kini seharusnya berfungsi. 🎉

### Sinkronisasi luring {#offline}

Fitur ini memungkinkan Anda menyunting berkas di server jarak jauh saat luring.
Buka menu pop-up berkas atau folder, lalu klik Sinkronkan (`Sync`). Berkas atau folder tersebut akan diunduh dan disimpan secara lokal. Untuk menyinkronkan seluruh direktori akar, klik tanda centang di dialog pembuatan atau klik penyimpanan jarak jauh di pengaturan lalu klik tanda centang di bagian Kelola.

Ada beberapa batasan.

- Anda tidak dapat menghapus berkas atau folder saat luring.
- Anda tidak dapat menambah, menyunting, atau menghapus templat saat luring.

## Metode penyimpanan lain

Jika menggunakan aplikasi asli perangkat, Anda juga dapat menyinkronkan direktori aplikasi dengan platform pilihan Anda.
Google Drive menyediakan [aplikasi resmi](https://www.google.com/drive/download/) untuk Windows dan ada aplikasi tidak resmi di Play Store.
Di Linux, Anda juga dapat menggunakan sistem penyimpanan jarak jauh bawaan dan mengarahkan direktori data ke sana, atau menambahkan penyimpanan eksternal baru dengan mengeklik tombol tambah koneksi.

## Jenis berkas yang didukung {#supported-file-types}

Butterfly mendukung impor SVG, Catatan Butterfly (.bfly), dan Catatan Mentah Butterfly (.tbfly).

Untuk mengetahui cara memasukkan berkas ke dokumen atau membuat berkas keluaran, lihat [Mengimpor](../importing/) dan [Mengekspor](../exporting/).

### Catatan Butterfly (.bfly)

Ini adalah format berkas yang disarankan untuk menyimpan catatan.

Berkas ini berupa arsip ZIP berisi informasi catatan, sebagian besar dalam berkas JSON.
Berkas JSON di dalamnya tidak dirancang agar mudah dibaca langsung oleh manusia.

### Catatan mentah Butterfly (.tbfly)

Berkas ini disarankan untuk perangkat lunak kontrol versi seperti Git.

Berkas ini berformat _JSON_, **bukan** arsip ZIP.
Semua informasi catatan dimuat dalam satu berkas JSON yang diformat rapi agar mudah dibaca. Pemuatan berkas ini lebih lambat daripada Catatan Butterfly biasa.

### SVG

Jenis berkas ini tidak menyimpan informasi tentang catatan!
Saat diimpor ke Butterfly, berkas ini diperlakukan sebagai satu gambar.

Gunakan format ini _hanya_ jika catatan tidak perlu diubah di Butterfly.

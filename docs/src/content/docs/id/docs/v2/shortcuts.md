---
title: Pintasan
---

Pintasan menghubungkan masukan tertentu dengan tindakan di penyunting.

## Mengatur pintasan {#configure}

Untuk memulai, buka Pengaturan (`Settings`) → Masukan (`Inputs`), lalu pilih metode masukan yang ingin diatur,
seperti Tetikus (`Mouse`), Sentuh (`Touch`), Papan ketik (`Keyboard`), atau Pena digital (`Stylus`). Anda akan melihat daftar masukan yang dapat diatur
beserta tindakan yang saat ini ditetapkan untuk masing-masing masukan.

Tindakan ini terbagi menjadi [pengaktif alat](#tool-activators)
dan [tindakan dokumen](#document-actions).

**Catatan:** Menetapkan pintasan ketuk dua atau tiga kali akan menahan sementara masukan penunjuk biasa
untuk tombol tetikus, sentuhan, atau pena digital yang bersangkutan. Satu ketukan singkat
diteruskan 500 milidetik setelah Anda melepaskan tekanan. Jika penunjuk bergerak lebih dari 18 piksel logis
dari posisi awal, masukan yang ditahan langsung diteruskan sehingga
Anda bisa mulai menggambar tanpa menunggu batas waktu ketukan. Atur kedua pintasan untuk masukan
tersebut ke Tidak ada (`None`) agar masukan tidak ditahan. Pintasan tahan pada papan ketik dan pintasan ketuk dengan dua atau
tiga jari tidak mengaktifkan penahanan ini.

## Pengaktif alat {#tool-activators}

Anda dapat menyesuaikan kontrol dengan mengubah alat yang dipicu oleh setiap masukan.

**Catatan:** Pengaktif alat diabaikan saat alat tertentu dipilih, seperti alat Pilih,
Label, dan Area.

- Tidak ada (`None`) – Masukan ini tidak melakukan apa pun.
- Alat aktif (`Active Tool`) – Masukan menggunakan alat yang sedang dipilih di bilah alat.
- Alat tangan (`Hand Tool`) – Masukan mengaktifkan alat Tangan sebagai [alat sementara](../tools#temporary-tools)
  untuk menggeser tampilan kanvas.
- Prasetel (`Presets`) – Pilih prasetel alat dari paket inti atau paket pengguna untuk digunakan sebagai
  [alat sementara](../tools#temporary-tools) tanpa bergantung pada bilah alat. Label pintasan menampilkan nama alat diikuti nama paket. Pengaturan
  hanya menyimpan jalur paket dan prasetel sehingga pembaruan prasetel juga berlaku untuk masukan.
- Alat tertentu di bilah alat (`Specific Tool on Toolbar`) – Masukan mengaktifkan alat pada posisi yang Anda tentukan di bilah alat sebagai
  [alat sementara](../tools#temporary-tools). Posisi
  dihitung
  dari kiri, sehingga jika Anda menentukan posisi `1`, alat pertama dari kiri akan
  dipilih. Lihat tangkapan layar di bawah untuk contoh penomoran posisi. Untuk
  mengetahui cara mengubah urutan alat,
  lihat [Menyesuaikan bilah alat](../intro/#customizing-the-toolbar).

![Bilah alat bernomor](toolbar_numbered.png)

## Tindakan dokumen {#document-actions}

- Tidak ada (`None`) – Tidak melakukan apa pun
- Tekan lama (`Long press`) – Membuka [menu konteks](../context_menu)
- Cari (`Search`) – Mencari halaman dan alat dalam dokumen
- Urungkan (`Undo`) – Menjalankan [alat Urungkan](../tools/undo)
- Ulangi (`Redo`) – Menjalankan [alat Ulangi](../tools/redo)
- Latar belakang (`Background`) – Membuka [dialog Latar belakang](../background)
- Simpan (`Save`) – Menyimpan status dokumen
- Ubah jalur (`Change path`) – Mengubah lokasi penyimpanan dokumen relatif terhadap folder `Documents`
  di [direktori data](../storage/#data-directory).
- Perbesar (`Zoom in`) – Memperbesar tampilan kanvas di posisi saat ini. Lihat [Kamera](../utilities/#camera).
- Perkecil (`Zoom out`) – Memperkecil tampilan kanvas di posisi saat ini. Lihat [Kamera](../utilities/#camera).
- Putar ke kiri (`Rotate left`) – Memutar kanvas berlawanan arah jarum jam. Lihat [Kamera](../utilities/#camera).
- Putar ke kanan (`Rotate right`) – Memutar kanvas searah jarum jam. Lihat [Kamera](../utilities/#camera).
- Layar penuh (`Full screen`) – Mengaktifkan atau menonaktifkan [layar penuh](../tools/full_screen)
- Sembunyikan UI (`Hide UI`) – Menyembunyikan semuanya kecuali kanvas. Untuk keluar dari tampilan ini, klik tombol Keluar (`Exit`) di
  kanan bawah.
- Halaman berikutnya (`Next page`) – Beralih ke [halaman](../pages) berikutnya
- Halaman sebelumnya (`Previous page`) – Beralih ke [halaman](../pages) sebelumnya
- Pilih semua (`Select all`) – Memilih semua elemen pada kanvas
- Tempel (`Paste`) – Menempelkan isi papan klip
- Alat 1–10 (`Tool 1-10`) – Mengganti alat aktif dengan alat pada posisi yang ditentukan di bilah alat

Langkah rotasi dan zum kanvas dapat diubah di Pengaturan (`Settings`) → Perilaku (`Behaviours`).

---

## Tetikus

### Pengaturan tetikus

|                           Properti | Bawaan | Deskripsi                                                                                 |
| ---------------------------------: | :----: | :---------------------------------------------------------------------------------------- |
| Sembunyikan kursor saat menggambar |  true  | Sembunyikan penunjuk tetikus saat menggambar agar tidak menutupi goresan. |

### Pintasan tetikus

**Pengaktif alat**:

- Kiri (`Left`) – Saat menahan tombol kiri tetikus. Bawaannya adalah Alat aktif (`Active Tool`).
- Tengah (`Middle`) – Saat menekan dan menahan roda tetikus. Bawaannya adalah Alat tangan (`Hand Tool`).
- Kanan (`Right`) – Saat menahan tombol kanan tetikus. Bawaannya adalah posisi kedua di bilah alat (`Toolbar Position 2`).
- Kembali (`Back`) – Saat mengeklik tombol keempat di sisi tetikus pada model yang mendukungnya.
- Maju (`Forward`) – Saat mengeklik tombol kelima di sisi tetikus pada model yang mendukungnya.

**Tindakan dokumen**:

_Secara bawaan, semua tindakan dokumen untuk tetikus diatur ke Tidak ada (`None`)._

- `2× Kiri`: Klik dua kali pada tombol kiri tetikus
- `3× Kiri`: Klik tiga kali pada tombol kiri tetikus
- `2× Tengah`: Klik dua kali pada roda tetikus
- `3× Tengah`: Klik tiga kali pada roda tetikus
- `2× Kanan`: Klik dua kali pada tombol kanan tetikus
- `3× Kanan`: Klik tiga kali pada tombol kanan tetikus
- `2× Kembali`: Klik dua kali pada tombol keempat di sisi tetikus, jika ada
- `3× Kembali`: Klik tiga kali pada tombol keempat di sisi tetikus, jika ada
- `2× Maju`: Klik dua kali pada tombol kelima di sisi tetikus, jika ada
- `3× Maju`: Klik tiga kali pada tombol kelima di sisi tetikus, jika ada

## Sentuh

### Pengaturan sentuhan

|           Properti | Bawaan | Deskripsi                                                                                                                                  |
| -----------------: | :----: | :----------------------------------------------------------------------------------------------------------------------------------------- |
|     Gestur masukan |  true  | Memungkinkan Anda menggeser dan memperbesar atau memperkecil kanvas dengan gestur sentuh, bahkan saat alat gambar dipilih. |
| Pindah saat gestur |  true  | Gunakan gestur multisentuh untuk menggeser kanvas alih-alih berinteraksi dengan isi catatan.                               |

### Pintasan sentuh

**Pengaktif alat**:

- Sentuh (`Touch`) – Saat menyentuh layar. Bawaannya adalah Alat aktif (`Active Tool`).

**Tindakan dokumen**:

_Secara bawaan, semua tindakan dokumen untuk sentuhan diatur ke Tidak ada (`None`)._

- `Tindakan tekan dua kali`: Ketuk dua kali
- `Tindakan tekan tiga kali`: Ketuk tiga kali
- `Ketuk dengan dua jari`: Ketuk dengan dua jari sekaligus
- `Ketuk dengan tiga jari`: Ketuk dengan tiga jari sekaligus

## Papan ketik {#keyboard}

Di **Pengaturan → Masukan → Papan ketik**, gunakan **Pintasan tahan** untuk pengaktif alat,
**Umum** dan **Proyek** untuk tindakan dokumen, serta **Label** untuk
[pemformatan label](#editing-a-label).

Pilih tindakan, lalu tekan kombinasi tombol baru. Jika kombinasi tersebut sudah
digunakan oleh tindakan lain, ubah pintasan tindakan itu terlebih dahulu. Gunakan tombol atur ulang untuk memulihkan nilai bawaan.
Jika setelah pembaruan ada pintasan bawaan baru yang berbenturan dengan pintasan kustom tersimpan,
pintasan kustom tetap berfungsi. Pengaturan papan ketik menampilkan kedua tindakan yang berbenturan.

### Pintasan tahan

_Tidak ada konfigurasi bawaan. Anda dapat menetapkan tombol apa pun
sebagai **pengaktif alat**._

### Umum

- `Ctrl` + `N`: Berkas baru
- `Ctrl` + `Shift` + `N`: Baru dari templat
- `Ctrl` + `Shift` + `S`: Ekspor
- `Ctrl` + `Shift` + `E`: Ekspor sebagai teks
- `Ctrl` + `Alt` + `Shift` + `E`: Ekspor sebagai gambar
- `Ctrl` + `Shift` + `P`: Ekspor sebagai PDF
- `Ctrl` + `Alt` + `E`: Ekspor sebagai SVG
- `Ctrl` + `Alt` + `P`: Buka paket
- `Ctrl` + `Alt` + `S`: Buka pengaturan
- `Escape` – Tombol Esc

### Proyek

- `Ctrl` + `K`: Buka pencarian
- `Ctrl` + `Z`: Urungkan
- `Ctrl` + `Y`: Ulangi
- `Ctrl` + `Shift` + `B`: Buka dialog latar belakang
- `Ctrl` + `S`: Simpan
- `Alt` + `S`: Ubah jalur
- `Ctrl` + `+`: Perbesar
- `Ctrl` + `-`: Perkecil
- `Ctrl` + `Shift` + `Left`: Putar ke kiri
- `Ctrl` + `Shift` + `Right`: Putar ke kanan
- Tahan `Shift` + `Space` dan seret dengan tetikus atau pena digital untuk memutar kanvas di sekitar titik pusatnya (dapat diatur di Pengaturan → Masukan → Papan ketik → Proyek).
- `F11`: Layar penuh
- `F12`: Sembunyikan UI
- `Arrow Right`: Salindia berikutnya
- `Arrow Left`: Salindia sebelumnya
- `Page Down`: Halaman berikutnya
- `Page Up`: Halaman sebelumnya
- `Ctrl` + `Space`: Jeda presentasi
- `Ctrl` + `A`: Pilih semua
- `Ctrl` + `V`: Tempel
- `Ctrl` + (`1` - `0`): Beralih ke alat

### Menyunting label

Pintasan ini berfungsi saat menyunting label. Di macOS dan iOS, Anda juga dapat
menggunakan `Command` sebagai pengganti `Ctrl` untuk pintasan label bawaan.

| Pintasan                                                  | Teks berformat  | Markdown     |
| --------------------------------------------------------- | --------------- | ------------ |
| `Ctrl` + `B`                                              | Tebal           | Tebal        |
| `Ctrl` + `I`                                              | Miring          | Miring       |
| `Ctrl` + `U`                                              | Garis bawah     | —            |
| `Ctrl` + `Shift` + `X`                                    | Coret           | Coret        |
| `Ctrl` + tombol aksen balik (backtick) | —               | Kode sebaris |
| `Ctrl` + `L`                                              | Rata kiri       | —            |
| `Ctrl` + `E`                                              | Tengah          | —            |
| `Ctrl` + `R`                                              | Rata kanan      | —            |
| `Ctrl` + `J`                                              | Rata kanan-kiri | —            |

Pilih teks untuk memformatnya, atau gunakan pintasan sebelum mengetik. Dalam Markdown,
pintasan mengapit pilihan dengan penanda atau menempatkan kursor di antara penanda.

## Pena digital

### Pengaturan pena digital

|                               Properti |                Nilai                | Deskripsi                                                                                                                                        |
| -------------------------------------: | :---------------------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------- |
|                     Hanya pena digital | Otomatis, Selalu aktif, Selalu mati | Mencegah coretan tak disengaja dari tangan atau tetikus dengan membatasi aktivitas menggambar hanya pada pena digital.           |
| Tampilkan sakelar “Hanya pena digital” |             true, false             | Tampilkan sakelar “Hanya pena digital” di penyunting setelah Butterfly mendeteksi pena digital.                                  |
|                        Abaikan tekanan |    Tidak pernah, Pertama, Selalu    | Menentukan apakah tekanan pena digital memengaruhi goresan dan mengatasi pembacaan tekanan yang tidak akurat pada beberapa pena. |

### Pintasan pena digital

Secara bawaan, pena digital menggunakan
**pengaktif alat** berikut.

- Pena digital (`Stylus`) – Saat menggunakan pena digital seperti biasa. Bawaannya adalah Alat aktif (`Active Tool`).
- Pena digital terbalik (`Inverted Stylus`) – Saat menggunakan pena digital dalam posisi terbalik. Bawaannya adalah prasetel penghapus jalur dari paket inti (penetapan yang sudah tersimpan tetap dipertahankan).
- Pertama (`First`) – Saat menahan tombol utama, jika didukung. Bawaannya adalah posisi ketiga di bilah alat (`Toolbar Position 3`), biasanya
  penghapus jalur.
- Kedua (`Second`) – Saat menahan tombol sekunder, jika didukung. Bawaannya adalah posisi kedua di bilah alat (`Toolbar Position 2`).

_Secara bawaan, semua **tindakan dokumen** untuk pena digital diatur ke Tidak ada (`None`)._

- `2× Pena digital`: Ketuk dua kali dengan pena digital
- `3× Pena digital`: Ketuk tiga kali dengan pena digital
- `2× Pena digital terbalik`: Ketuk dua kali dengan pena digital terbalik
- `3× Pena digital terbalik`: Ketuk tiga kali dengan pena digital terbalik
- `2× Pertama`: Ketuk dua kali dengan pena sambil menahan tombol pertama
- `3× Pertama`: Ketuk tiga kali dengan pena sambil menahan tombol pertama
- `2× Kedua`: Ketuk dua kali dengan pena sambil menahan tombol kedua
- `3× Kedua`: Ketuk tiga kali dengan pena sambil menahan tombol kedua

---
title: Mengimpor dari Microsoft OneNote
---

:::note
Fitur ini hanya tersedia di Butterfly 2.6.0-beta.1 atau yang lebih baru.
:::

Butterfly dapat mengonversi bagian dan paket buku catatan Microsoft OneNote menjadi
dokumen Butterfly.

## Jenis berkas yang didukung

Butterfly mendukung format OneNote berikut.

- `.one` — satu bagian OneNote
- `.onepkg` — paket buku catatan OneNote yang berisi beberapa bagian dan
  grup bagian

Untuk memindahkan seluruh buku catatan, `.onepkg` biasanya merupakan format
yang paling praktis. Gunakan `.one` jika hanya ingin memindahkan satu bagian.

Saat ini Butterfly tidak dapat langsung mengimpor berkas `.onetoc2` terpisah atau berkas ZIP
yang diunduh dari OneNote untuk web.

:::note
Simpan berkas OneNote asli sampai Anda selesai memeriksa dokumen yang diimpor.
Proses impor melibatkan konversi, dan beberapa fitur OneNote tidak dapat direproduksi
secara persis di Butterfly.
:::

## Mengekspor dari aplikasi desktop OneNote

Petunjuk berikut berlaku untuk aplikasi desktop OneNote di Windows,
seperti yang disertakan dalam Microsoft 365 dan versi desktop terbaru Microsoft
Office.

Sebelum mengekspor, tunggu hingga OneNote selesai menyinkronkan buku catatan. Langkah ini
sangat penting untuk buku catatan yang disimpan di OneDrive atau SharePoint.

### Mengekspor seluruh buku catatan

1. Buka buku catatan di aplikasi desktop OneNote.
2. Pilih **File** di sudut kiri atas.
3. Pilih **Ekspor**.
4. Di bagian **Ekspor Saat Ini**, pilih **Buku Catatan**.
5. Di bagian **Pilih Format**, pilih **Paket OneNote (`*.onepkg`)**.
6. Pilih **Ekspor**.
7. Pilih folder lokal dan masukkan nama berkas yang akan diekspor.
8. Pilih **Simpan**.

Sekarang Anda dapat mengimpor berkas `.onepkg` yang dihasilkan ke Butterfly.

Paket ini berisi bagian dan grup bagian buku catatan. Butterfly
menggunakan struktur ini untuk menamai dan menata halaman yang diimpor.

:::note
Format yang tersedia dapat berbeda antarversi OneNote. Jika **Paket
OneNote (`*.onepkg`)** tidak ditampilkan, ekspor setiap bagian sebagai berkas `.one`
terpisah sesuai petunjuk di bawah.
:::

### Mengekspor satu bagian

1. Buka buku catatan di aplikasi desktop OneNote.

2. Pilih bagian yang ingin diekspor.

3. Pilih **Berkas**.

4. Pilih **Ekspor**.

5. Di bagian **Ekspor Saat Ini**, pilih **Bagian**.

6. Di bagian **Pilih Format**, pilih **Bagian OneNote (`*.one`)**.

   Tergantung versi OneNote, opsi ini mungkin bernama
   **Bagian OneNote 2010–2016 (`*.one`)**.

7. Pilih **Ekspor**.

8. Pilih folder lokal dan masukkan nama bagian.

9. Pilih **Simpan**.

Ulangi langkah ini untuk setiap bagian yang ingin dipindahkan ke Butterfly.

Mengekspor bagian satu per satu tidak mempertahankan seluruh hierarki buku catatan
dalam satu berkas. Setiap berkas `.one` diimpor secara terpisah.

### Jangan mengekspor ke PDF untuk impor OneNote

Layar ekspor OneNote juga menawarkan format seperti PDF dan XPS. Format
tersebut berisi salinan halaman hasil render tanpa struktur
OneNote aslinya.

Pilih `.one` atau `.onepkg` jika ingin Butterfly mengonversi konten yang dapat disunting
seperti teks, tulisan tangan, gambar, tabel, dan lampiran.

Gunakan impor PDF hanya jika salinan visual halaman OneNote yang tidak dapat disunting
sudah memadai.

## Cara lain untuk mengunduh buku catatan dari OneNote untuk web

Microsoft juga menyediakan unduhan buku catatan melalui OneNote untuk web.

Saat ini cara ini hanya berlaku untuk buku catatan yang disimpan di akun
OneDrive pribadi. Cara ini tidak tersedia untuk buku catatan yang disimpan di akun OneDrive kantor atau sekolah
maupun di SharePoint.

1. Buka OneNote untuk web di peramban.
2. Temukan buku catatan yang diinginkan di daftar buku catatan.
3. Klik kanan buku catatan.
4. Pilih **Ekspor buku catatan**.
5. Konfirmasikan ekspor.
6. Tunggu hingga buku catatan selesai diunduh.
7. Ekstrak arsip ZIP yang diunduh.

Buku catatan yang diekstrak biasanya berisi berkas `.one` untuk setiap bagian dan
berkas daftar isi `.onetoc2`.

Saat ini Butterfly tidak dapat langsung mengimpor arsip ZIP yang diunduh atau
berkas `.onetoc2`. Impor berkas bagian `.one` di dalamnya satu per
satu.

Untuk mengimpor buku catatan lengkap dengan mempertahankan lebih banyak susunan hierarkinya, utamakan
ekspor `.onepkg` dari aplikasi desktop Windows jika opsi tersebut
tersedia.

## Mengimpor berkas ke Butterfly

1. Buka Butterfly.
2. Buka dokumen Butterfly yang sudah ada atau buat dokumen baru.
3. Buka dialog **Tambah**.
4. Pilih **OneNote**.
5. Pilih berkas `.one` atau `.onepkg` yang sudah diekspor.
6. Tunggu hingga Butterfly selesai membaca dan mengonversi berkas.
7. Ikuti petunjuk pada setiap dialog tentang cetakan XPS yang disematkan.
8. Periksa halaman yang diimpor.

Berkas `.one` mengimpor satu bagian. Berkas `.onepkg` dapat memuat beberapa
bagian dan grup bagian.

Butterfly membuat satu halaman untuk setiap halaman OneNote yang didukung dan berupaya
mempertahankan konten yang didukung, termasuk hal berikut.

- Teks dan pemformatan dasar seperti cetak tebal atau miring
- Tulisan tangan dan goresan tinta
- Gambar
- Tabel
- Berkas terlampir
- Halaman dokumen cetak jika data XPS-nya dapat dikonversi menjadi PDF

Nama bagian dan grup bagian digunakan sebagai bagian dari jalur halaman Butterfly
yang diimpor.

## Batasan impor

OneNote dan Butterfly menggunakan model dokumen yang berbeda. Karena itu, alat impor
tidak dapat menjamin bahwa salinan setiap halaman akan identik hingga ke pikselnya atau sepenuhnya dapat disunting.

Setelah mengimpor, periksa terutama hal berikut.

- Posisi teks dan pemenggalan baris
- Fon yang tidak terpasang di perangkat saat ini
- Pemformatan kompleks
- Tabel dan konten bertingkat
- Persamaan dan objek OneNote yang jarang digunakan
- Berkas tersemat
- Latar belakang halaman
- Dokumen cetak
- Tautan internal antarhalaman OneNote
- Bagian yang dilindungi kata sandi atau dienkripsi

Objek OneNote yang tidak didukung atau tidak dikenali mungkin dilewati. Peringatan pengurai mungkin
juga disimpan bersama dokumen atau halaman yang diimpor.

Mengimpor buku catatan besar dapat memerlukan waktu. Buku catatan dengan banyak
gambar, lampiran, atau dokumen cetak juga membutuhkan lebih banyak memori dan ruang
penyimpanan.

## Dokumen cetak dan berkas XPS

OneNote dapat menyimpan cetakan berkas yang disisipkan sebagai berkas XPS. Butterfly menampilkan
cetakan ini sebagai elemen PDF sehingga data XPS harus dikonversi terlebih dahulu menjadi
PDF.

### Konversi otomatis

Pada aplikasi desktop asli, Butterfly mula-mula mencoba menjalankan
perintah berikut.

```text
xpstopdf
```

Konversi otomatis hanya berfungsi jika `xpstopdf` sudah terpasang dan tersedia
melalui `PATH` sistem.

Jika perintah tidak ditemukan atau konversi gagal, Butterfly membuka alur kerja
konversi manual.

Konversi XPS otomatis tidak tersedia di Butterfly versi web.

### Konversi manual

Jika Butterfly meminta Anda mengonversi cetakan XPS secara manual, ikuti langkah berikut.

1. Pilih **Konversi secara manual**.
2. Pilih **Ekspor XPS**.
3. Simpan berkas `.xps` hasil ekspor di lokasi yang mudah ditemukan.
4. Konversikan berkas XPS ke PDF dengan aplikasi eksternal.
5. Kembali ke Butterfly.
6. Pilih **Pilih PDF hasil konversi**.
7. Pilih berkas PDF yang sesuai.

Butterfly memeriksa apakah berkas yang dipilih tampak sebagai PDF yang valid sebelum
melanjutkan impor.

Membatalkan pemilihan berkas mengembalikan Anda ke dialog konversi tanpa membatalkan
seluruh impor OneNote.

Anda juga dapat memilih opsi berikut.

- **Lewati berkas ini** — hanya melewati cetakan saat ini
- **Lewati semua berkas XPS** — melewati semua cetakan XPS yang tersisa sambil mengimpor
  konten buku catatan lainnya
- **Ekspor XPS lagi** — menyimpan salinan lain dari berkas XPS saat ini

Melewati cetakan XPS tidak akan melewati halaman OneNote atau membatalkan impor
bagian buku catatan lainnya. Hanya dokumen cetak yang bersangkutan yang dilewati.

:::caution[MuPDF dan berkas XPS OneNote]
MuPDF tidak dapat menangani berkas XPS yang dihasilkan atau disematkan oleh OneNote dengan benar.

Jangan gunakan alat berbasis MuPDF, termasuk `mutool`, untuk mengonversi berkas ini.
Gunakan pengonversi XPS ke PDF lainnya.
:::

Jika beberapa halaman cetakan OneNote merujuk ke dokumen XPS yang sama, Butterfly
menggunakan kembali PDF hasil konversi agar Anda tidak perlu mengulangi konversi.

## Pemecahan masalah

### Opsi OneNote tidak muncul di Butterfly

Pastikan versi Butterfly yang Anda gunakan mendukung impor
OneNote. Alat impor menerima berkas berekstensi `.one` dan `.onepkg`.

### OneNote tidak menawarkan format `.onepkg`

Format ekspor yang tersedia bergantung pada edisi OneNote dan konfigurasi
akun Anda.

Sebagai gantinya, ekspor setiap bagian sebagai berkas `.one`. Untuk buku catatan OneDrive pribadi,
Anda juga dapat mengunduh buku catatan melalui OneNote untuk web, mengekstrak
arsipnya, lalu mengimpor berkas `.one` satu per satu.

### Butterfly meminta `xpstopdf`

Buku catatan berisi satu atau beberapa dokumen cetak yang disimpan sebagai XPS.

Pasang `xpstopdf` dan pastikan tersedia melalui `PATH`, atau gunakan alur kerja
konversi manual.

### PDF hasil konversi ditolak

Pastikan Anda memilih PDF hasil konversi yang sebenarnya, bukan berkas XPS asli
atau berkas yang hanya diganti namanya.

Mengubah ekstensi berkas dari `.xps` menjadi `.pdf` tidak mengonversi dokumen.

### Cetakan tidak ditemukan setelah impor

Konversi XPS mungkin gagal atau berkasnya dilewati. Impor
kembali buku catatan dan berikan PDF hasil konversi saat Butterfly menampilkan
dialog konversi.

### Sebagian konten hilang atau formatnya berbeda

Objek tersebut mungkin belum didukung oleh pengurai OneNote atau model
dokumen Butterfly. Simpan buku catatan OneNote asli dan bandingkan dengan
hasil impor.

## Ucapan terima kasih

Fitur impor OneNote di Butterfly menggunakan pengikatan Dart dan Flutter berbasis
[onenote.rs](https://github.com/msiemens/onenote.rs), pengurai berkas Microsoft OneNote sumber terbuka yang
ditulis dalam Rust.

Terima kasih khusus kepada Matthias Siemens dan semua kontributor `onenote.rs` atas
upaya mereka memahami dan mengimplementasikan format berkas OneNote.
Berkat proyek mereka, Butterfly dapat mengimpor berkas OneNote secara
langsung.

`onenote.rs` adalah proyek sumber terbuka independen yang tidak berafiliasi dengan
atau mendapat dukungan resmi dari Microsoft.

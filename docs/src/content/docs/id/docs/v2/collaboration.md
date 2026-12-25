---
title: Kolaborasi
---

:::caution[🧪 Eksperimen]

Fitur ini harus diaktifkan melalui pengaturan eksperimen. Baca selengkapnya [di sini](/community/nightly#experiments).
Semua hal dalam bagian ini dapat berubah.

:::

## Pendahuluan

Butterfly mendukung kolaborasi sejak versi 2.0 beta. Artinya, Anda dapat menyunting berkas yang sama bersama beberapa orang secara bersamaan. Ini berguna saat mengerjakan dokumen bersama.

## Opsi kolaborasi

Buka **Opsi kolaborasi** dari **Pengaturan → Perilaku**, atau gunakan tombol roda gigi saat memulai, bergabung, atau melihat sesi kolaborasi. Pilih **Simpan sebagai bawaan** untuk menggunakan pilihan Anda pada sesi berikutnya, atau **Simpan untuk sesi ini** untuk menerapkannya hanya pada koneksi saat ini.

- **Sinkronkan bilah alat** membagikan perubahan bilah alat. Opsi ini dinonaktifkan secara bawaan.
- **Sinkronkan halaman saat ini** mengikuti perpindahan halaman. Secara bawaan opsi ini dinonaktifkan agar peserta dapat bekerja di halaman berbeda. Suntingan tetap memperbarui halaman tempat perubahan dibuat.
- **Sinkronkan area saat ini** mengikuti perpindahan area saat **Sinkronkan halaman saat ini** aktif. Opsi ini dinonaktifkan secara bawaan.
- **Tampilkan kursor kolaborator** dan **Tampilkan pratinjau langsung** mengatur aktivitas peserta lain yang terlihat di halaman saat ini. Keduanya aktif secara bawaan. Menyembunyikan pratinjau langsung dapat meningkatkan performa pada perangkat yang lebih lambat.

Sinkronisasi bilah alat, halaman, dan area mengharuskan pengirim dan penerima mengaktifkan opsi yang bersangkutan. Pengaturan khusus sesi berakhir saat Anda memutus koneksi.

## Swamp

Swamp adalah protokol untuk membagikan dokumen kepada orang lain melalui server jarak jauh. Ini berguna jika orang lain menggunakan jaringan yang berbeda. Server hanya bertindak sebagai perantara koneksi dan tidak dapat membaca data karena semuanya dienkripsi dari ujung ke ujung.

### Siapkan Swamp

Buat server Swamp dengan mengunjungi [situs web Swamp](https://swamp.linwood.dev).
Sekarang masukkan URL server di tampilan kolaborasi. Format URL-nya adalah `wss://example.com` atau `ws://example.com`. Perlu diketahui bahwa hanya koneksi aman yang diizinkan di web. Pastikan juga server dapat dijangkau dari internet.

Sekarang klik Mulai (`Start`) untuk menjalankan server. Gunakan tautan yang diberikan untuk membagikan dokumen kepada orang lain. Mereka cukup memasukkan tautan tersebut ke dialog koneksi lalu mengeklik Hubungkan (`Connect`). Mereka akan terhubung ke server dan dapat menyunting dokumen.

Butterfly mencoba bergabung sebagai tamu saat Anda mengeklik **Hubungkan** atau membuka tautan undangan. Jika server memerlukan autentikasi, Butterfly membuka dialog untuk meminta token akses Anda.

Untuk menjadi penyelenggara, Anda mungkin memerlukan token dengan izin membuat ruang. Untuk mewajibkan token bagi penyelenggara dan tetap mengizinkan tamu bergabung, atur sumber autentikasi lalu tetapkan `SWAMP_AUTH_REQUIRE_CONNECTION=false` dan `SWAMP_AUTH_REQUIRE_CREATE=true`. Lihat [pengaturan autentikasi Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Gunakan **Ingat token untuk server ini** untuk menyimpan token di penyimpanan aman setelah berhasil terhubung. Butterfly menyimpan token penyelenggara dan peserta secara terpisah. Untuk menghapus token yang tersimpan, kosongkan kotak centang saat terhubung kembali dengan token tersebut. Tautan undangan tidak menyertakan token akses.

## WebSocket

Butterfly menggunakan server WebSocket yang berjalan di komputer Anda. Server ini harus dapat diakses melalui internet atau jaringan lokal Anda. Klien akan terhubung ke server ini. Server menyinkronkan semua perubahan dan peristiwa dengan semua klien.

### Siapkan server

:::note

Fitur server ini tidak tersedia di web.

:::

Pertama, aktifkan eksperimen kolaborasi di pengaturan. Setelah itu, buka dokumen yang ingin Anda bagikan. Lalu klik tombol bagikan di sudut kiri atas, di sebelah kanan judul. Sebuah dialog akan terbuka. Klik Mulai server (`Start server`).

Secara bawaan, server berjalan di semua antarmuka pada port `28005`. Anda dapat mengubahnya di dialog. Pastikan klien dapat mengakses server ini.
Di jaringan lokal, fitur ini biasanya langsung berfungsi. Untuk mengakses server dari internet, atur penerusan port di perute Anda. Informasi selengkapnya tersedia [di sini](https://en.wikipedia.org/wiki/Port_forwarding/).

Jika tidak dapat meneruskan port, Anda dapat menggunakan layanan seperti [ngrok](https://ngrok.com/). Layanan ini akan membuat terowongan ke server lokal Anda. Ini berguna jika Anda ingin membagikan dokumen kepada orang lain.

Untuk ngrok, gunakan perintah berikut.

```bash
ngrok http 28005
```

### Hubungkan ke server

Sekarang hubungkan perangkat ke server. Buka beranda dan klik tombol tambah seperti saat membuat dokumen baru. Anda akan melihat item menu baru bernama Hubungkan (`Connect`).

Klik item tersebut untuk membuka dialog. Masukkan URL koneksi di sini.
Jika berada di jaringan yang sama, Anda dapat menggunakan alamat IP lokal komputer yang menjalankan server.
Format URL-nya adalah `ws://{ip}:28005`. Ganti `{ip}` dengan alamat IP komputer tersebut. Anda dapat menemukan alamat IP dengan perintah `ipconfig` di Windows atau `ifconfig` di Linux. Di Android, alamat IP tersedia di pengaturan Wi-Fi.

Jika berada di jaringan yang berbeda, Anda perlu menggunakan alamat IP publik komputer tersebut. Anda dapat mengetahuinya dengan mencari `what is my IP` di mesin pencari pilihan Anda. Gunakan format URL di atas dengan alamat IP publik tersebut.

Jika menggunakan ngrok, pengaturannya sedikit berbeda. Ganti `https` dengan `wss` dan tambahkan port `:28005` di akhir. Format URL-nya adalah `wss://{random}:28005`. Ganti bagian acak dengan nilai yang diberikan ngrok.

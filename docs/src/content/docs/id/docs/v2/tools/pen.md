---
title: Alat «Pena»
---

Dengan alat ini, Anda dapat membuat goresan di kanvas tanpa batas!

Goresan adalah garis yang Anda gambar menggunakan pena.

Pilih warna solid, gradien, gambar, atau SVG untuk goresan dan isi di properti alat. Lihat [Cat](../../paints/) untuk pengaturan setiap jenis.

Alat Pena memiliki banyak properti sehingga Anda bahkan bisa membuat penyorot!

## Cara memakai ~~pena~~ penyorot

Jika mau, Anda dapat menggunakan alat Pena sebagai penyorot!

### Ikuti langkah berikut atau tonton video di bawah

Pertama, tambahkan alat Pena baru ke bilah alat.

1. Tekan tombol + di bilah alat!
2. Tambahkan pena.
3. Tekan dan tahan ikon pena baru untuk memindahkannya.
   - Catatan: setiap kali memindahkan alat, sesuaikan pengaturan di tab Perilaku agar
     setiap masukan mengaktifkan alat yang tepat.

Kemudian, sesuaikan pena baru tersebut.

1. Tekan kembali pena baru untuk membuka panel propertinya.
2. Ketuk dua kali nama alat untuk mengganti nama pena.
3. Setelah mengganti nama pena menjadi penyorot, tekan ikonnya untuk
   mengubahnya menjadi ikon penyorot.

Setelah menyesuaikan tampilan alat, Anda sampai di langkah terakhir. Saatnya mengubah properti!

1. Atur lebar goresan ke angka yang besar, misalnya 50.
   Penyorot memang menghasilkan goresan lebar.
2. Atur penipisan ke 0.  
   Lebar goresan penyorot tidak berubah-ubah.
3. Atur juga penghalusan ke 0.  
   Penyorot asli tidak menghaluskan goresan.
4. Atur stabilisasi goresan ke nilai maksimum (1)  
   agar goresan penyorot tampak lebih lurus :]
5. Ubah [alfa cat](../../paints/#solid-color) ke sekitar 50.
   Dengan begitu, goresan di bawah sorotan tetap terlihat.

### Video ini memperagakan langkah di atas

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Peramban Anda tidak mendukung tag video.
</video>

**Selamat, penyorot Anda sudah siap!**

## Pengaturan

|            Properti |                     Bawaan                     | Deskripsi                                                                                                                                                |
| ------------------: | :--------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Bergantung pada zum |                      false                     | Mengubah lebar goresan berdasarkan tingkat zum.                                                                                          |
|     Gabungkan jalur |                      false                     | Menggabungkan semua goresan yang tersentuh menjadi satu jalur.                                                                           |
|      Deteksi bentuk | false (penundaan 0,5 detik) | Mencoba mendeteksi bentuk saat Anda menggambar. Jika bentuk terdeteksi, gambar Anda akan diganti dengan bentuk tersebut. |
|       Lebar goresan |                        5                       | Lebar goresan                                                                                                                                            |
|           Penipisan |               0.4              | Pengaruh tekanan pada lebar goresan                                                                                                                      |
|         Penghalusan |               0.5              | Menghaluskan tepi goresan.                                                                                                               |
| Stabilisasi goresan |               0.3              | Seberapa dekat pena mengikuti gerakan tetikus.                                                                                           |
|             Goresan |     Warna solid (hitam)     | [Cat](../../paints/) yang digunakan di sepanjang jalur pena.                                                                             |
|                 Isi |   Warna solid (transparan)  | [Cat](../../paints/) yang digunakan di dalam jalur tertutup.                                                                             |

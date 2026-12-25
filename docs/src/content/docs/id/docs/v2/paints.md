---
title: Cat
---

Cat mengatur tampilan goresan atau isi. Alat [Pena](../tools/pen/), [Bentuk](../tools/shape/), dan [Poligon](../tools/polygon/) menyediakan pengaturan cat untuk goresan dan, jika didukung, untuk isi. Buka properti alat dan pilih Warna solid, Gradien, Gambar, atau SVG pada kontrol cat.

## Warna solid {#solid-color}

Gunakan satu warna di seluruh goresan atau isi. Pilih dengan [pemilih warna](../colors/). Warna solid transparan merupakan isi awal alat yang dapat membentuk bidang tertutup.

| Properti | Bawaan                                    | Deskripsi                                                                                                             |
| -------- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| Warna    | Hitam untuk goresan, transparan untuk isi | Warna wilayah yang dicat.                                                                             |
| Alfa     | 255 untuk goresan, 0 untuk isi            | Opasitas dari transparan (`0`) hingga sepenuhnya legap (`255`). |
| Buram    | 0                                         | Menghaluskan tepi wilayah yang dicat.                                                                 |

## Gradien

Campurkan warna di antara titik warna dengan susunan linier atau radial. Saat cat yang ada diubah menjadi gradien, titik pertamanya menggunakan warna dan alfa saat ini. Penggeser **Alfa** keseluruhan mengubah alfa semua titik warna. Anda juga dapat menyunting setiap titik secara terpisah.

| Properti    | Bawaan                                                                   | Deskripsi                                                                                                                   |
| ----------- | ------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| Titik warna | Hitam di `0` dan putih di `1`                                            | Setiap titik memiliki nilai pergeseran, warna, dan alfa. Pergeseran menentukan letak warna. |
| Alfa        | 255 untuk goresan baru yang legap, 0 jika dikonversi dari isi transparan | Mengubah opasitas semua titik dari `0` hingga `255`.                                                        |
| Buram       | `0`                                                                      | Menghaluskan tepi cat.                                                                                      |

### Gradien linier

Posisi awal dan akhir menentukan sumbu gradien. Koordinat relatif terhadap elemen yang dicat. `(0, 0)` adalah sudut kiri atas dan `(1, 1)` adalah sudut kanan bawah.

| Properti | Bawaan   | Deskripsi                            |
| -------- | -------- | ------------------------------------ |
| Mulai    | `(0, 0)` | Awal sumbu gradien.  |
| Akhir    | `(1, 0)` | Akhir sumbu gradien. |

### Gradien radial

Gradien radial menyebar dari titik dalam menuju lingkaran luar. Posisi relatif terhadap elemen yang dicat, sedangkan jari-jari relatif terhadap setengah panjang diagonal kotak pembatasnya.

| Properti        | Bawaan                        | Deskripsi                                                                        |
| --------------- | ----------------------------- | -------------------------------------------------------------------------------- |
| Tengah          | `(0.5, 0.5)`                  | Pusat lingkaran luar relatif terhadap batas elemen.              |
| Jari-jari       | `0.5`                         | Jari-jari lingkaran luar.                                        |
| Titik fokus     | Mati, menggunakan titik pusat | Aktifkan untuk menggeser titik awal bagian dalam menjauhi pusat. |
| Jari-jari fokus | `0`                           | Jari-jari lingkaran dalam saat titik fokus aktif.                |

## Cat gambar dan SVG

Gunakan gambar raster atau SVG yang diimpor sebagai sumber cat. Pilih **Gambar** atau **SVG**, lalu gunakan **Impor** pada kontrol cat untuk memilih berkas. Sumber disimpan bersama dokumen.

| Properti | Bawaan    | Deskripsi                                                                                             |
| -------- | --------- | ----------------------------------------------------------------------------------------------------- |
| Sumber   | Tidak ada | Gambar atau SVG yang digunakan di wilayah yang dicat.                                 |
| Rona     | Putih     | Filter warna. Putih dengan alfa maksimum mempertahankan warna sumber. |
| Alfa     | 255       | Opasitas sumber yang diberi rona, dari `0` hingga `255`.                              |
| Skala    | `0.25`    | Ukuran pola sumber di wilayah yang dicat.                                             |
| Buram    | `0`       | Menghaluskan tepi cat.                                                                |

Untuk menempatkan gambar atau SVG sebagai elemen kanvas terpisah, lihat [Mengimpor](../importing/). Untuk menutupi bidang persegi panjang dengan pola bergaris atau bertitik, gunakan [alat Tekstur](../tools/texture/). Pola untuk seluruh halaman diatur di [Latar belakang](../background/).

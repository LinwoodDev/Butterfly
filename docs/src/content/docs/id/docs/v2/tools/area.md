---
title: Alat «Area»
---

Alat Area memungkinkan Anda membuat, menyunting, dan menghapus area.

Untuk memahami cara kerja area, lihat [Area](../../areas).

## Tindakan

|       Tetikus       |      Sentuh     |    Tindakan    |
| :-----------------: | :-------------: | :------------: |
| Klik kiri dan seret | Ketuk dan seret | Buat area baru |
|     Klik tengah     |     Dua jari    |  Geser kanvas  |
|      Klik kanan     | Ketuk dan tahan |  Sunting area  |

## Pengaturan {#configuration}

|    Properti |    Bawaan    | Deskripsi                                                                                                                                                                                                                                                                                                                                                                                                                             |
| ----------: | :----------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|  Minta nama |     false    | Menentukan apakah Anda akan diminta memasukkan nama sebelum area dibuat.                                                                                                                                                                                                                                                                                                                                              |
|       Warna | Belum diatur | Warna opsional untuk menampilkan area.                                                                                                                                                                                                                                                                                                                                                                                |
|    Prasetel |   tidak ada  | Prasetel ukuran dan rasio aspek di kontrol ukuran area.                                                                                                                                                                                                                                                                                                                                                               |
|       Lebar |      `0`     | Lebar tetap untuk area baru. Jika nilainya `0`, pengaturan ini diabaikan.                                                                                                                                                                                                                                                                                                                             |
|      Tinggi |      `0`     | Tinggi tetap untuk area baru. Jika nilainya `0`, pengaturan ini diabaikan.                                                                                                                                                                                                                                                                                                                            |
| Rasio aspek |      `0`     | Rasio aspek tetap untuk area baru. Pilih prasetel dari deretan tombol atau masukkan nilai kustom di kolom masukan. Rasio aspek adalah lebar dibagi tinggi. Jika nilainya kurang dari `1`, area lebih tinggi daripada lebarnya. Jika lebih dari `1`, area lebih lebar daripada tingginya. Jika nilainya `0`, pengaturan ini diabaikan. |

Ada tiga prasetel rasio aspek.

- Persegi (1:1)
- Halaman potret (1/sqrt(2)) – Rasio aspek bawaan halaman A4 dalam orientasi potret.
- Halaman lanskap (sqrt(2)) – Rasio aspek bawaan halaman A4 dalam orientasi lanskap.

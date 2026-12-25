---
title: Alat «Area»
---

Alat Area memungkinkan Anda membuat, menyunting, dan menghapus area.

Untuk memahami cara kerja area, lihat [Area](../../areas).

## Tindakan

| Tetikus                                | Sentuh                   | Tindakan                         |
| :------------------------------------- | :----------------------- | :------------------------------- |
| Seret dari bagian kosong               | Seret dari bagian kosong | Buat area baru                   |
| Seret di dalam area                    | Seret di dalam area      | Pindahkan area beserta isinya    |
| Klik area                              | Ketuk area               | Tampilkan gagang pengubah ukuran |
| Seret gagang                           | Seret gagang             | Ubah ukuran area                 |
| Tahan tombol tengah tetikus lalu seret | Dua jari                 | Geser kanvas                     |
| Tahan **Ctrl** sambil menyeret         | Tekan lama lalu seret    | Buat area di dalam area lain     |
| Klik kanan                             | Tekan lama lalu lepaskan | Sunting area                     |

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

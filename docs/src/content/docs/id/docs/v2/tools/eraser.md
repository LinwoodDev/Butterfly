---
title: Alat «Penghapus»
---

Alat ini digunakan untuk menghapus elemen di kertas.

## Pengaturan

|           Properti |         Bawaan         | Deskripsi                                                                                                                                                                                                                             |
| -----------------: | :--------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|               Mode |         Goresan        | Goresan (`Stroke`) memotong bagian goresan yang tersentuh dan mempertahankan bagian lainnya. Jalur (`Path`) menghapus seluruh jalur atau elemen yang tersentuh. |
|      Lebar goresan |            5           | Lebar goresan                                                                                                                                                                                                                         |
|       Hapus bentuk | Sentuh bagian mana pun | [Mode hapus bentuk](#erase-shapes-mode)                                                                                                                                                                                               |
| Hapus semua elemen |          false         | Mengaktifkan penghapusan semua elemen, misalnya gambar dan kode batang, kecuali elemen yang dibahas di bagian Hapus bentuk.                                                                                           |

### Mode hapus bentuk {#erase-shapes-mode}

Menentukan bagian [bentuk](../shape) atau [poligon](../polygon) yang perlu disentuh agar
terhapus.

|                                Mode | Deskripsi                                                                                   |
| ----------------------------------: | :------------------------------------------------------------------------------------------ |
|                 Jangan hapus bentuk | Penghapus tidak memengaruhi bentuk.                                         |
|            Hapus saat tepi disentuh | Bentuk dihapus saat penghapus menyentuh salah satu tepinya.                 |
| Hapus saat bagian mana pun disentuh | Bentuk dihapus saat penghapus digunakan di bagian mana pun di dalam bentuk. |

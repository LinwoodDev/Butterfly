---
title: Alat «Pilih»
---

Gunakan alat Pilih untuk memilih satu atau beberapa elemen kanvas, lalu pindahkan, ubah ukurannya, atau buka [menu konteks](../../context_menu) elemen tersebut. Pilih mode **Persegi panjang** untuk menyeret wilayah pilihan persegi panjang atau **Laso** untuk menggambar mengelilingi konten yang bentuknya tidak beraturan.

Setelah memilih elemen, buka propertinya untuk menyunting nilai seperti posisi dan rotasi. Menu konteks menyediakan tindakan terkait papan klip, susunan, lapisan, koleksi, dan ekspor. Tekan lama bagian kanvas yang kosong untuk menempelkan isi papan klip di posisi tersebut.

## Pengaturan

| Properti                        |         Bawaan         | Deskripsi                                                                                                                   |
| ------------------------------- | :--------------------: | --------------------------------------------------------------------------------------------------------------------------- |
| Mode                            |     Persegi panjang    | Mode pemilihan. Pilih Persegi panjang atau Laso.                                            |
| Mode deteksi sentuhan           | Sentuh bagian mana pun | [Mode sentuh bentuk](#hit-mode)                                                                                             |
| Ubah ukuran secara proporsional |            —           | Perluas bagian ini untuk menentukan bagian elemen terpilih yang perlu diubah ukurannya secara proporsional. |

Bagian **Ubah ukuran secara proporsional** memiliki dua opsi terpisah.

| Opsi                    | Bawaan | Deskripsi                                                                                                                                                 |
| ----------------------- | :----: | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Pertahankan rasio aspek |  Mati  | Pertahankan proporsi elemen terpilih saat mengubah ukuran. Jika dinonaktifkan, tahan Shift untuk mempertahankan proporsi. |
| Skalakan lebar goresan  |  Mati  | Skalakan lebar goresan elemen secara proporsional saat mengubah ukuran.                                                                   |

Kontrol kunci pada garis luar pilihan hanya membatasi pergerakan. Kontrol ini tidak memengaruhi pengaturan untuk mempertahankan rasio aspek.

### Mode deteksi sentuhan {#hit-mode}

Menentukan bagian elemen yang perlu disentuh agar elemen terpilih.

Opsi Sentuh tepi dan Sentuh bagian mana pun hanya berlaku untuk [bentuk](../shape)
dan [poligon](../polygon).

|                                Mode | Deskripsi                                                                               |
| ----------------------------------: | :-------------------------------------------------------------------------------------- |
|                       Pilihan penuh | Wilayah pilihan harus melingkupi seluruh elemen.                        |
|            Pilih saat tepi disentuh | Bentuk terpilih jika wilayah pilihan memotong salah satu tepinya.       |
| Pilih saat bagian mana pun disentuh | Bentuk terpilih jika ada bagian mana pun yang masuk ke wilayah pilihan. |

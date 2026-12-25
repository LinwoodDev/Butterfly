---
title: Alat «Label»
---

Alat ini memungkinkan Anda menambahkan teks, Markdown, atau rumus matematika ke kanvas tanpa batas.

## Mode

Alat Label dapat digunakan dalam beberapa mode berikut.

|     Mode | Deskripsi                                             |
| -------: | :---------------------------------------------------- |
|     Teks | Menambahkan label teks berformat.     |
| Markdown | Menambahkan label Markdown berformat. |

## Pintasan

Gunakan `Ctrl+B` untuk cetak tebal, `Ctrl+I` untuk cetak miring, dan `Ctrl+Shift+X` untuk mencoret teks.
Di mode Teks, gunakan `Ctrl+U` untuk menggarisbawahi teks. Lihat [pintasan label](../../shortcuts/#editing-a-label)
untuk perataan, Markdown, dan cara mengubah kombinasi tombol.

## Matematika

Anda dapat mengetik rumus matematika dengan alat label teks tanpa perlu menggambarnya.

Alat label teks mendukung **LaTeX** untuk menuliskan rumus matematika.

## Apa itu LaTeX?

LaTeX adalah bahasa markah dengan beragam fitur. Anda dapat menggunakannya untuk **menulis** rumus matematika di Butterfly.

### Mengapa mengetik persamaan jika saya bisa menggambarnya?

Pilihan ada di tangan Anda, tetapi terkadang ekspresi matematika dengan format rapi lebih sesuai daripada tulisan tangan.

## Bagaimana cara menerapkan LaTeX?

Untuk menerapkan LaTeX pada teks yang Anda tulis, pilih teks lalu tekan simbol matematika di bilah alat.

Agar berfungsi, penulisannya harus mengikuti sintaksis LaTeX.

## Sintaks LaTeX

Untuk mulai menggunakan LaTeX, Anda perlu mengenal sintaksisnya.

Awali setiap perintah LaTeX dengan garis miring terbalik (`\`) untuk menandainya sebagai perintah.

Contohnya adalah perintah `\int_{7}^{6}` untuk menampilkan simbol integral berikut.

$$
\int_{7}^{6}
$$

### Perintah berguna

| Perintah                                     | Deskripsi                                                                                             | Contoh                                                              | Contoh perintah                           |
| -------------------------------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                             | Simbol akar kuadrat atau akar pangkat ke-n                                                            | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                           | Pecahan dengan pembilang dan penyebut                                                                 | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                           | Menempatkan satu unsur (`a`) di atas unsur lain (`b`)           | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` dan `\right<delimiter>` | Pembatas yang ukurannya menyesuaikan isi. `\left` harus berpasangan dengan `\right` | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                      | Simbol penjumlahan dengan batas                                                                       | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                      | Garis vertikal sebagai relasi, misalnya “membagi habis” atau syarat                                   | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                     | Simbol perkalian dengan batas                                                                         | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                              | Integral dengan batas                                                                                 | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` dan `\rangle`                    | Kurung sudut untuk hasil kali dalam atau tupel                                                        | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` dan `\notin`                         | Keanggotaan atau bukan keanggotaan dalam himpunan                                                     | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` dan `\exists`                    | Kuantor universal atau eksistensial                                                                   | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                       | Panah kanan untuk fungsi atau limit                                                                   | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Pengaturan

|            Properti |   Bawaan  | Deskripsi                                                                                |
| ------------------: | :-------: | :--------------------------------------------------------------------------------------- |
|                Mode |    Teks   | Mode label. Mode yang tersedia adalah Teks dan Markdown. |
|         Latar depan |   Hitam   | Warna teks.                                                              |
|                Alfa |    255    | Opasitas warna latar depan.                                              |
|               Skala |     2     | Skala label.                                                             |
| Bergantung pada zum |   false   | Mengubah ukuran label berdasarkan tingkat zum.                           |
|         Lembar gaya | Tidak ada | Lembar gaya yang digunakan untuk label.                                  |

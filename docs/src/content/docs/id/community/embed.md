---
title: Penyematan
---

Anda dapat menyematkan aplikasi dengan mudah di situs web Anda.
Tambahkan kode berikut ke situs web Anda.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opsi

| Opsi       | Jenis                                                                                         | Bawaan  | Deskripsi                                                                                                                                                                         |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | Aktifkan penyimpanan. Jika dinonaktifkan, hanya tombol keluar yang ditampilkan.                                                                   |
| editable   | Boolean (true, false)                                                      | true    | Aktifkan penyuntingan. Jika dinonaktifkan, dokumen hanya bisa dibaca.                                                                             |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | Atur perilaku layar penuh. Aplikasi yang disematkan tidak pernah mengaktifkan layar penuh peramban atau sistem secara otomatis.                   |
| language   | String (..., system, user) | user    | Bahasa dokumen. Jika diatur ke system, bahasa dideteksi dari peramban. Jika diatur ke user, bahasa mengikuti preferensi pengguna. |
| fileName   | String                                                                                        |         | Tampilkan nama berkas ini pada judul aplikasi yang disematkan. Ini hanya memengaruhi tampilan dan tidak mengubah metadata dokumen.                |

### Mode layar penuh

| Nilai         | Tata letak awal | Sakelar | Layar penuh peramban/sistem   |
| ------------- | --------------- | ------- | ----------------------------- |
| enabled       | Biasa           | Ya      | Saat diaktifkan oleh pengguna |
| layoutOnly    | Biasa           | Ya      | Tidak pernah                  |
| startInLayout | Layar penuh     | Ya      | Tidak pernah                  |
| forced        | Layar penuh     | Tidak   | Tidak pernah                  |
| disabled      | Biasa           | Tidak   | Tidak pernah                  |

## Pertukaran pesan

Aplikasi yang disematkan menggunakan peristiwa `postMessage` dari peramban. Hanya jendela induk langsung yang dapat
mengirim perintah. Butterfly mengunci asal HTTP(S) induk berdasarkan perujuk atau,
jika perujuk HTTP(S) tidak tersedia, perintah induk pertama yang dikenali.
Pesan dari jendela lain atau asal yang berubah akan diabaikan.

Jika peramban tidak menyertakan perujuk, kirim perintah seperti `getViewState`
setelah penyunting dimuat untuk mengaktifkan notifikasi. Panel Joplin berbasis berkas
juga dapat memiliki asal buram yang dilaporkan sebagai `"null"`. Butterfly hanya menerima
asal ini jika belum ada asal HTTP(S) yang dikunci. Dalam hal ini, balasan
termasuk data dokumen dikirim ke induk langsung dengan asal tujuan `*`
karena peramban tidak dapat menyasar asal buram berdasarkan namanya.

Kirim pesan ke iframe dengan
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly mengirim pesan
kembali ke jendela induk dengan struktur yang sama, yaitu
`{ type: string, message?: unknown }`.

Lihat [contoh penyematan](/community/embed-example/) untuk mencoba halaman yang mengirim
pesan ke iframe dan mendengarkan pesan darinya.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed?save=true&editable=true&fileName=Example.bfly"
  width="100%"
  height="500"
></iframe>

<script>
  const butterflyOrigin = 'https://web.butterfly.linwood.dev';
  const butterfly = document.querySelector('#butterfly');

  function sendToButterfly(type, message) {
    butterfly.contentWindow.postMessage({ type, message }, butterflyOrigin);
  }

  window.addEventListener('message', (event) => {
    if (
      event.origin !== butterflyOrigin ||
      event.source !== butterfly.contentWindow
    ) {
      return;
    }

    const { type, message } = event.data ?? {};

    if (type === 'save') {
      const documentBytes = Array.from(message);
      console.log('Save requested by the embed', documentBytes);
    }

    if (type === 'exit') {
      const documentBytes = Array.from(message);
      console.log('Exit requested by the embed', documentBytes);
    }

    if (type === 'change') {
      console.log('Document changed', message);
    }

    if (type === 'getData') {
      console.log('Current document bytes', message);
    }

    if (type === 'getThumbnail') {
      // null means that the document has no captured thumbnail.
      console.log('Captured thumbnail', message);
    }

    if (type === 'render') {
      const image = new Image();
      image.src = `data:image/png;base64,${message}`;
      document.body.append(image);
    }

    if (type === 'renderSVG') {
      const preview = document.createElement('div');
      preview.innerHTML = message;
      document.body.append(preview);
    }
  });

  butterfly.addEventListener('load', () => {
    sendToButterfly('getData');

    // Omit camera and size fields to render the current visible canvas view.
    sendToButterfly('render', {
      renderBackground: true,
    });

    // Set the camera explicitly to render from the document origin instead.
    sendToButterfly('render', {
      x: 0,
      y: 0,
      width: 600,
      height: 400,
      scale: 1,
      rotation: 0,
      padding: { top: 0, right: 0, bottom: 0, left: 0 },
      renderBackground: true,
    });
  });
</script>
```

Untuk memuat bita dokumen ke aplikasi yang disematkan, kirim larik nilai bita berikut.

```javascript
sendToButterfly('setData', documentBytes);
```

Tampilan disimpan terpisah dari bita dokumen. Untuk menyimpan dan memulihkan tampilan
kamera yang sama, minta `getViewState` dan simpan responsnya bersama bita dokumen. Kirim
keduanya ke `setData` saat memuat dokumen.

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Jika keduanya dikirim dalam satu pesan `setData`, tampilan diterapkan setelah
dokumen pengganti dimuat. Untuk menggeser tampilan aplikasi yang disematkan tanpa mengganti dokumen, gunakan
`setViewState`.

Untuk mengganti dokumen saat ini dengan dokumen kosong baru tanpa memuat ulang
iframe, kirim salah satu pesan berikut.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Peristiwa

Dengarkan peristiwa dengan `window.addEventListener('message', ...)`.

### save

> Peristiwa `save` dipicu saat pengguna mengeklik tombol simpan.

Parameter:

- `message` (tipe `List<int>`) berisi data dokumen.

### exit

> Peristiwa `exit` dipicu saat pengguna mengeklik tombol keluar.

Parameter:

- `message` (tipe `List<int>`) berisi data dokumen.

### change

> Peristiwa `change` dipicu saat pengguna mengubah dokumen.

Parameter:

- `message` (tipe `List<int>`) berisi data dokumen.

### viewChange

> Peristiwa `viewChange` dipicu setelah posisi, zum, atau rotasi kamera berubah. Selama tampilan bergerak, pengiriman peristiwa ditunda hingga perubahan mereda.

Parameter:

- `message` (tipe `Object`) berisi `{ x, y, zoom, rotation }` untuk tampilan saat ini.

## Metode

Panggil metode dengan `iframe.contentWindow.postMessage(...)`. Metode yang mengembalikan
data akan mengirim balasan dengan `type` yang sama.

### getData

> Metode `getData` mengembalikan data dokumen.

Tanpa parameter.
Nilai kembalian: `List<int>`

### getViewState

> Metode `getViewState` mengembalikan tampilan kamera saat ini.

Tanpa parameter.
Nilai kembalian: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Metode `setViewState` menggerakkan kamera saat ini tanpa mengubah dokumen.

Parameter:

- `viewState` (tipe `Object`) berisi `{ x, y, zoom, rotation }`. Semua kolom wajib diisi dengan bilangan berhingga. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Metode `getThumbnail` mengembalikan gambar mini yang sudah diambil dari dokumen tanpa merender kanvas.

Berikan `"png"` atau `{ format: "png" }` untuk menerima PNG dengan pengodean Base64. Berikan
`"svg"` atau `{ format: "svg" }` untuk menerima SVG yang berisi PNG yang sudah diambil.
SVG ini membungkus gambar raster dan bukan hasil render vektor. Jika dokumen belum memiliki
gambar mini, responsnya adalah `null`. Gunakan `render` atau `renderSVG` untuk
mengekspor tampilan kanvas saat ini.

Nilai kembalian: `String | null`

### setData

> Metode `setData` mengganti dokumen atau membuat dokumen kosong baru jika diberi nilai `null`.

Parameter:

- `data` (tipe `List<int> | { data: List<int>, viewState?: Object } | null`) berisi bita dokumen, objek berisi bita beserta tampilan kamera opsional, atau `null` untuk mengatur ulang dokumen. Jika status tampilan tidak valid, Butterfly mengembalikan pesan `error` dan mempertahankan dokumen saat ini.

### reset

> Metode `reset` mengganti dokumen saat ini dengan dokumen kosong baru.

Tanpa parameter.

### render

> Metode `render` merender dokumen menjadi gambar PNG.

Semua parameter bersifat opsional. Jika parameter kamera atau ukuran tidak diberikan, Butterfly
mengekspor tampilan kanvas yang sedang terlihat. Untuk mengekspor dari titik asal dokumen,
atur `x: 0`, `y: 0`, `scale: 1`, dan `rotation: 0` beserta ukuran
keluaran yang diinginkan.

Jarak dalam memperbesar ukuran keluaran. Lebar akhirnya adalah `width + left + right`
dan tinggi akhirnya adalah `height + top + bottom`.

Untuk `render` maupun `renderSVG`, gunakan bilangan berhingga untuk pengaturan kamera,
ukuran, dan jarak dalam. Lebar, tinggi, dan skala harus lebih besar dari nol.
Opsi yang tidak valid atau render yang gagal akan menghasilkan peristiwa `error`. `message.method` menunjukkan perintahnya
dan `message.message` menjelaskan masalahnya.

Parameter:

| Parameter          | Jenis     | Bawaan                        | Deskripsi                                                                                                     |
| ------------------ | --------- | ----------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Koordinat x tampilan saat ini | Posisi x tampilan yang diekspor dalam koordinat dokumen.                                      |
| `y`                | `Number`  | Koordinat y tampilan saat ini | Posisi y tampilan yang diekspor dalam koordinat dokumen.                                      |
| `width`            | `Number`  | Lebar area tampilan saat ini  | Lebar keluaran dalam piksel.                                                                  |
| `height`           | `Number`  | Tinggi area tampilan saat ini | Tinggi keluaran dalam piksel.                                                                 |
| `scale`            | `Number`  | Zum saat ini                  | Tingkat zum kamera untuk ekspor.                                                              |
| `rotation`         | `Number`  | Rotasi saat ini               | Rotasi kamera dalam radian.                                                                   |
| `padding`          | `Object`  | Semua sisi `0`                | Piksel tambahan pada keluaran yang diatur melalui kolom `top`, `right`, `bottom`, dan `left`. |
| `renderBackground` | `Boolean` | `true`                        | Menentukan apakah latar belakang dokumen disertakan.                                          |

Nilai kembalian berupa `String` (gambar dengan pengodean Base64).

### renderSVG

> Metode `renderSVG` merender dokumen menjadi gambar SVG.

Parameter tampilan opsionalnya sama dengan `render`. Jika diabaikan, yang diekspor adalah tampilan kanvas saat ini.
Jika kamera diatur secara eksplisit ke transformasi identitas, ekspor dimulai
dari titik asal dokumen.

Parameter:

| Parameter          | Jenis     | Bawaan                        | Deskripsi                                                                                                     |
| ------------------ | --------- | ----------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Koordinat x tampilan saat ini | Posisi x tampilan yang diekspor dalam koordinat dokumen.                                      |
| `y`                | `Number`  | Koordinat y tampilan saat ini | Posisi y tampilan yang diekspor dalam koordinat dokumen.                                      |
| `width`            | `Number`  | Lebar area tampilan saat ini  | Lebar keluaran dalam piksel.                                                                  |
| `height`           | `Number`  | Tinggi area tampilan saat ini | Tinggi keluaran dalam piksel.                                                                 |
| `scale`            | `Number`  | Zum saat ini                  | Tingkat zum kamera untuk ekspor.                                                              |
| `rotation`         | `Number`  | Rotasi saat ini               | Rotasi kamera dalam radian.                                                                   |
| `padding`          | `Object`  | Semua sisi `0`                | Piksel tambahan pada keluaran yang diatur melalui kolom `top`, `right`, `bottom`, dan `left`. |
| `renderBackground` | `Boolean` | `true`                        | Menentukan apakah latar belakang dokumen disertakan.                                          |

Nilai kembalian: `String` (SVG)

---
title: Yerleştirme
---

Yerleştirme işlemi, uygulamayı web sitenize dahil etmenin basit bir yoludur.
Aşağıdaki kodu web sitenize ekleyin:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Şeçenekler

| Seçenek    | Tür                                                                                           | Varsayılan | Tanım                                                                                                                                                             |
| ---------- | --------------------------------------------------------------------------------------------- | ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true       | Kaydetmeyi etkinleştirin. Eğer devre dışı bırakılırsa, yalnızca bir çıkış düğmesi gösterilir                                                      |
| editable   | Boolean (true, false)                                                      | true       | Düzenlemeyi etkinleştir. Eğer devre dışı bırakılırsa, belge salt okunur olur                                                                      |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled    | Tam ekran davranışını ayarlayın. Gömülü uygulama tarayıcının veya sistemin tam ekran moduna kendiliğinden geçmez.                 |
| language   | String (..., system, user) | user       | Belge dili. Eğer sistem ise, dil tarayıcıdan algılanacaktır. Eğer kullanıcı ise, dil kullanıcıların tercihine göre ayarlanacaktır |
| fileName   | String                                                                                        |            | Bu dosya adını gömülü uygulamanın başlığında gösterir. Yalnızca görünümü etkiler, belgenin üst verilerini değiştirmez.            |

### Tam ekran modları

| Değer         | Başlangıç düzeni | Aç/kapat | Tarayıcı veya sistem tam ekranı |
| ------------- | ---------------- | -------- | ------------------------------- |
| enabled       | Normal           | Evet     | Kullanıcı etkinleştirdiğinde    |
| layoutOnly    | Normal           | Evet     | Asla                            |
| startInLayout | Tam ekran        | Evet     | Asla                            |
| forced        | Tam ekran        | Hayır    | Asla                            |
| disabled      | Normal           | Hayır    | Asla                            |

## Mesajlaşma

Gömülü uygulama tarayıcının `postMessage` olaylarını kullanır. Yalnızca doğrudan üst pencere komut gönderebilir. Butterfly üst pencerenin HTTP(S) kaynağını yönlendiren sayfa bilgisinden belirleyip sabitler. Bu bilgi yoksa üst pencereden gelen ilk tanınan komutun kaynağını kullanır.
Başka pencerelerden veya değişen kaynaklardan gelen iletiler yok sayılır.

Tarayıcı yönlendiren sayfa bilgisini iletmiyorsa bildirimleri etkinleştirmek için düzenleyici yüklendiğinde `getViewState` gibi bir komut gönderin. Dosya tabanlı bir Joplin panelinin kaynağı da opak olabilir. Bu durumda kaynak `"null"` olarak bildirilir. Butterfly bu kaynağı yalnızca daha önce bir HTTP(S) kaynağı sabitlenmemişse kabul eder. Tarayıcı opak bir kaynağı adıyla hedefleyemediği için bu durumda belge verileri dahil tüm yanıtlar `*` hedef kaynağıyla doğrudan üst pencereye gönderilir.

iframe’e ileti göndermek için `iframe.contentWindow.postMessage({ type, message }, origin)` kullanın. Butterfly, üst pencereye aynı yapıda iletiler gönderir: `{ type: string, message?: unknown }`.

iframe’e ileti gönderen ve ondan gelen iletileri dinleyen canlı bir sayfa için [gömme örneğine](/community/embed-example/) bakın.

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

Belgeyi gömülü uygulamaya yüklemek için bayt değerlerini bir dizi olarak gönderin.

```javascript
sendToButterfly('setData', documentBytes);
```

Görünüm, belgenin baytlarından ayrı tutulur. Aynı kamera görünümünü kaydedip geri yüklemek için `getViewState` yöntemini çağırın ve yanıtı belge baytlarıyla birlikte saklayın. Belgeyi yüklerken ikisini de `setData` yöntemine iletin.

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

İkisini tek bir `setData` iletisiyle gönderirseniz görünüm yeni belge yüklendikten sonra uygulanır. Belgeyi değiştirmeden gömülü uygulamanın görünümünü taşımak için `setViewState` kullanın.

iframe’i yeniden yüklemeden geçerli belgenin yerine yeni ve boş bir belge açmak için aşağıdaki iletilerden birini gönderin.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Etkinlikler

Olayları `window.addEventListener('message', ...)` ile dinleyin.

### save

> Kullanıcı kaydet düğmesine tıkladığında `save` olayı gönderilir.

Parametreler:

- `message` (tür: `List<int>`): Belge verileri.

### exit

> Kullanıcı çıkış düğmesine tıkladığında `exit` olayı gönderilir.

Parametreler:

- `message` (tür: `List<int>`): Belge verileri.

### change

> Kullanıcı belgeyi değiştirdiğinde `change` olayı gönderilir.

Parametreler:

- `message` (tür: `List<int>`): Belge verileri.

### viewChange

> Kameranın konumu, yakınlaştırma düzeyi veya açısı değiştiğinde `viewChange` olayı gönderilir. Görünüm hareket ederken art arda gelen olaylar birleştirilir.

Parametreler:

- `message` (tür: `Object`): Geçerli görünüm için `{ x, y, zoom, rotation }`.

## Yöntemler

Yöntemleri `iframe.contentWindow.postMessage(...)` ile çağırın. Veri döndüren yöntemler, yanıt olarak aynı `type` değerini taşıyan bir ileti gönderir.

### getData

> `getData` yöntemi belgenin verilerini döndürür.

Tür
Dönüş değeri: `List<int>`

### getViewState

> `getViewState` yöntemi geçerli kamera görünümünü döndürür.

Tür
Dönüş değeri: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` yöntemi belgeyi değiştirmeden kamerayı taşır.

Parametreler:

- `viewState` (tür: `Object`): `{ x, y, zoom, rotation }`. Tüm alanlar zorunludur ve sonlu sayılar içermelidir. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` yöntemi tuvali yeniden işlemeden belgenin kayıtlı küçük resmini döndürür.

Base64 ile kodlanmış bir PNG almak için `"png"` veya `{ format: "png" }` gönderin. Kayıtlı PNG’yi içeren bir SVG almak için `"svg"` veya `{ format: "svg" }` gönderin.
Bu SVG, piksel tabanlı bir görüntüyü kapsar. Görüntüyü vektörlere dönüştürmez. Belgenin kayıtlı küçük resmi yoksa yanıt `null` olur. Tuvalin geçerli görünümünü dışa aktarmak için `render` veya `renderSVG` kullanın.

Dönüş değeri: `String | null`

### setData

> `setData` yöntemi belgeyi değiştirir. `null` ile çağrıldığında yeni ve boş bir belge oluşturur.

Parametreler:

- `data` (tür: `List<int> | { data: List<int>, viewState?: Object } | null`): Belge baytları, baytlarla birlikte isteğe bağlı bir kamera görünümü içeren nesne veya sıfırlamak için `null`. Geçersiz bir görünüm durumu `error` iletisi döndürür ve geçerli belgeyi değiştirmez.

### reset

> `reset` yöntemi geçerli belgenin yerine yeni ve boş bir belge açar.

Tür

### render

> `render` yöntemi belgeyi PNG görüntüsüne dönüştürür.

Tüm parametreler isteğe bağlıdır. Kamera veya boyut parametreleri verilmezse Butterfly tuvalin o anda görünen kısmını dışa aktarır. Belgenin başlangıç noktasından dışa aktarmak için istediğiniz çıktı boyutuyla birlikte `x: 0`, `y: 0`, `scale: 1` ve `rotation: 0` değerlerini kullanın.

Kenar boşlukları çıktıyı büyütür. Son genişlik `width + left + right`, son yükseklik ise `height + top + bottom` olur.

Hem `render` hem de `renderSVG` için kamera ayarları, boyutlar ve kenar boşluklarında sonlu sayılar kullanın. Genişlik, yükseklik ve ölçek sıfırdan büyük olmalıdır.
Geçersiz seçenekler veya görüntünün oluşturulamaması `error` olayıyla bildirilir. `message.method` komutu belirtir, `message.message` ise sorunu açıklar.

Parametreler:

| Parametre          | Tür       | Varsayılan                          | Tanım                                                                                     |
| ------------------ | --------- | ----------------------------------- | ----------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Geçerli görünümün x koordinatı      | Dışa aktarılan görünümün belgedeki x konumu.                              |
| `y`                | `Number`  | Geçerli görünümün y koordinatı      | Dışa aktarılan görünümün belgedeki y konumu.                              |
| `width`            | `Number`  | Geçerli görünüm alanının genişliği  | Piksel cinsinden çıktı genişliği.                                         |
| `height`           | `Number`  | Geçerli görünüm alanının yüksekliği | Piksel cinsinden çıktı yüksekliği.                                        |
| `scale`            | `Number`  | Geçerli yakınlaştırma düzeyi        | Dışa aktarımda kullanılan kamera yakınlaştırma düzeyi.                    |
| `rotation`         | `Number`  | Geçerli döndürme açısı              | Kameranın radyan cinsinden dönme açısı.                                   |
| `padding`          | `Object`  | Tüm kenarlar `0`                    | `top`, `right`, `bottom` ve `left` alanlarıyla çıktıya eklenen pikseller. |
| `renderBackground` | `Boolean` | `true`                              | Belge arka planının eklenip eklenmeyeceği.                                |

Dönüş değeri: `String` (Base64 ile kodlanmış görüntü)

### renderSVG

> `renderSVG` yöntemi belgeyi SVG görüntüsüne dönüştürür.

`render` ile aynı isteğe bağlı görünüm parametrelerini kabul eder. Parametreleri belirtmezseniz tuvalin görünen kısmı dışa aktarılır. Kamerayı dönüşüm uygulanmayacak şekilde ayarlarsanız dışa aktarım belgenin başlangıç noktasından başlar.

Parametreler:

| Parametre          | Tür       | Varsayılan                          | Tanım                                                                                     |
| ------------------ | --------- | ----------------------------------- | ----------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Geçerli görünümün x koordinatı      | Dışa aktarılan görünümün belgedeki x konumu.                              |
| `y`                | `Number`  | Geçerli görünümün y koordinatı      | Dışa aktarılan görünümün belgedeki y konumu.                              |
| `width`            | `Number`  | Geçerli görünüm alanının genişliği  | Piksel cinsinden çıktı genişliği.                                         |
| `height`           | `Number`  | Geçerli görünüm alanının yüksekliği | Piksel cinsinden çıktı yüksekliği.                                        |
| `scale`            | `Number`  | Geçerli yakınlaştırma düzeyi        | Dışa aktarımda kullanılan kamera yakınlaştırma düzeyi.                    |
| `rotation`         | `Number`  | Geçerli döndürme açısı              | Kameranın radyan cinsinden dönme açısı.                                   |
| `padding`          | `Object`  | Tüm kenarlar `0`                    | `top`, `right`, `bottom` ve `left` alanlarıyla çıktıya eklenen pikseller. |
| `renderBackground` | `Boolean` | `true`                              | Belge arka planının eklenip eklenmeyeceği.                                |

Dönüş değeri: `String` (SVG)

---
title: Çizgiler ve dolgular
---

Boyama ayarları, çizginin veya dolgunun nasıl görüneceğini belirler. [Kalem](../tools/pen/), [Şekil](../tools/shape/) ve [Çokgen](../tools/polygon/) araçlarında çizgiler ve varsa dolgular için boyama ayarları bulunur. Aracın özelliklerini açın ve boyama denetiminden Düz renk, Renk geçişi, Görsel veya SVG seçeneğini belirleyin.

## Düz renk {#solid-color}

Çizginin veya dolgunun tamamında tek bir renk kullanın. Rengi [renk seçiciyle](../colors/) seçin. Kapalı bir alan oluşturabilen araçlarda başlangıç dolgusu şeffaf düz renktir.

| Özellik  | Varsayılan                                | Tanım                                                                                                                          |
| -------- | ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Renk     | Çizgiler için siyah, dolgular için şeffaf | Boyanan alanın rengi.                                                                                          |
| Şefaflık | Çizgiler için 255, dolgular için 0        | Tamamen şeffaf (`0`) ile tamamen opak (`255`) arasındaki opaklık değeri. |
| Bulanık  | 0                                         | Boyanan alanın kenarını yumuşatır.                                                                             |

## Renk geçişi

Renk durakları arasında doğrusal veya radyal geçiş oluşturur. Mevcut boyamayı renk geçişine dönüştürdüğünüzde ilk durakta mevcut renk ve alfa değeri kullanılır. Genel **Alfa** kaydırıcısı tüm durakların alfa değerini değiştirir. Durakları ayrı ayrı da düzenleyebilirsiniz.

| Özellik        | Varsayılan                                                    | Tanım                                                                                                                                |
| -------------- | ------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Renk durakları | `0` konumunda siyah, `1` konumunda beyaz                      | Her durağın bir konum, renk ve alfa değeri vardır. Konum değeri rengin nerede görüneceğini belirler. |
| Şefaflık       | Yeni opak çizgi için 255, şeffaf dolgudan dönüştürüldüğünde 0 | Tüm durakların opaklığını `0` ile `255` arasında değiştirir.                                                         |
| Bulanık        | `0`                                                           | Boyanan kenarı yumuşatır.                                                                                            |

### Doğrusal renk geçişi

Başlangıç ve bitiş konumları renk geçişinin eksenini belirler. Koordinatlar boyanan öğeye göredir. `(0, 0)` sol üst köşeyi, `(1, 1)` sağ alt köşeyi gösterir.

| Özellik | Varsayılan | Tanım                                             |
| ------- | ---------- | ------------------------------------------------- |
| Başlat  | `(0, 0)`   | Renk geçişi ekseninin başlangıcı. |
| Bitiş   | `(1, 0)`   | Renk geçişi ekseninin sonu.       |

### Radyal renk geçişi

Radyal renk geçişi içteki bir noktadan dıştaki çembere doğru yayılır. Konumlar boyanan öğeye, yarıçaplar ise öğeyi çevreleyen dikdörtgenin köşegen uzunluğunun yarısına göre belirlenir.

| Özellik       | Varsayılan                | Tanım                                                                                  |
| ------------- | ------------------------- | -------------------------------------------------------------------------------------- |
| Orta          | `(0.5, 0.5)`              | Öğenin sınırlarına göre dış çemberin merkezi.                          |
| Yarıçap       | `0.5`                     | Dış çemberin yarıçapı.                                                 |
| Odak noktası  | Kapalı, merkez kullanılır | İçteki başlangıç noktasını merkezden uzaklaştırmak için etkinleştirin. |
| Odak yarıçapı | `0`                       | Odak noktası etkinken iç çemberin yarıçapı.                            |

## Görsel ve SVG ile boyama

Boyama kaynağı olarak içe aktarılmış bir piksel tabanlı görsel veya SVG kullanın. **Görsel** veya **SVG** seçeneğini belirleyip boyama denetimlerindeki **İçe Aktar** düğmesiyle bir dosya seçin. Kaynak belgeyle birlikte saklanır.

| Özellik   | Varsayılan | Tanım                                                                                                                        |
| --------- | ---------- | ---------------------------------------------------------------------------------------------------------------------------- |
| Kaynak    | Yok        | Boyanan alanda kullanılacak görsel veya SVG.                                                                 |
| Renk tonu | Beyaz      | Renk filtresi. Alfa değeri en yüksek düzeydeyken beyaz renk kaynağın özgün renklerini korur. |
| Şefaflık  | 255        | Renklendirilen kaynağın `0` ile `255` arasındaki opaklık değeri.                                             |
| Ölçek     | `0.25`     | Boyanan alandaki kaynak desenin boyutu.                                                                      |
| Bulanık   | `0`        | Boyanan kenarı yumuşatır.                                                                                    |

Bir görseli veya SVG’yi tuvale ayrı bir öğe olarak yerleştirmek için [İçe aktarma](../importing/) bölümüne bakın. Dikdörtgen bir alanı çizgili veya noktalı desenle kaplamak için [Doku aracını](../tools/texture/) kullanın. Sayfanın tamamına uygulanan desenler [Arka plan](../background/) bölümünden ayarlanır.

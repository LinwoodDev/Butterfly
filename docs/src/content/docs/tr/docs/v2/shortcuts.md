---
title: Kısayollar
---

Kısayollar, belirli girişleri düzenleyicideki eylemlere bağlamanızı sağlar.

## Kısayolları ayarlama {#configure}

Başlamak için `Ayarlar` → `Girişler` bölümüne gidin ve yapılandırmak istediğiniz giriş yöntemini seçin. Örneğin `Fare`, `Dokunma`, `Klavye` veya `Dijital kalem`. Ayarlanabilir girişlerin ve bunlara atanmış eylemlerin listesini görürsünüz.

Bu eylemler [araç etkinleştiricileri](#tool-activators) ve [belge eylemleri](#document-actions) olarak ikiye ayrılır.

**Not:** İki veya üç kez dokunma kısayolu atadığınızda ilgili fare düğmesinden, dokunmatik ekrandan veya kalemden gelen normal işaretçi girişleri kısa süreliğine bekletilir. Kısa bir tek dokunuş, parmağınızı kaldırdıktan 500 ms sonra işlenir. Başlangıç konumundan 18 mantıksal pikselden fazla uzaklaşırsanız bekletilen giriş hemen işlenir. Böylece çizime başlamak için dokunma süresinin dolmasını beklemezsiniz. Bu beklemeyi kaldırmak için ilgili girişin iki kısayolunu da `Yok` olarak ayarlayın. Klavye tuşlarını basılı tutma ve iki veya üç parmakla dokunma kısayolları bu beklemeye neden olmaz.

## Araçları etkinleştirme {#tool-activators}

Hangi girişin hangi aracı etkinleştireceğini değiştirerek denetimleri özelleştirebilirsiniz.

**Not:** Seç, Etiket ve Alan gibi bazı araçlar seçiliyken araç etkinleştiricileri devre dışı kalır.

- `Yok`: Bu giriş kullanıldığında hiçbir şey olmaz.
- `Etkin araç`: Giriş, araç çubuğunda o anda seçili aracı kullanır.
- `El aracı`: Giriş, tuvalde gezinebilmeniz için el aracını [geçici araç](../tools#temporary-tools) olarak kullanır.
- `Ön ayarlar`: Araç çubuğundan bağımsız olarak [geçici araç](../tools#temporary-tools) şeklinde kullanmak üzere temel paketten veya bir kullanıcı paketinden araç ön ayarı seçin. Kısayol etiketlerinde önce aracın, ardından paketin adı görünür. Ayarlarda yalnızca paket ve ön ayar yolu saklandığından ön ayardaki değişiklikler girişe de yansır.
- `Araç çubuğundaki belirli araç`: Giriş, araç çubuğunda belirttiğiniz konumdaki aracı [geçici araç](../tools#temporary-tools) olarak kullanır. Konumlar soldan başlayarak sayılır. Örneğin `1` yazarsanız en soldaki araç seçilir. Konumların nasıl numaralandırıldığını aşağıdaki ekran görüntüsünde görebilirsiniz. Araçların sırasını değiştirmek için [Araç çubuğunu özelleştirme](../intro/#customizing-the-toolbar) bölümüne bakın.

![Numaralandırılmış araç çubuğu](toolbar_numbered.png)

## Belge işlemleri {#document-actions}

- `Yok`: Hiçbir şey olmaz.
- `Uzun basma`: [Bağlam menüsünü](../context_menu) açar.
- `Ara`: Belgede sayfa ve araç arar.
- `Geri al`: [Geri al aracını](../tools/undo) çalıştırır.
- `Yinele`: [Yinele aracını](../tools/redo) çalıştırır.
- `Arka plan`: [Arka plan penceresini](../background) açar.
- `Kaydet`: Belgenin geçerli durumunu kaydeder.
- `Yolu değiştir`: Belgenin [veri dizinindeki](../storage/#data-directory) `Documents` klasörüne göre kayıt konumunu değiştirir.
- `Yakınlaştır`: Tuvali geçerli konumda yakınlaştırır. [Kamera](../utilities/#camera) bölümüne bakın.
- `Uzaklaştır`: Tuvali geçerli konumda uzaklaştırır. [Kamera](../utilities/#camera) bölümüne bakın.
- `Sola döndür`: Tuvali saat yönünün tersine döndürür. [Kamera](../utilities/#camera) bölümüne bakın.
- `Sağa döndür`: Tuvali saat yönünde döndürür. [Kamera](../utilities/#camera) bölümüne bakın.
- `Tam ekran`: [Tam ekran](../tools/full_screen) modunu açar veya kapatır.
- `Arayüzü gizle`: Tuval dışındaki her şeyi gizler. Bu görünümden çıkmak için sağ alttaki `Çıkış` düğmesine tıklayın.
- `Sonraki sayfa`: Sonraki [sayfaya](../pages) gider.
- `Önceki sayfa`: Önceki [sayfaya](../pages) gider.
- `Tümünü seç`: Tuvaldeki tüm öğeleri seçer.
- `Yapıştır`: Pano içeriğini yapıştırır.
- `Araç 1-10`: Araç çubuğunda belirtilen konumdaki aracı etkinleştirir.

Tuvali döndürme ve yakınlaştırma adımlarını `Ayarlar` → `Davranışlar` bölümünden değiştirebilirsiniz.

---

## Fare

### Fare ayarları

|                     Özellik | Varsayılan | Tanım                                                                                       |
| --------------------------: | :--------: | :------------------------------------------------------------------------------------------ |
| Çizim yaparken imleci gizle |    true    | Çizim sırasında fare işaretçisini gizleyerek çizginizin görünmesini sağlar. |

### Fare kısayolları

**Araçları etkinleştirme**:

- `Sol`: Farenin sol düğmesi basılıyken. Varsayılan değer `Etkin araç`tır.
- `Orta`: Fare tekerleği basılıyken. Varsayılan değer `El aracı`dır.
- `Sağ`: Farenin sağ düğmesi basılıyken. Varsayılan değer `Araç çubuğu konumu 2`dir.
- `Geri`: Bazı farelerin yanındaki dördüncü düğmeye tıkladığınızda.
- `İleri`: Bazı farelerin yanındaki beşinci düğmeye tıkladığınızda.

**Belge işlemleri**:

_Varsayılan olarak farenin tüm belge eylemleri `Yok` olarak ayarlanır._

- `Çift sol`: Farenin sol düğmesine iki kez tıklama
- `Üçlü sol`: Farenin sol düğmesine üç kez tıklama
- `Çift orta`: Fare tekerleğine iki kez tıklama
- `Üçlü orta`: Fare tekerleğine üç kez tıklama
- `Çift sağ`: Farenin sağ düğmesine iki kez tıklama
- `Üçlü sağ`: Farenin sağ düğmesine üç kez tıklama
- `Çift geri`: Bazı farelerin yanındaki dördüncü düğmeye iki kez tıklama
- `Üçlü geri`: Bazı farelerin yanındaki dördüncü düğmeye üç kez tıklama
- `Çift ileri`: Bazı farelerin yanındaki beşinci düğmeye iki kez tıklama
- `Üçlü ileri`: Bazı farelerin yanındaki beşinci düğmeye üç kez tıklama

## Dokunma

### Dokunma ayarları

|           Özellik | Varsayılan | Tanım                                                                                                            |
| ----------------: | :--------: | :--------------------------------------------------------------------------------------------------------------- |
| Giriş hareketleri |    true    | Çizim aracı seçiliyken bile dokunma hareketleriyle tuvali taşıyabilir ve yakınlaştırabilirsiniz. |
|      Eylemle taşı |    true    | Çoklu dokunma hareketleriyle not içeriği yerine tuvali hareket ettirmenizi sağlar.               |

### Dokunma kısayolları

**Araçları etkinleştirme**:

- `Dokunma`: Ekrana dokunduğunuzda. Varsayılan değer `Etkin araç`tır.

**Belge işlemleri**:

_Varsayılan olarak dokunmayla ilgili tüm belge eylemleri `Yok` olarak ayarlanır._

- `Çift basma eylemi`: İki kez dokunma
- `Üçlü basma eylemi`: Üç kez dokunma
- `İki parmakla dokunma`: İki parmakla aynı anda dokunma
- `Üç parmakla dokunma`: Üç parmakla aynı anda dokunma

## Klavye {#keyboard}

**Ayarlar → Girişler → Klavye** bölümünde araç etkinleştiricileri için **Basılı tutma kısayolları**, belge eylemleri için **Genel** ve **Proje**, [etiket biçimlendirme](#editing-a-label) için **Etiket** seçeneklerini kullanın.

Bir eylem seçip yeni tuş birleşimine basın. Bu birleşim başka bir eyleme atanmışsa önce o atamayı değiştirin. Varsayılana dönmek için sıfırlama düğmesini kullanın.
Güncellemeden sonra yeni bir varsayılan kısayol kayıtlı özel kısayolunuzla çakışırsa özel kısayolunuz çalışmaya devam eder. Klavye ayarları çakışan iki eylemi de gösterir.

### Basılı tutma kısayolları

_Varsayılan bir yapılandırma yoktur. **Araç etkinleştiricilerine** istediğiniz tuşları atayabilirsiniz._

### Genel

- `Ctrl` + `N`: Yeni dosya
- `Ctrl` + `Shift` + `N`: Şablondan oluştur
- `Ctrl` + `Shift` + `S`: Dışa Aktar
- `Ctrl` + `Shift` + `E`: Metin olarak dışa aktar
- `Ctrl` + `Alt` + `Shift` + `E`: Görsel olarak dışa aktar
- `Ctrl` + `Shift` + `P`: PDF olarak dışa aktar
- `Ctrl` + `Alt` + `E`: SVG olarak dışa aktar
- `Ctrl` + `Alt` + `P`: Paketleri aç
- `Ctrl` + `Alt` + `S`: Ayarları aç
- `Escape`: Çıkış

### Proje

- `Ctrl` + `K`: Aramayı aç
- `Ctrl` + `Z`: Geri al
- `Ctrl` + `Y`: Yinele
- `Ctrl` + `Shift` + `B`: Arka plan iletişim kutusunu aç
- `Ctrl` + `S`: Kaydet
- `Alt` + `S`: Yolu değiştir
- `Ctrl` + `+`: Yakınlaştır
- `Ctrl` + `-`: Uzaklaştır
- `Ctrl` + `Shift` + `Left`: Sola döndür
- `Ctrl` + `Shift` + `Right`: Sağa döndür
- `Shift` + `Space` tuşlarını basılı tutup fare veya kalemle sürükleyerek tuvali merkezi etrafında döndürün. Bu kısayolu Ayarlar → Girişler → Klavye → Proje bölümünden değiştirebilirsiniz.
- `F11`: Tam ekran
- `F12`: Arayüzü Gizle
- `Arrow Right`: Sonraki slayt
- `Arrow Left`: Önceki slayt
- `Page Down`: Sonraki sayfa
- `Page Up`: Önceki sayfa
- `Ctrl` + `Space`: Sunum modunu duraklat
- `Ctrl` + `A`: Tümünü seç
- `Ctrl` + `V`: Yapıştır
- `Ctrl` + (`1` - `0`): Araca geç

### Etiket düzenleme

Bu kısayollar etiket düzenlerken çalışır. macOS ve iOS’ta varsayılan etiket kısayollarında `Ctrl` yerine `Command` da kullanabilirsiniz.

| Kısayol                | Zengin metin | Markdown      |
| ---------------------- | ------------ | ------------- |
| `Ctrl` + `B`           | Kalın        | Kalın         |
| `Ctrl` + `I`           | Eğik         | Eğik          |
| `Ctrl` + `U`           | Alt Çizgi    | —             |
| `Ctrl` + `Shift` + `X` | Üstü çizili  | Üstü çizili   |
| `Ctrl` + ters tırnak   | —            | Satır içi kod |
| `Ctrl` + `L`           | Sola hizala  | —             |
| `Ctrl` + `E`           | Orta         | —             |
| `Ctrl` + `R`           | Sağa hizala  | —             |
| `Ctrl` + `J`           | Yasla        | —             |

Biçimlendirmek için metni seçin veya yazmaya başlamadan önce bir kısayol kullanın. Markdown’da kısayol, seçimi biçimlendirme işaretleriyle çevreler veya imleci bu işaretlerin arasına yerleştirir.

## Kalem

### Dijital kalem ayarları

|                                 Özellik |                Değerler                | Tanım                                                                                                                                    |
| --------------------------------------: | :------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------- |
|                    Sadece kalem girdisi | Otomatik, Sürekli açık, Sürekli kapalı | Yalnızca kalemle çizim yapılmasına izin vererek elinizle veya fareyle yanlışlıkla iz bırakmanızı önler.                  |
| Yalnızca kalemle giriş düğmesini göster |               true, false              | Butterfly bir kalem algıladığında düzenleyicide yalnızca kalemle giriş için hızlı geçiş düğmesi gösterir.                |
|                         Basıncı yok say |          Asla, İlk, Her zaman          | Kalem basıncının çizgiyi etkileyip etkilemeyeceğini belirler ve bazı kalemlerdeki hatalı basınç ölçümlerini telafi eder. |

### Dijital kalem kısayolları

Varsayılan olarak dijital kalem şu **araç etkinleştiricileriyle** çalışır.

- `Dijital kalem`: Kalemi normal şekilde kullanma. Varsayılan değer `Etkin araç`tır.
- `Ters kalem`: Kalemi ters çevirerek kullanma. Varsayılan olarak temel paketteki yol silgisi ön ayarı kullanılır. Kayıtlı atamalar korunur.
- `Birinci`: Destekleniyorsa kalemin birincil düğmesi basılıyken. Varsayılan değer `Araç çubuğu konumu 3`tür (genellikle yol silgisi).
- `İkinci`: Destekleniyorsa kalemin ikincil düğmesi basılıyken. Varsayılan değer `Araç çubuğu konumu 2`dir.

_Varsayılan olarak dijital kalemin tüm **belge eylemleri** `Yok` olarak ayarlanır._

- `Çift kalem`: Kalemle iki kez dokunma
- `Üçlü kalem`: Kalemle üç kez dokunma
- `Çift ters kalem`: Ters çevrilmiş kalemle iki kez dokunma
- `Üçlü ters kalem`: Ters çevrilmiş kalemle üç kez dokunma
- `Çift birinci`: Kalemin birincil düğmesini basılı tutarak iki kez dokunma
- `Üçlü birinci`: Kalemin birincil düğmesini basılı tutarak üç kez dokunma
- `Çift ikinci`: Kalemin ikincil düğmesini basılı tutarak iki kez dokunma
- `Üçlü ikinci`: Kalemin ikincil düğmesini basılı tutarak üç kez dokunma

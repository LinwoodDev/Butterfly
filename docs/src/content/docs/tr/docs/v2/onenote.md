---
title: Microsoft OneNote’tan içe aktarma
---

:::note
Bu özellik yalnızca Butterfly 2.6.0-beta.1 ve sonraki sürümlerde kullanılabilir.
:::

Butterfly, Microsoft OneNote bölümlerini ve paketlenmiş not defterlerini Butterfly belgelerine dönüştürebilir.

## Desteklenen dosya türleri

Butterfly şu OneNote biçimlerini destekler:

- `.one` — tek bir OneNote bölümü
- `.onepkg` — birden çok bölüm ve bölüm grubu içeren paketlenmiş bir OneNote not defteri

Not defterinin tamamını aktarmak için genellikle en uygun biçim `.onepkg` biçimidir. Yalnızca bir bölüm aktarmak istiyorsanız `.one` biçimini kullanın.

Butterfly şu anda tek başına bir `.onetoc2` dosyasını veya Web için OneNote’tan indirilen bir ZIP dosyasını doğrudan içe aktaramaz.

:::note
İçe aktarılan belgeyi inceleyene kadar özgün OneNote dosyalarını saklayın.
İçe aktarma sırasında biçim dönüştürüldüğü için bazı OneNote özellikleri Butterfly’da bire bir korunamayabilir.
:::

## OneNote masaüstü uygulamasından dışa aktarma

Aşağıdaki yönergeler, Microsoft 365 ve Microsoft Office’in güncel masaüstü sürümleriyle gelen Windows için OneNote masaüstü uygulamasını kapsar.

Dışa aktarmadan önce OneNote’un not defterini eşitlemeyi bitirmesini bekleyin. Bu adım, özellikle OneDrive veya SharePoint’te saklanan not defterleri için önemlidir.

### Not defterinin tamamını dışa aktarma

1. Not defterini OneNote masaüstü uygulamasında açın.
2. Sol üst köşeden **Dosya** seçeneğini belirleyin.
3. **Dışa Aktar** seçeneğini belirleyin.
4. **Geçerli Öğeyi Dışa Aktar** altında **Not Defteri** seçeneğini belirleyin.
5. **Biçim Seç** altında **OneNote Paketi (`*.onepkg`)** seçeneğini belirleyin.
6. **Dışa Aktar** seçeneğini belirleyin.
7. Yerel bir klasör seçin ve dışa aktarılacak dosya için bir ad girin.
8. **Kaydet** seçeneğini belirleyin.

Artık oluşturulan `.onepkg` dosyasını Butterfly’a aktarabilirsiniz.

Paket, not defterindeki bölümleri ve bölüm gruplarını içerir. Butterfly, içe aktarılan sayfaları adlandırırken ve düzenlerken bu yapıyı kullanır.

:::note
Kullanılabilir biçimler OneNote sürümüne göre değişebilir. **OneNote Paketi (`*.onepkg`)** seçeneği görünmüyorsa aşağıdaki yönergeleri izleyerek bölümleri ayrı ayrı `.one` dosyaları olarak dışa aktarın.
:::

### Tek bir bölümü dışa aktarma

1. Not defterini OneNote masaüstü uygulamasında açın.

2. Dışa aktarmak istediğiniz bölümü seçin.

3. **Dosya** seçeneğini belirleyin.

4. **Dışa Aktar** seçeneğini belirleyin.

5. **Geçerli Öğeyi Dışa Aktar** altında **Bölüm** seçeneğini belirleyin.

6. **Biçim Seç** altında **OneNote Bölümü (`*.one`)** seçeneğini belirleyin.

   OneNote sürümünüze bağlı olarak bu seçeneğin adı **OneNote 2010–2016 Bölümü (`*.one`)** olabilir.

7. **Dışa Aktar** seçeneğini belirleyin.

8. Yerel bir klasör seçin ve bölüm için bir ad girin.

9. **Kaydet** seçeneğini belirleyin.

Butterfly’a taşımak istediğiniz her bölüm için bu adımları tekrarlayın.

Bölümleri ayrı ayrı dışa aktardığınızda not defterinin tüm hiyerarşisi tek bir dosyada korunmaz. Her `.one` dosyası ayrı ayrı içe aktarılır.

### OneNote’tan içe aktarmak için PDF biçiminde dışa aktarmayın

OneNote’un dışa aktarma ekranında PDF ve XPS gibi biçimler de bulunur. Bu biçimler sayfaların görünümünü korur ancak özgün OneNote yapısını saklamaz.

Butterfly’ın metin, el yazısı, görsel, tablo ve ek gibi düzenlenebilir içerikleri dönüştürmesini istiyorsanız `.one` veya `.onepkg` biçimini seçin.

PDF’yi yalnızca OneNote sayfalarının düzenlenemeyen görsel bir kopyası yeterliyse içe aktarın.

## Diğer yöntem: Web için OneNote’tan not defteri indirme

Microsoft, Web için OneNote üzerinden de not defterlerini indirmenize olanak tanır.

Bu yöntem şu anda yalnızca kişisel OneDrive hesabında saklanan not defterlerinde kullanılabilir. İş veya okul OneDrive hesabında ya da SharePoint’te saklanan not defterlerinde kullanılamaz.

1. Tarayıcıda Web için OneNote’u açın.
2. Not defterleri listesinde istediğiniz not defterini bulun.
3. Not defterine sağ tıklayın.
4. **Not defterini dışa aktar** seçeneğini belirleyin.
5. Dışa aktarmayı onaylayın.
6. Not defterinin indirilmesini bekleyin.
7. İndirdiğiniz ZIP arşivini ayıklayın.

Ayıklanan not defterinde genellikle her bölüm için ayrı bir `.one` dosyası ve bir `.onetoc2` içindekiler dosyası bulunur.

Butterfly şu anda indirilen ZIP arşivini veya `.onetoc2` dosyasını doğrudan içe aktaramaz. Arşivdeki `.one` bölüm dosyalarını tek tek içe aktarın.

Not defterinin tamamını içe aktarırken hiyerarşisini olabildiğince korumak için varsa Windows masaüstü uygulamasındaki `.onepkg` biçiminde dışa aktarma seçeneğini kullanın.

## Dosyayı Butterfly’a aktarma

1. Butterfly’ı açın.
2. Mevcut bir Butterfly belgesini açın veya yeni bir belge oluşturun.
3. **Ekle** iletişim kutusunu açın.
4. **OneNote** seçeneğini belirleyin.
5. Dışa aktardığınız `.one` veya `.onepkg` dosyasını seçin.
6. Butterfly’ın dosyayı okuyup dönüştürmesini bekleyin.
7. Gömülü XPS çıktılarıyla ilgili iletişim kutuları açılırsa yönergeleri izleyin.
8. İçe aktarılan sayfaları inceleyin.

Bir `.one` dosyasından tek bir bölüm içe aktarılır. Bir `.onepkg` dosyası birden fazla bölüm ve bölüm grubu içerebilir.

Butterfly, desteklenen her OneNote sayfası için bir sayfa oluşturur ve aşağıdakiler dâhil olmak üzere desteklediği içerikleri korumaya çalışır:

- Metin ve temel zengin metin biçimlendirmesi
- El yazısı ve kalem çizgileri
- Görseller
- Tablolar
- Ekli dosyalar
- XPS verileri PDF’ye dönüştürülebilen belge çıktılarının sayfaları

Bölüm ve bölüm grubu adları, Butterfly’a aktarılan sayfaların yollarında kullanılır.

## İçe aktarma sınırlamaları

OneNote ve Butterfly farklı belge modelleri kullanır. Bu nedenle her sayfanın görünümü bire bir korunamayabilir veya bazı öğeler düzenlenemeyebilir.

İçe aktardıktan sonra özellikle şunları kontrol edin:

- Metnin konumu ve satırlara nasıl bölündüğü
- Kullandığınız cihazda yüklü olmayan yazı tipleri
- Karmaşık biçimlendirme
- Tablolar ve iç içe geçmiş içerikler
- Denklemler ve nadiren kullanılan OneNote nesneleri
- Gömülü dosyalar
- Sayfa arka planları
- Yazdırılmış belgeler
- OneNote sayfaları arasındaki iç bağlantılar
- Parolayla korunan veya şifrelenen bölümler

Desteklenmeyen veya tanınmayan OneNote nesneleri atlanabilir. Ayrıştırma sırasında oluşan uyarılar da içe aktarılan belge veya sayfayla birlikte kaydedilebilir.

Büyük not defterlerini içe aktarmak biraz zaman alabilir. Çok sayıda görsel, ek veya belge çıktısı içeren not defterleri daha fazla bellek ve disk alanı da gerektirir.

## Belge çıktıları ve XPS dosyaları

OneNote, eklenen dosya çıktılarını XPS dosyaları olarak saklayabilir. Butterfly bu çıktıları PDF öğeleri olarak gösterdiği için önce XPS verilerinin PDF’ye dönüştürülmesi gerekir.

### Otomatik dönüştürme

Butterfly’ın yerel masaüstü uygulaması önce şu komutu çalıştırmayı dener:

```text
xpstopdf
```

Otomatik dönüştürmenin çalışması için `xpstopdf` yüklü olmalı ve sistemin `PATH` değişkeni aracılığıyla erişilebilir olmalıdır.

Komut bulunamazsa veya dönüştürme başarısız olursa Butterfly elle dönüştürme adımlarını gösterir.

Butterfly’ın web sürümünde otomatik XPS dönüştürme kullanılamaz.

### Elle dönüştürme

Butterfly bir XPS çıktısını elle dönüştürmenizi istediğinde şu adımları izleyin:

1. **Elle dönüştür** seçeneğini belirleyin.
2. **XPS’yi dışa aktar** seçeneğini belirleyin.
3. Dışa aktardığınız `.xps` dosyasını kolayca bulabileceğiniz bir yere kaydedin.
4. Başka bir uygulamayla XPS dosyasını PDF’ye dönüştürün.
5. Butterfly’a dönün.
6. **Dönüştürülen PDF’yi seç** düğmesine basın.
7. İlgili PDF dosyasını seçin.

Butterfly, içe aktarmaya devam etmeden önce seçtiğiniz dosyanın geçerli bir PDF olup olmadığını kontrol eder.

Dosya seçimini iptal ederseniz dönüştürme iletişim kutusuna dönersiniz. OneNote’tan içe aktarma işleminin tamamı iptal edilmez.

Şu seçenekleri de kullanabilirsiniz:

- **Bu dosyayı atla** — Yalnızca geçerli çıktıyı atlar.
- **Tüm XPS dosyalarını atla** — Kalan tüm XPS çıktılarını atlar ve not defterinin geri kalanını içe aktarır.
- **XPS’yi yeniden dışa aktar** — Geçerli XPS dosyasının bir kopyasını daha kaydeder.

Bir XPS çıktısını atladığınızda OneNote sayfası atlanmaz ve not defterinin geri kalanını içe aktarma işlemi devam eder. Yalnızca ilgili belge çıktısı atlanır.

:::caution[MuPDF ve OneNote XPS dosyaları]
MuPDF, OneNote tarafından oluşturulan veya gömülen XPS dosyalarını doğru işleyemez.

Bu dosyaları dönüştürmek için `mutool` dâhil MuPDF tabanlı araçları kullanmayın.
XPS’yi PDF’ye dönüştürmek için başka bir araç kullanın.
:::

Birden fazla OneNote çıktı sayfası aynı XPS belgesine başvuruyorsa Butterfly, aynı dönüştürme işlemini tekrar istemek yerine dönüştürülen PDF’yi yeniden kullanır.

## Sorun giderme

### Butterfly’da OneNote seçeneği yok

Kullandığınız Butterfly sürümünün OneNote’tan içe aktarmayı desteklediğinden emin olun. İçe aktarma aracı `.one` ve `.onepkg` uzantılı dosyaları kabul eder.

### OneNote’ta `.onepkg` biçimi yok

Kullanılabilir dışa aktarma biçimleri OneNote sürümüne ve hesap yapılandırmasına bağlıdır.

Bunun yerine her bölümü bir `.one` dosyası olarak dışa aktarın. Kişisel OneDrive not defterlerini Web için OneNote’tan da indirebilir, arşivi ayıklayabilir ve `.one` dosyalarını ayrı ayrı içe aktarabilirsiniz.

### Butterfly `xpstopdf` istiyor

Not defteri, XPS biçiminde saklanan bir veya daha fazla belge çıktısı içeriyor.

`xpstopdf` aracını yükleyip `PATH` üzerinden erişilebilir olduğundan emin olun veya elle dönüştürme adımlarını izleyin.

### Dönüştürülen PDF kabul edilmiyor

Özgün XPS dosyasını veya yalnızca adı değiştirilmiş bir dosyayı değil, dönüştürme sonucunda elde ettiğiniz PDF’yi seçtiğinizden emin olun.

Dosyanın uzantısını `.xps` yerine `.pdf` yapmak belgeyi dönüştürmez.

### İçe aktardıktan sonra bir çıktı eksik

XPS dönüştürme işlemi başarısız olmuş veya dosya atlanmış olabilir. Not defterini yeniden içe aktarın ve Butterfly dönüştürme iletişim kutusunu gösterdiğinde dönüştürülen PDF’yi seçin.

### Bazı içerikler eksik veya farklı biçimlendirilmiş

OneNote ayrıştırıcısı veya Butterfly’ın belge modeli ilgili nesneyi henüz desteklemiyor olabilir. Özgün OneNote not defterini saklayın ve içe aktarılan sonuçla karşılaştırın.

## Teşekkürler

Butterfly, OneNote’tan içe aktarma için Rust ile yazılmış açık kaynaklı Microsoft OneNote dosya ayrıştırıcısı [onenote.rs](https://github.com/msiemens/onenote.rs) tabanlı Dart ve Flutter bağlamalarını kullanır.

OneNote dosya biçimlerini çözümleyip bu biçimlere destek ekleyen Matthias Siemens’e ve `onenote.rs` projesine katkıda bulunan herkese özellikle teşekkür ederiz.
Bu proje olmadan Butterfly’da OneNote dosyalarını doğrudan içe aktarmak mümkün olmazdı.

`onenote.rs` bağımsız, açık kaynaklı bir projedir. Microsoft ile bağlantısı yoktur ve Microsoft tarafından onaylanmamıştır.

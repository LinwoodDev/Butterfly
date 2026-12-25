---
title: Ayarlar
---

Ana ekrandaki dişli düğmesinden veya bir belgedeki Butterfly menüsünden **Ayarlar** bölümünü açın. Bir ayarı adına göre bulmak için arama alanını kullanın. Birçok ayar sayfasında ilgili bölümü varsayılan değerlerine döndüren bir sıfırlama seçeneği de bulunur.

## Genel ve Kişiselleştirme

**Genel** bölümünde mevcut sürüm ile sürüm notları, destek, kaynak kodu ve proje bilgilerine yönlendiren bağlantılar gösterilir. **Kişiselleştirme** bölümünde uygulamanın temasını, tasarımını, dilini, arayüz yoğunluğunu, yüksek karşıtlık modunu ve desteklenen platformlarda sistem başlık çubuğunu ayarlayabilirsiniz.

Butterfly sürümünü, erişilebilen cihaz ve işletim sistemi bilgilerini ve bildirilen RAM miktarını kopyalamak için **Sistem bilgilerini kopyala** seçeneğini kullanın. **Hata bildir** ile bu bilgileri inceleyebilir ve GitHub formuna ekleyip eklemeyeceğinize karar verebilirsiniz. **İlgili günlük çıktısı** alanında sistem bilgileri, varsa geçerli hata ve yığın izi, ayrıca son beş dakikadaki en fazla üç uyarı veya hata yer alır. Uzun girdiler kısaltılır. GitHub’ı açmadan önce önizlemeden özel bilgilerinizi kaldırın. Bağlantı, eklenen bilgileri Linwood’a ve GitHub’a gönderir.

## Davranışlar

Butterfly’ın otomatik olarak veya bir gecikmeyle kaydetmesini, Kaydet düğmesini sürekli göstermesini ya da yalnızca elle kaydetmeye izin vermesini seçebilirsiniz. Gecikmeli otomatik kaydetmeyi seçerseniz gecikme süresini de buradan ayarlayın. Başlangıçta neyin açılacağını ve uygulamanın tam ekran başlayıp başlamayacağını da seçebilirsiniz.

Davranışlar altındaki **Belge durumları** sayfası, Butterfly’ın oturumlar arasında hangi düzenleyici ayarlarını hatırlayacağını belirler. Geçerli sayfayı, kamera konumunu, kilitleri, seçili aracı, gezgini, katmanları ve alanları hatırlayabilir. Bu görüntüleme ve düzenleme tercihleri belge içeriğinden ayrı tutulur.

**Otomatik küçük resim çerçeveleme**, **Kapatırken küçük resmi güncelle** özelliğinin son etkin sayfanın hangi kısmını yakalayacağını belirler. Varsayılan **Tüm sayfa içeriği** seçeneği görünür içeriğin tamamını küçük resme sığdırır. Ekranda bıraktığınız görünümü yakalamak için **Son görüntü alanı** seçeneğini belirleyin. Yeni belgelerde otomatik güncelleme başlangıçta etkindir. Küçük resmi elle oluşturduğunuzda o belge için otomatik güncelleme devre dışı kalır.

**İş birliği seçenekleri**, yeni [iş birliği oturumlarında](../collaboration/#collaboration-options) araç çubuğunun, sayfanın, alanın, imlecin ve canlı önizlemenin varsayılan davranışını belirler.

Diğer Davranışlar ayarları tuvalde gezinmeyi, görüntü oluşturmayı ve içe aktarılan içeriğin yerleşimini denetler. Örneğin **Sayfalara dağıt** sayfa tabanlı içe aktarmaları etkilerken **Görsel ölçeği** içe aktarılan görsellerin boyutunu değiştirir.

### Görsel önbelleği boyutu

**Ayarlar → Davranışlar → Görsel önbelleği boyutu**, Butterfly’ın görselleri önbelleğe almak için **açık belge başına** kullandığı bellek miktarını sınırlar. Daha büyük bir önbellek, çok sayıda görsel içeren notlarda kaydırmayı daha akıcı hâle getirebilir.

Varsayılan **Otomatik** seçeneği, sınırı cihazınızın bildirdiği RAM miktarına göre belirler. Bildirilen miktar, belirtilen kapasiteden biraz daha düşük olabilir.

| Tipik cihaz belleği   | Bildirilen RAM                  | Belge başına otomatik sınır |
| --------------------- | ------------------------------- | --------------------------: |
| 4 GB veya daha az     | 5 GiB altında                   |                     128 MiB |
| 6 GB                  | 5 GiB ve üzeri, 7 GiB altında   |                     192 MiB |
| 8 GB                  | 7 GiB ve üzeri, 10 GiB altında  |                     256 MiB |
| 12 GB                 | 10 GiB ve üzeri, 14 GiB altında |                     384 MiB |
| 16 GB veya daha fazla | 14 GiB veya daha fazla          |                     512 MiB |

Butterfly cihazın RAM miktarını algılayamazsa 128 MiB kullanır.

Kendi sınırınızı belirlemek için kaydırıcıyı sürükleyin veya MiB cinsinden kesin bir değer girin. **Genişletilmiş aralık** seçeneği, mevcut seçiminizi değiştirmeden kaydırıcıyla ulaşabileceğiniz üst değeri artırır. Önerilen sınıra dönmek için **Otomatik** seçeneğini, ardından **Kaydet** düğmesini seçin.

## Giriş ve Görünüm {#inputs-and-view}

**Giriş** bölümünde Fare, Dokunma, Klavye ve Kalem için ayrı sayfalar bulunur. Araçları etkinleştirmek ve belge işlemlerini gerçekleştirmek için kısayollar atayın, giriş hassasiyetini ayarlayın ve işaretçi testiyle giriş olaylarını inceleyin. Ayrıntılı denetimler için [Kısayollar](../shortcuts/) ve [Kalem desteği](../stylus-support/) bölümlerine bakın.

**Görünüm** bölümünden düzenleyicinin yerleşimini değiştirebilirsiniz. Yakınlaştırma denetimlerini, özellikler panelini, araç çubuğunun konumunu ve boyutunu, gezinme çubuğunu ve gezgin önizlemelerini ayarlayabilirsiniz. Ana ekran bölümünde dosya küçük resimlerini ve dosya uzantılarının gösterilip gösterilmeyeceğini ayarlayabilirsiniz. Bu ayarlar tüm belgelerin arayüzünü etkiler. [Yardımcı araçlardaki Kamera sekmesi](../utilities/#camera) ise geçerli belgenin görünümünü değiştirir.

**Kamera denetimleri** için **Mobilde geçici** (varsayılan), **Gizli**, **Geçici** veya **Her zaman** seçeneklerinden birini belirleyebilirsiniz. Geçici denetimler yakınlaştırma veya döndürme sırasında görünür ve beş saniye işlem yapılmadığında kaybolur. Denetimleri kullanırken veya bir değeri düzenlerken görünür kalırlar. Mobilde geçici seçeneği, büyük ekranlarda denetimleri her zaman görünür tutar. Görünüm bölümünde konumlarını, yerleşimlerini ve döndürme açısının nasıl gösterileceğini ayrı ayrı seçin.

## Veriler ve Bağlantılar {#data-and-connections}

**Veriler** bölümünde yedekleme ve veri dizini seçenekleri, şablon ve paket yönetimi, dosya dışa aktarma ve ayarları içe aktarma, dışa aktarma veya sıfırlama seçenekleri bulunur. Veri dizinini değiştirmeden önce Butterfly’ın belgeleri ve yeniden kullanılabilir kaynakları nerede sakladığını öğrenmek için [Depolama](../storage/#data-directory) bölümüne bakın.

**Bağlantılar** bölümünde, desteklenen platformların yerel uygulamalarında harici depolamayı yönetebilirsiniz. Bağlantı ekleyebilir, varsayılan bağlantıyı seçebilir veya mevcut bir bağlantıyı açıp yönetebilirsiniz. WebDAV kurulum adımları ve çevrimdışı eşitlemenin işleyişi için [Uzak depolama](../storage/#remote) bölümüne bakın. Web uygulamasında bağlantılar kullanılamaz.

## Deneyler ve Günlükler

**Deneyler** bölümünde [İş birliği](../collaboration/) dâhil olmak üzere değişebilecek isteğe bağlı özellikler bulunur. **Günlükler**, bir sorunu araştırırken veya hata bildirirken ihtiyaç duyabileceğiniz tanılama bilgilerini sağlar.

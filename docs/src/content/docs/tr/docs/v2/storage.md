---
title: Depolama
sidebar_position: 2
---

Butterfly’da notlarınızı birkaç farklı şekilde saklayabilirsiniz.
Cihaz depolamasını veya bulut depolamayı (WebDAV) kullanabilirsiniz.

## Veri dizini {#data-directory}

Veri dizininde belgeler, şablonlar ve paketler saklanır.
Masaüstünde bu dizini `~/Documents/Linwood/Butterfly` konumunda bulabilirsiniz.
Mobil cihazlarda `getExternalFilesDir(null)/Linwood/Butterfly` konumundadır.
Bu ayarı [Ayarlar → Veri](../settings/#data-and-connections) bölümünden de değiştirebilirsiniz.

Bu dizinde `Documents`, `Templates` ve `Packs` klasörlerini bulabilirsiniz.

**Ayarlar → Veri → Veri dizini** ayarını değiştirirseniz mevcut uygulama verileri yeni dizine taşınır. Veri dizinini değiştirmeden başka klasörlere de erişmek için yerel bağlantılar ekleyin.

## Yerel bağlantılar {#local}

Cihazınıza yüklü uygulamada **Ayarlar → Bağlantılar → Bağlantı ekle → Yerel** yolunu izleyin.
Bir ad ve temel dizin seçip **Oluştur** düğmesine basın. Göz atmak istediğiniz her depolama konumu için bir bağlantı ekleyin. Varsayılan depolama alanı ile bağlantılarınız arasında geçiş yapmak için dosya görünümünde **Kaynaklar** seçeneğini kullanın. Ayarlar’dan varsayılan bir bağlantı da seçebilirsiniz.

Temel dizini `/mnt/data/notes` olan bir bağlantı varsayılan olarak notları `/mnt/data/notes/Documents`, şablonları `/mnt/data/notes/Templates` ve paketleri `/mnt/data/notes/Packs` dizininde saklar. Bu dizinleri değiştirmek için **Gelişmiş** bölümünü açın.

| Belge dizini                                       | Notların saklandığı konum            |
| -------------------------------------------------- | ------------------------------------ |
| Boş                                                | Bu bağlantı için belgeler devre dışı |
| `Documents` (Varsayılan)        | `/mnt/data/notes/Documents`          |
| `myfolder`                                         | `/mnt/data/notes/myfolder`           |
| `.`                                                | Doğrudan `/mnt/data/notes`           |
| `/mnt/other/notes` (mutlak yol) | `/mnt/other/notes`                   |

Aynı kurallar Şablonlar ve Paketler dizinlerine de uygulanır. Bir alanı boş bırakırsanız ilgili dizin türü bu bağlantı için devre dışı kalır. Yerine yeni bir klasör oluşturulmaz. Dosyaları doğrudan temel klasörde saklamak için `.` kullanın.
Temel dizini boş bırakırsanız etkinleştirdiğiniz her dizin için mutlak yol belirtmelisiniz.
Bir dizin seçmek o klasöre erişim sağlar. Mevcut dosyalar içe aktarılmaz veya taşınmaz. Mevcut bağlantıların dizin düzeni korunur.

**Dosya görünümündeki** yollar, seçili kaynağın Belgeler dizinine göredir. Örneğin Belgeler dizini `/mnt/data/notes` olan bir bağlantıda `/myfolder/note.bfly` yolu, diskteki `/mnt/data/notes/myfolder/note.bfly` dosyasını gösterir.
Dosya görünümüne veya bir şablonun not dizinine cihazdaki tam yolu yazmayın.
Cihaz yollarını bağlantının dizin ayarlarına girin.

### Bağlantıları açma ve kaldırma

Bağlantıdan açılan notun yolundan sonra kaynağı belirten `@connection_name` görünür. Cihazınızın dosya yöneticisinden açtığınız `.bfly` veya `.tbfly` notu, cihazdaki yolunu kullanır ve aynı dosyaya kaydedilir. Bağlantı adı gerekmez. Başka biçimlerden içe aktardığınız içerik kaydedildiğinde yeni bir Butterfly notu oluşturulur.

Bir bağlantıyı kaldırdığınızda yalnızca Butterfly’daki bağlantı ayarları silinir. Bağlı dizinlerdeki notlar, şablonlar veya paketler silinmez ya da taşınmaz. Bunlara göz atmak için bağlantıyı yeniden ekleyin. Bağlantısı kaldırılan açık bir belge bu bağlantıya kaydedilemez. Yeniden bağlanın veya notu başka bir klasöre aktarın.

## Web {#web}

Uygulama verileri tarayıcınızda saklanır. Yerel bir depoda saklanır.
Tarayıcınızda geliştirici araçlarını açın, verileri göreceksiniz.

## Yerel Platformlar

Uygulama varsayılan olarak verilerinizi Belgeler klasöründeki “Linwood/Butterfly” alt klasörüne kaydeder. Bu klasör ilk kez veri kaydettiğinizde oluşturulur. Bu klasör ayarlardan değiştirilebilir.

## Uzak depolama {#remote}

:::note

Bu özellik web'de mevcut değildir.

:::

Uygulama verileri uzak bir sunucuda saklanabilir. Bu, verileri başkalarıyla paylaşmak istiyorsanız veya birden fazla bilgisayarınız varsa kullanışlıdır. Şu anda yalnızca `WebDAV` protokolü desteklenir.

Uzak sunucu eklemek için [Ayarlar → Bağlantılar](../settings/#data-and-connections) bölümünü açıp bir bağlantı ekleyin.
Uzak sunucunun URL'sini, kullanıcı adını ve şifreyi ekleyin. Bundan sonra verilerin depolandığı klasörü belirleyebilirsiniz.

WebDAV adresini nasıl alacağınızı öğrenmek için ilgili belgelere bakın.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) için adres `https://nextcloud.example.com/remote.php/dav/files/username/` biçiminde olmalıdır. `username` ve `nextcloud.example.com` yerine kendi bilgilerinizi yazın.

### Nextcloud talimatları

#### URL nasıl alınır?

1. `Dosyalar` bölümüne gidin. ![](@assets/img/webDAV/URLstep1.png)
2. Kenar çubuğunun altındaki `Dosya ayarları` düğmesine basın. ![](@assets/img/webDAV/URLstep2.png)
3. `WebDAV` bölümüne kadar aşağı kaydırıp gösterilen adresin tamamını kopyalayın. ![](@assets/img/webDAV/URLstep3and4.png)
4. Butterfly’a geçip adresi URL alanına yapıştırın. ![](@assets/img/webDAV/URLstep5.png)

#### Parola ve kullanıcı adı nasıl alınır?

1. Köşedeki profil resminize basarak Nextcloud hesap bilgilerinizi açın.
2. Ardından `Ayarlar` seçeneğine basın. ![](@assets/img/webDAV/Name1.png)
3. Güvenlik sekmesinde `Cihazlar ve oturumlar` bölümüne kadar aşağı kaydırın.
4. Uygulama adı alanına istediğiniz bir ad yazın.
   - “Butterfly bağlantısı” gibi daha sonra kolayca tanıyabileceğiniz bir ad seçin.
5. `Yeni uygulama parolası oluştur` düğmesine basın. ![](@assets/img/webDAV/Name2.png)
6. Kimliğinizi doğruladıktan sonra sayfada uygulama parolasıyla birlikte gösterilen kullanıcı adını kopyalayıp Butterfly’daki kullanıcı adı alanına yapıştırın. ![](@assets/img/webDAV/Name3.png)
7. Son olarak parolayı kopyalayıp Butterfly’daki parola alanına yapıştırın. ![](@assets/img/webDAV/Name4.png)

#### Bağlantı kurulumunu tamamlama

Bu adımları tamamladıktan sonra `Bağlan` düğmesine basın.

İşlem başarılıysa açılır pencerenin altında yeni alanlar görünür.
![Açılır pencerenin alt kısmında iki yeni giriş alanı görünür](@assets/img/webDAV/Directory1.jpg)

`Ad` alanına bağlantı için istediğiniz adı yazın.

`Dizin` alanına Butterfly’ın bulut depolama alanında dosyalarını nereye kaydedeceğini yazın.

Örneğin `Dizin` alanına `ButterflyDocs` yazarsanız Butterfly tüm dosyalarınızı buluttaki `ButterflyDocs` klasörüne kaydeder.

:::note

- Sorun yaşamamak için klasör adlarında özel karakter kullanmayın.
- Klasör yoksa Butterfly bu klasörü oluşturur.
:::

Butterfly’ın notlarınızı kaydedeceği klasörün adını yazdıktan sonra `Oluştur` düğmesine basın.

İşlem tamam. Bulut eşitlemesi artık çalışmalıdır. 🎉

### Çevrimdışı eşitleme {#offline}

Bu özellik, çevrimdışıyken uzak sunuculardaki dosyalarınızı düzenlemenize olanak tanır.
Dosya veya klasörün açılır menüsünden `Eşitle` seçeneğine tıklayın. Bu işlem, dosyayı veya klasörü indirecek ve yerel olarak kaydedecektir. Tüm kök dizini senkronize etmek için "oluştur iletişim kutusu"ndaki onay işaretine tıklayın veya ayarlarda remote'u ve yönet bölümündeki onay işaretine tıklayın.

Birkaç sınırlama vardır:

- Çevrimdışıyken bir dosya veya klasörü silemezsiniz.
- Çevrimdışıyken şablon ekleyemez, düzenleyemez veya silemezsiniz.

## Diğer depolama yöntemleri

Cihazınızda yüklü uygulamayı kullanıyorsanız uygulama dizinini tercih ettiğiniz platformla da eşitleyebilirsiniz.
Google Drive’ın Windows için [resmî bir uygulaması](https://www.google.com/drive/download/) vardır. Play Store’da resmî olmayan uygulamalar da bulunur.
Linux’ta sistemin uzak depolama özelliğini kullanabilir ve veri dizininizi bu konuma ayarlayabilirsiniz. Bağlantı ekle düğmesiyle yeni bir harici depolama alanı da ekleyebilirsiniz.

## Desteklenen dosya türleri {#supported-file-types}

Butterfly, SVG, Butterfly Notu (.bfly) ve Ham Butterfly Notu (.tbfly) dosyalarını içe aktarabilir.

Belgeye dosya ekleme ve çıktı dosyaları oluşturma adımları için [İçe aktarma](../importing/) ve [Dışa aktarma](../exporting/) bölümlerine bakın.

### Butterfly notu (.bfly)

Notlarınızı kaydetmek için bu biçimi kullanmanızı öneririz.

Notla ilgili bilgileri çoğunlukla JSON dosyalarında saklayan bir ZIP arşividir.
Arşivdeki JSON dosyaları ham hâlleriyle kolay okunacak biçimde düzenlenmemiştir.

### Ham Butterfly notu (.tbfly)

Git gibi sürüm kontrol yazılımlarıyla çalışırken bu dosya türünü öneririz.

Bu dosya bir ZIP arşivi **değildir**. Bir _JSON_ dosyasıdır.
Notla ilgili tüm bilgileri, kolay okunacak şekilde biçimlendirilmiş tek bir JSON dosyasında saklar. Normal Butterfly Notu dosyasına göre daha yavaş yüklenir.

### SVG

Bu dosya türü notla ilgili bilgileri kaydetmez!
Butterfly bu dosyayı içe aktarırken tek bir resim olarak değerlendirir.

Bu biçimi _yalnızca_ Butterfly’ın notu değiştirmemesi gereken durumlarda kullanın.

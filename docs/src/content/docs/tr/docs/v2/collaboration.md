---
title: İş birliği
---

:::caution[🧪 Deneysel özellik]

Bu özelliği kullanmak için deneysel özellikler bölümünden etkinleştirmeniz gerekir. Ayrıntılar için [buraya](/community/nightly#experiments) bakın.
Bu bölümde açıklanan her şey değişebilir.

:::

## Giriş

Butterfly, 2.0 beta sürümünden bu yana iş birliğini destekler. Böylece birden fazla kişi aynı dosyayı aynı anda düzenleyebilir. Bu özellik, bir belge üzerinde birlikte çalışmak istediğinizde kullanışlıdır.

## İş birliği seçenekleri

**Ayarlar → Davranışlar** bölümünden **İş birliği seçenekleri** ekranını açın veya bir iş birliği oturumu başlatırken, oturuma katılırken ya da oturumu görüntülerken dişli düğmesini kullanın. Seçimlerinizi sonraki oturumlarda da kullanmak için **Varsayılan olarak kaydet**, yalnızca mevcut bağlantıda geçerli kılmak için **Bu oturum için kaydet** seçeneğini belirleyin.

- **Araç çubuğunu eşitle**, araç çubuğundaki değişiklikleri diğer katılımcılarla paylaşır. Varsayılan olarak kapalıdır.
- **Geçerli sayfayı eşitle**, sayfalar arasındaki geçişleri izler. Katılımcıların farklı sayfalarda çalışabilmesi için varsayılan olarak kapalıdır. Düzenlemeler her durumda yapıldıkları sayfaya uygulanır.
- **Geçerli alanı eşitle**, **Geçerli sayfayı eşitle** etkinken alanlar arasındaki geçişleri izler. Varsayılan olarak kapalıdır.
- **Katılımcıların imleçlerini göster** ve **Canlı önizlemeleri göster** seçenekleri, geçerli sayfada diğer katılımcıların hangi hareketlerini görebileceğinizi belirler. Her ikisi de varsayılan olarak açıktır. Canlı önizlemeleri gizlemek daha yavaş cihazlarda performansı artırabilir.

Araç çubuğu, sayfa ve alan eşitlemesi için hem gönderenin hem de alıcının ilgili seçeneği etkinleştirmesi gerekir. Oturuma özel ayarlar, bağlantıyı sonlandırdığınızda geçerliliğini yitirir.

## Swamp

Swamp, uzak bir sunucu üzerinden belgenizi başkalarıyla paylaşmanızı sağlayan bir protokoldür. Bu yöntem, diğer kişi sizinle aynı ağda değilse kullanışlıdır. Sunucu yalnızca bağlantıya aracılık eder. Tüm veriler uçtan uca şifrelendiği için sunucu bunları okuyamaz.

### Swamp kurulumu

[Swamp web sitesini](https://swamp.linwood.dev) ziyaret ederek bir Swamp sunucusu oluşturun.
Şimdi iş birliği ekranına sunucunun URL’sini girin. URL şu biçimde olmalıdır: `wss://example.com` veya `ws://example.com`. Web sürümünde yalnızca güvenli bağlantılara izin verildiğini unutmayın. Ayrıca sunucuya internetten erişilebildiğinden emin olun.

Artık sunucuyu başlatmak için `Başlat` düğmesine tıklayabilirsiniz. Size verilen bağlantıyla belgeyi başkalarıyla paylaşabilirsiniz. Diğer katılımcıların bu adresi bağlantı iletişim kutusuna girip `Bağlan` düğmesine tıklaması yeterlidir. Böylece sunucuya bağlanıp belgeyi düzenleyebilirler.

**Bağlan** düğmesine tıkladığınızda veya bir davet bağlantısını açtığınızda Butterfly konuk olarak katılmayı dener. Sunucu kimlik doğrulaması gerektiriyorsa Butterfly erişim belirtecinizi girmeniz için bir iletişim kutusu açar.

Oturum başlatmak için oda oluşturma iznine sahip bir belirteç gerekebilir. Oturum başlatırken belirteç istenmesi ve konukların katılabilmesi için bir kimlik doğrulama kaynağı yapılandırıp `SWAMP_AUTH_REQUIRE_CONNECTION=false` ve `SWAMP_AUTH_REQUIRE_CREATE=true` ayarlarını kullanın. [Swamp kimlik doğrulama ayarlarına](https://swamp.linwood.dev/docs/v1/setup/#authentication) bakın.

Başarıyla bağlandıktan sonra belirteci güvenli depolama alanında tutmak için **Bu sunucu için belirteci hatırla** seçeneğini kullanın. Butterfly oturum başlatma ve oturuma katılma belirteçlerini ayrı ayrı saklar. Kaydedilen bir belirteci silmek için o belirteçle bir sonraki bağlantınızda onay kutusunun işaretini kaldırın. Davet bağlantıları erişim belirteçlerini içermez.

## WebSocket

Butterfly, bilgisayarınızda çalışan bir WebSocket sunucusu kullanır. Sunucuya internetten veya yerel ağınızdan erişilebilmelidir. İstemci bu sunucuya bağlanır. Sunucu tüm değişiklikleri ve olayları tüm istemcilerle eşitler.

### Sunucuyu ayarlama

:::note

Web sürümünde sunucu başlatılamaz.

:::

Önce ayarlardan deneysel iş birliği özelliğini etkinleştirin. Ardından paylaşmak istediğiniz belgeyi açın. Sol üst köşede başlığın sağındaki paylaş düğmesine tıklayın. Bir iletişim kutusu açılır. `Sunucuyu başlat` düğmesine tıklayın.

Sunucu varsayılan olarak tüm ağ arayüzlerinde `28005` numaralı bağlantı noktasını dinler. Bu ayarı iletişim kutusundan değiştirebilirsiniz. İstemcinin sunucuya erişebildiğinden emin olun.
Yerel ağda bunun için genellikle ek bir ayar gerekmez. Sunucuya internetten erişmek istiyorsanız yönlendiricinizde bağlantı noktası yönlendirmeyi ayarlamanız gerekir. Bu konuda daha fazla bilgiyi [burada](https://en.wikipedia.org/wiki/Port_forwarding/) bulabilirsiniz.

Bağlantı noktasını yönlendiremiyorsanız [ngrok](https://ngrok.com/) gibi bir hizmet kullanabilirsiniz. Bu hizmet, yerel sunucunuza bir tünel açar. Belgeyi başkalarıyla paylaşmak istediğinizde bu yöntem işinize yarar.

ngrok için komut şöyle görünür:

```bash
ngrok http 28005
```

### Sunucuya bağlanma

Şimdi sunucuya bağlanmanız gerekir. Bunun için ana sayfaya gidip yeni bir belge oluştururken yaptığınız gibi artı düğmesine tıklayın. Menüde `Bağlan` adlı yeni bir seçenek göreceksiniz.

Bu seçeneğe tıkladığınızda bir iletişim kutusu açılır. Bağlantı URL’sini buraya girin.
Aynı ağdaysanız sunucunun çalıştığı bilgisayarın yerel IP adresini kullanabilirsiniz.
URL şu biçimde olmalıdır: `ws://{ip}:28005`. `{ip}` yerine bilgisayarın IP adresini yazın. IP adresini Windows’ta `ipconfig`, Linux’ta ise `ifconfig` komutuyla öğrenebilirsiniz. Android’de IP adresini Wi-Fi ayarlarında bulabilirsiniz.

Aynı ağda değilseniz bilgisayarın genel IP adresini kullanmanız gerekir. Bunu öğrenmek için tercih ettiğiniz arama motorunda `IP adresim nedir` diye aratabilirsiniz. URL yukarıdaki örnekle aynı biçimde olmalı, ancak genel IP adresini içermelidir.

ngrok kullanıyorsanız kurulum biraz farklıdır. `https` yerine `wss` yazın ve adresin sonuna `:28005` bağlantı noktasını ekleyin. URL şu biçimde olmalıdır: `wss://{random}:28005`. Rastgele oluşturulan kısmı ngrok’un size verdiği değerle değiştirin.

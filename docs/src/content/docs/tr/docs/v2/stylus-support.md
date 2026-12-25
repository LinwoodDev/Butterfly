---
title: Kalem desteği
---

Bu sayfa, Butterfly’da kalemle girişin şu anda nasıl çalıştığını açıklar.

## Desteklenen platformlar

- **Android / mobil:** Kalemle giriş en iyi bu platformlarda çalışır ve şu anda öncelikli olarak desteklenir.
- **Masaüstü (Linux):** Kalemle giriş şu anda Flutter’ın giriş desteğiyle sınırlıdır.
- **Web:** Masaüstü sürümünde kalem tutarsız çalışıyorsa web sürümü genellikle iyi bir alternatiftir.

## Kalem ayarları

Kalemle ilgili seçenekleri **Ayarlar → Giriş → Kalem** altında bulabilirsiniz:

Diğer giriş ve görünüm denetimleri için [Ayarlar](../settings/#inputs-and-view) bölümüne bakın.

- **Yalnızca kalemle giriş** (2.5 sürümünde değişti): Kalem kullanırken parmağınızın ekrana değmesiyle yanlışlıkla çizim yapmanızı önlemeye yardımcı olur.
- **Kalem algılandığında “Yalnızca kalem” anahtarı:** Kalem algılandığında “Yalnızca kalem” moduna hızlı geçiş anahtarı etkinleşir. Bunu **Ayarlar → Giriş → Kalem** bölümünden devre dışı bırakabilirsiniz.
- **Basıncı yok say:** Basınç verileri güvenilir olmadığında yararlıdır. Bu seçenek, Firefox’un ilk temasta yanlış basınç değeri bildirdiği durumlarda yardımcı olur.
- **Giriş testi:** Cihazınızın hangi işaretçi veya kalem olaylarını bildirdiğini kontrol etmenizi sağlar.

## Kalem kısayolları ve işaretçi testi

Butterfly kalem kısayollarını destekler. Düğme atamaları cihaza ve işletim sistemine göre değişebilir. Kısayollar beklediğiniz gibi çalışmıyorsa önce **Giriş testi** ekranını açıp düğme değerlerini kontrol edin:

Düğmelere [araç etkinleştirme ve belge eylemleri](../shortcuts/#tool-activators) atayabilirsiniz.

- **Birincil düğme** genellikle `10` (`2`) olarak görünür.
- **İkincil düğme** genellikle `100` (`4`) veya `100000` (`32`) olarak görünür.

Bu değerler işaretçi düğmesi bayraklarındaki bitlere karşılık gelir.

## Uygulama çatısının bilinen sınırlamaları

Bazı kalem sorunları doğrudan Butterfly’dan değil, Flutter’ın girişleri işleme biçiminden kaynaklanır.

- Android’de S Pen izleme sorunu: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Linux’ta kalem sorunu: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Bu sorunlar sizi de etkiliyorsa lütfen yine de platformunuzu, cihaz modelinizi ve uygulama sürümünüzü belirterek Butterfly’ın sorun takip sayfasında bildirimde bulunun.

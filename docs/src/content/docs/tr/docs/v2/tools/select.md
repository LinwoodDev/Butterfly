---
title: Seç
---

Seç aracıyla tuvalde bir veya daha fazla öğe seçin. Ardından öğeleri taşıyabilir, yeniden boyutlandırabilir veya [bağlam menüsünü](../../context_menu) açabilirsiniz. Dikdörtgen bir seçim alanı çizmek için **Dikdörtgen**, düzensiz içeriğin etrafını çizmek için **Kement** modunu seçin.

Bir öğeyi seçtikten sonra konum ve döndürme gibi değerleri düzenlemek için özelliklerini açın. Bağlam menüsü pano, sıralama, katman, koleksiyon ve dışa aktarma işlemleri sunar. Tuvalin boş bir yerine uzun basarak pano içeriğini o konuma yapıştırabilirsiniz.

## Yapılandırma

| Özellik                |        Varsayılan       | Tanım                                                                                                             |
| ---------------------- | :---------------------: | ----------------------------------------------------------------------------------------------------------------- |
| Mod                    |        Dikdörtgen       | Seçim modu. Dikdörtgen veya Kement seçilebilir.                                   |
| Temas algılama modu    | Herhangi bir yere dokun | [Şekil seçme modu](#hit-mode)                                                                                     |
| Orantılı boyutlandırma |            —            | Seçili öğelerin hangi kısımlarının orantılı ölçekleneceğini belirlemek için bu bölümü genişletin. |

**Orantılı yeniden boyutlandırma** bölümünde birbirinden bağımsız iki seçenek vardır.

| Seçenek                      | Varsayılan | Tanım                                                                                                                                                   |
| ---------------------------- | :--------: | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| En boy oranını koru          |   Kapalı   | Yeniden boyutlandırırken seçilen öğelerin oranlarını korur. Kapalıyken oranları korumak için Shift tuşunu basılı tutun. |
| Çizgi kalınlıklarını ölçekle |   Kapalı   | Yeniden boyutlandırırken öğelerin çizgi kalınlığını orantılı olarak ölçekler.                                                           |

Seçim çerçevesindeki kilit yalnızca hareketi kısıtlar. En boy oranının korunmasını etkilemez.

### Temas algılama modu {#hit-mode}

Bir öğeyi seçmek için neresine dokunmanız gerektiğini belirler.

Kenarlara dokun ve Herhangi bir yere dokun seçenekleri yalnızca [şekiller](../shape) ve [çokgenler](../polygon) için geçerlidir.

|                             Mod | Tanım                                                                             |
| ------------------------------: | :-------------------------------------------------------------------------------- |
|                       Tam seçim | Seçim alanı öğeyi tamamen çevrelemelidir.                         |
|         Kenarlara dokununca seç | Seçim alanı herhangi bir kenarla kesiştiğinde şekil seçilir.      |
| Herhangi bir yere dokununca seç | Şeklin herhangi bir kısmı seçim alanının içindeyse şekil seçilir. |

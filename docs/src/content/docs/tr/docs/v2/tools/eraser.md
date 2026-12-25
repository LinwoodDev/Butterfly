---
title: Silgi
---

Bu araçla sayfadaki öğeleri silebilirsiniz.

## Yapılandırma

|          Özellik |        Varsayılan       | Tanım                                                                                                                                                        |
| ---------------: | :---------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------- |
|              Mod |          Çizgi          | `Çizgi` yalnızca dokunduğunuz kısımları siler ve kalan parçaları korur. `Yol` dokunduğunuz yolun veya öğenin tamamını siler. |
| Kontur genişliği |            5            | Kontur genişliği                                                                                                                                             |
|    Şekilleri sil | Herhangi bir yere dokun | [Şekil silme modu](#erase-shapes-mode)                                                                                                                       |
|  Tüm öğeleri sil |          false          | Şekil silme ayarının kapsadığı öğeler dışında kalan tüm öğelerin (örneğin resimlerin ve barkodların) silinmesini sağlar.  |

### Şekil silme modu {#erase-shapes-mode}

Bir [şekli](../shape) veya [çokgeni](../polygon) silmek için neresine dokunmanız gerektiğini belirler.

|                             Mod | Tanım                                                                                   |
| ------------------------------: | :-------------------------------------------------------------------------------------- |
|                 Şekilleri silme | Silgi şekilleri etkilemez.                                              |
|           Kenarlara değince sil | Silgi herhangi bir kenara dokununca şekil silinir.                      |
| Herhangi bir yere dokununca sil | Silgiyi şeklin içinde herhangi bir yerde kullandığınızda şekil silinir. |

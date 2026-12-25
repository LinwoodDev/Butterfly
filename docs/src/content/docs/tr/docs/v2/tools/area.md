---
title: Alan
---

Alan aracıyla alan oluşturabilir, düzenleyebilir ve silebilirsiniz.

Alanların nasıl çalıştığını öğrenmek için [Alanlar](../../areas) bölümüne bakın.

## Eylemler

|          Fare         |      Dokunma     |          Eylem          |
| :-------------------: | :--------------: | :---------------------: |
| Sola tıkla ve sürükle | Dokun ve sürükle | Yeni bir alan oluşturma |
|      Ortaya tıkla     |    İki parmak    |       Tuvali taşı       |
|       Sağa tıkla      |   Uzun dokunma   |      Alanı düzenle      |

## Ayarlar {#configuration}

|       Özellik |  Varsayılan  | Tanım                                                                                                                                                                                                                                                                                                                                                                   |
| ------------: | :----------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|      Isim sor |     false    | Alan oluşturulmadan önce adının sorulup sorulmayacağını belirler.                                                                                                                                                                                                                                                                                       |
|          Renk | Ayarlanmamış | Alanı göstermek için kullanılan isteğe bağlı renk.                                                                                                                                                                                                                                                                                                      |
| Hazır Ayarlar |      yok     | Alan boyutu denetimlerindeki boyut ve en boy oranı ön ayarları.                                                                                                                                                                                                                                                                                         |
|      Genişlik |      `0`     | Yeni alanların sabit genişliği. Değer `0` ise bu ayar yok sayılır.                                                                                                                                                                                                                                                                      |
|     Yükseklik |      `0`     | Yeni alanların sabit yüksekliği. Değer `0` ise bu ayar yok sayılır.                                                                                                                                                                                                                                                                     |
|  En boy oranı |      `0`     | Yeni alanların sabit en boy oranı. Seçeneklerden bir hazır ayar seçin veya giriş alanına özel bir değer yazın. En boy oranı, genişliğin yüksekliğe bölünmesiyle hesaplanır. Oran `1` değerinden küçükse alan dikey, `1` değerinden büyükse yataydır. Değer `0` ise bu ayar yok sayılır. |

Üç farklı en boy oranı ön ayarı vardır:

- Kare (1:1)
- Dikey sayfa (1/sqrt(2)) – Dikey A4 sayfasının varsayılan en boy oranıdır.
- Yatay sayfa (sqrt(2)) – Yatay A4 sayfasının varsayılan en boy oranıdır.

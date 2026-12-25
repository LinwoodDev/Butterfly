---
title: Alan
---

Alan aracıyla alan oluşturabilir, düzenleyebilir ve silebilirsiniz.

Alanların nasıl çalıştığını öğrenmek için [Alanlar](../../areas) bölümüne bakın.

## Eylemler

| Fare                                      | Dokunma                              | Eylem                                  |
| :---------------------------------------- | :----------------------------------- | :------------------------------------- |
| Boş bir yerden başlayarak sürükleyin      | Boş bir yerden başlayarak sürükleyin | Yeni bir alan oluşturma                |
| Alanın içinde sürükleyin                  | Alanın içinde sürükleyin             | Alanı içeriğiyle birlikte taşıma       |
| Alana tıklayın                            | Alana dokunun                        | Boyutlandırma tutamaçlarını gösterme   |
| Bir tutamacı sürükleyin                   | Bir tutamacı sürükleyin              | Alanı yeniden boyutlandırma            |
| Orta tuşu basılı tutarak sürükleyin       | İki parmak                           | Tuvali kaydırma                        |
| **Ctrl** tuşunu basılı tutarak sürükleyin | Uzun basıp sürükleyin                | Başka bir alanın içinde alan oluşturma |
| Sağa tıkla                                | Uzun basıp parmağınızı kaldırın      | Alanı düzenleme                        |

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

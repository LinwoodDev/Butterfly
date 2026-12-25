---
title: Etiket
---

Bu araçla sonsuz tuvale metin, Markdown veya matematik formülleri ekleyebilirsiniz.

## Modlar

Etiket aracını farklı modlarda kullanabilirsiniz.

|      Mod | Tanım                                                       |
| -------: | :---------------------------------------------------------- |
|    Metin | Zengin metin etiketleri ekler.              |
| Markdown | Biçimlendirilmiş Markdown etiketleri ekler. |

## Kısayollar

Kalın için `Ctrl+B`, italik için `Ctrl+I`, üstü çizili için `Ctrl+Shift+X` kullanın.
Metin modunda altını çizmek için `Ctrl+U` kullanın. Hizalama, Markdown ve tuş atamalarını değiştirme hakkında bilgi almak için [etiket kısayollarına](../../shortcuts/#editing-a-label) bakın.

## Matematik

Matematik formüllerini çizmek yerine metin etiketi aracıyla yazabilirsiniz.

Metin etiketi aracı, matematik formülleri için **LaTeX** desteği sunar.

## LaTeX nedir?

LaTeX pek çok özellik sunan bir işaretleme dilidir. Butterfly’da matematik formüllerini **yazmak** için LaTeX kullanabilirsiniz.

### Denklemleri çizebiliyorsam neden yazayım?

Seçim size kalmış. Bazı durumlarda düzgün biçimlendirilmiş bir matematiksel ifade el yazısına tercih edilebilir.

## LaTeX nasıl uygulanır?

Yazdığınız metne LaTeX uygulamak için metni seçip araç çubuğundaki matematik simgesine basın.

Bunun çalışması için LaTeX söz dizimine uymanız gerekir.

## LaTeX sözdizimi

LaTeX kullanmaya başlamak için söz dizimini bilmeniz gerekir.

LaTeX komutlarının başına ters eğik çizgi (`\`) konur.

Örneğin `\int_{7}^{6}` komutu integral simgesini gösterir.

$$
\int_{7}^{6}
$$

### Yararlı komutlar

| Komut                                       | Tanım                                                                                                          | Örnek                                                               | Örnek komut                               |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Karekök veya n. dereceden kök simgesi                                                          | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Payı ve paydası olan kesir                                                                                     | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Bir ifadeyi (`a`) diğerinin (`b`) üzerine yerleştirir                    | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` ve `\right<delimiter>` | Boyutu içeriğe göre değişen ayraçlar. Her `\left` için bir `\right` gerekir. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Sınırlarıyla birlikte toplam simgesi                                                                           | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Bölünebilirlik veya koşul gibi ilişkileri gösteren dikey çizgi                                                 | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Sınırlarıyla birlikte çarpım simgesi                                                                           | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Sınırlarıyla birlikte integral                                                                                 | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` ve `\rangle`                    | İç çarpımlar veya sıralı gruplar için açılı ayraçlar                                                           | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` ve `\notin`                         | Kümenin elemanı olma veya olmama                                                                               | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` ve `\exists`                    | Evrensel veya varoluşsal niceleyiciler                                                                         | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Fonksiyonlar veya limitler için sağ ok                                                                         | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Yapılandırma

|               Özellik | Varsayılan | Tanım                                                                                            |
| --------------------: | :--------: | :----------------------------------------------------------------------------------------------- |
|                   Mod |    Metin   | Etiketin çalışma modu. Metin ve Markdown modları kullanılabilir. |
|               Ön plan |    Siyah   | Metnin rengi.                                                                    |
|              Şefaflık |     255    | Ön plan renginin opaklığı.                                                       |
|                 Ölçek |      2     | Etiketin ölçeği.                                                                 |
| Bağımlı yakınlaştırma |    false   | Etiket boyutunu yakınlaştırma düzeyine göre değiştirir.                          |
|          Stil sayfası |     Yok    | Etiket için kullanılan stil sayfası.                                             |

---
title: Tunniste
---

Tällä työkalulla voit lisätä rajattomalle piirtoalueelle tekstiä, Markdownia tai matemaattisia kaavoja.

## Tilat

Tunniste-työkalua voi käyttää eri tiloissa:

|     Tila | Kuvaus                                                  |
| -------: | :------------------------------------------------------ |
|   Teksti | Lisää muotoiltuja tekstitunnisteita.    |
| Markdown | Lisää muotoiltuja Markdown-tunnisteita. |

## Pikanäppäimet

Lihavoi painamalla `Ctrl+B`, kursivoi painamalla `Ctrl+I` ja yliviivaa painamalla `Ctrl+Shift+X`.
Alleviivaa teksti Teksti-tilassa painamalla `Ctrl+U`. Katso [tunnisteiden pikanäppäimistä](../../shortcuts/#editing-a-label)
ohjeet tasaukseen, Markdowniin ja näppäinmääritysten muuttamiseen.

## Matematiikka

Tekstitunnistetyökalulla voit kirjoittaa matemaattisia kaavoja piirtämisen sijaan.

Tekstitunnistetyökalu tukee matemaattisten kaavojen määrittämistä **LaTeXilla**.

## Mikä on LaTeX?

LaTeX on monipuolinen merkintäkieli. Sillä voit **kirjoittaa** matemaattisia kaavoja Butterflyssa.

### Miksi kirjoittaa yhtälöitä, jos voin piirtää ne?

Valinta on sinun, mutta joskus huolellisesti muotoiltu matemaattinen lauseke sopii käsinkirjoitettua paremmin.

## Miten käytän LaTeXia?

Käytä LaTeXia kirjoittamassasi tekstissä valitsemalla teksti ja painamalla työkalupalkin matematiikkakuvaketta.

Tämä edellyttää LaTeXin syntaksin noudattamista.

## LaTeX-syntaksi

Ennen LaTeXin käyttöä sinun on tunnettava sen syntaksi.

Jokaisen LaTeX-komennon alussa on oltava kenoviiva (`\`), joka ilmaisee, että kyseessä on komento.

Esimerkiksi komento `\int_{7}^{6}` näyttää integraalimerkin:

$$
\int_{7}^{6}
$$

### Hyödyllisiä komentoja

| Komento                                     | Kuvaus                                                                                      | Esimerkki                                                           | Esimerkkikomento                          |
| ------------------------------------------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Neliöjuurimerkki tai n:s juuri                                              | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Murtoluku, jossa on osoittaja ja nimittäjä                                                  | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Sijoittaa yhden merkin (`a`) toisen (`b`) yläpuolelle | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` ja `\right<delimiter>` | Skaalautuvat rajausmerkit. Komennon `\left` parina on oltava `\right`     | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Summamerkki rajoineen                                                                       | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Pystyviiva relaationa, esimerkiksi jaollisuuden tai ehdon merkkinä                          | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Tulomerkki rajoineen                                                                        | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integraali rajoineen                                                                        | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` ja `\rangle`                    | Kulmasulkeet sisätuloille tai monikoille                                                    | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` ja `\notin`                         | Joukkoon kuuluminen tai kuulumattomuus                                                      | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` ja `\exists`                    | Universaali- tai eksistenssikvanttorit                                                      | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Nuoli oikealle funktioita tai raja-arvoja varten                                            | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Asetukset

|           Ominaisuus |   Oletus  | Kuvaus                                                                                 |
| -------------------: | :-------: | :------------------------------------------------------------------------------------- |
|                 Tila |   Teksti  | Tunnisteen tila. Valittavissa ovat Teksti ja Markdown. |
|               Etuala |   Musta   | Tekstin väri.                                                          |
|                 Alfa |    255    | Edustavärin peittävyys.                                                |
|              Skaalaa |     2     | Tunnisteen mittakaava.                                                 |
| Riippuu zoomauksesta |   false   | Muuttaa tunnisteen kokoa zoomaustason mukaan.                          |
|        Tyylitiedosto | Ei mitään | Tunnisteessa käytettävä tyylitiedosto.                                 |

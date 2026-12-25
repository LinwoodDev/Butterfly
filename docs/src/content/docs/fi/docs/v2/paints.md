---
title: Maalaustyylit
---

Maalaustyyli määrää viivan tai täytön ulkoasun. [Kynä](../tools/pen/)-, [Muoto](../tools/shape/)- ja [Monikulmio](../tools/polygon/)-työkaluissa on maalausasetukset viivalle ja tarvittaessa täytölle. Avaa työkalun ominaisuudet ja valitse maalaustyyliksi Tasainen väri, Liukuväri, Kuva tai SVG.

## Tasainen väri {#solid-color}

Käytä samaa väriä koko viivassa tai täytössä. Valitse väri [värivalitsimella](../colors/). Alueen sulkevien työkalujen oletustäyttö on läpinäkyvä tasainen väri.

| Ominaisuus | Oletus                                | Kuvaus                                                                                                          |
| ---------- | ------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| Väri       | Viivoilla musta, täytöillä läpinäkyvä | Maalatun alueen väri.                                                                           |
| Alfa       | Viivoilla 255, täytöillä 0            | Peittävyys läpinäkyvästä (`0`) täysin peittävään (`255`). |
| Sumennus   | 0                                     | Pehmentää maalatun alueen reunaa.                                                               |

## Liukuväri

Liu'uta värit toisiinsa väripisteiden välillä lineaarisesti tai säteittäisesti. Kun vaihdat maalaustyyliksi liukuvärin, ensimmäinen väripiste saa nykyisen värin ja alfa-arvon. Yhteinen **Alfa**-liukusäädin muuttaa kaikkien väripisteiden alfa-arvoa. Voit myös muokata pisteitä yksitellen.

| Ominaisuus  | Oletus                                                                   | Kuvaus                                                                                                                               |
| ----------- | ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| Väripisteet | Musta kohdassa `0`, valkoinen kohdassa `1`                               | Jokaisella väripisteellä on siirtymä, väri ja alfa-arvo. Siirtymä määrää, missä kohdassa väri näkyy. |
| Alfa        | Uudella peittävällä viivalla 255, läpinäkyvästä täytöstä muunnettaessa 0 | Muuttaa kaikkien pisteiden peittävyyttä välillä `0`–`255`.                                                           |
| Sumennus    | `0`                                                                      | Pehmentää maalattua reunaa.                                                                                          |

### Lineaarinen liukuväri

Alku- ja loppupiste määrittävät liukuvärin akselin. Koordinaatit ovat suhteessa maalattuun elementtiin. `(0, 0)` on sen vasen yläkulma ja `(1, 1)` oikea alakulma.

| Ominaisuus | Oletus   | Kuvaus                                         |
| ---------- | -------- | ---------------------------------------------- |
| Aloita     | `(0, 0)` | Liukuvärin akselin alkupiste.  |
| Loppu      | `(1, 0)` | Liukuvärin akselin loppupiste. |

### Säteittäinen liukuväri

Säteittäinen liukuväri leviää sisäpisteestä kohti ulkokehää. Sijainnit ovat suhteessa maalattuun elementtiin ja säteet puoleen sen rajauslaatikon lävistäjästä.

| Ominaisuus         | Oletus                                 | Kuvaus                                                                                     |
| ------------------ | -------------------------------------- | ------------------------------------------------------------------------------------------ |
| Keskitetty         | `(0.5, 0.5)`                           | Ulkokehän keskipiste suhteessa elementin rajoihin.                         |
| Säde               | `0.5`                                  | Ulkokehän säde.                                                            |
| Keskipiste         | Pois käytöstä, käytetään keskipistettä | Ota käyttöön, jos haluat siirtää sisemmän alkupisteen pois keskipisteestä. |
| Polttopisteen säde | `0`                                    | Sisäympyrän säde, kun polttopiste on käytössä.                             |

## Kuva- ja SVG-maalaustyylit

Käytä maalaustyylin lähteenä tuotua rasterikuvaa tai SVG:tä. Valitse **Kuva** tai **SVG** ja valitse tiedosto maalausasetusten **Tuo**-toiminnolla. Lähde tallennetaan asiakirjan mukana.

| Ominaisuus | Oletus    | Kuvaus                                                                                                        |
| ---------- | --------- | ------------------------------------------------------------------------------------------------------------- |
| Lähde      | Ei mitään | Maalatulla alueella käytettävä kuva tai SVG.                                                  |
| Sävy       | Valkoinen | Värisuodatin. Täysin peittävä valkoinen säilyttää lähteen alkuperäiset värit. |
| Alfa       | 255       | Sävytetyn lähteen peittävyys välillä `0`–`255`.                                               |
| Skaalaa    | `0.25`    | Lähdekuvion koko maalatulla alueella.                                                         |
| Sumennus   | `0`       | Pehmentää maalattua reunaa.                                                                   |

Kuvan tai SVG:n sijoittaminen erilliseksi piirtoalueen elementiksi esitellään sivulla [Tuonti](../importing/). Peitä suorakulmainen alue viivoituksella tai pistekuviolla [Tekstuuri-työkalun](../tools/texture/) avulla. Koko sivun kuviot määritetään kohdassa [Tausta](../background/).

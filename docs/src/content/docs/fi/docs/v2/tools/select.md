---
title: Valitse
---

Valitse Valitse-työkalulla yksi tai useampi piirtoalueen elementti. Voit sitten siirtää niitä, muuttaa niiden kokoa tai avata niiden [kontekstivalikon](../../context_menu). Vedä suorakulmainen valinta-alue **Suorakulmio**-tilassa tai piirrä epäsäännöllisen sisällön ympärille **Lasso**-tilassa.

Kun olet valinnut elementin, avaa sen ominaisuudet muuttaaksesi esimerkiksi sijaintia ja kiertoa. Kontekstivalikossa on leikepöytä-, järjestely-, taso-, kokoelma- ja vientitoimintoja. Kun painat piirtoalueen tyhjää kohtaa pitkään, voit liittää leikepöydän sisällön kyseiseen kohtaan.

## Asetukset

| Ominaisuus                    |            Oletus           | Kuvaus                                                                                                        |
| ----------------------------- | :-------------------------: | ------------------------------------------------------------------------------------------------------------- |
| Tila                          |         Suorakulmio         | Valintatila. Vaihtoehdot ovat Suorakulmio ja Lasso                                            |
| Osuman tunnistus              | Kosketa mitä tahansa kohtaa | [Muotojen osumatila](#hit-mode)                                                                               |
| Suhteellinen koon muuttaminen |              —              | Laajenna tämä osio ja valitse, mitkä valittujen elementtien osat skaalautuvat suhteellisesti. |

Osiossa **Suhteellinen koon muuttaminen** on kaksi toisistaan riippumatonta asetusta:

| Valinta                   | Oletus | Kuvaus                                                                                                                                                                                          |
| ------------------------- | :----: | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Säilytä kuvasuhde         |  Pois  | Säilytä valittujen elementtien mittasuhteet kokoa muutettaessa. Jos asetus on pois käytöstä, voit säilyttää mittasuhteet pitämällä Vaihto-näppäintä painettuna. |
| Skaalaa viivojen leveydet |  Pois  | Skaalaa elementtien viivanleveydet suhteessa koon muutokseen.                                                                                                                   |

Valinnan ääriviivan lukitussäädin rajoittaa vain liikettä. Se ei vaikuta kuvasuhteen säilyttämiseen.

### Osuman tunnistus {#hit-mode}

Määrittää, mitä elementin osaa on kosketettava sen valitsemiseksi.

Huomaa, että reunojen tai minkä tahansa kohdan koskettaminen koskee vain [muotoja](../shape)
ja [monikulmioita](../polygon).

|                                      Tila | Kuvaus                                                                         |
| ----------------------------------------: | :----------------------------------------------------------------------------- |
|                             Täysi valinta | Elementin on oltava kokonaan valinta-alueen sisällä.           |
|              Valitse, kun kosketat reunaa | Muoto valitaan, kun valinta-alue leikkaa jonkin sen reunoista. |
| Valitse, kun kosketat mitä tahansa kohtaa | Muoto valitaan, kun mikä tahansa sen osa on valinta-alueella.  |

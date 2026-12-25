---
title: Pikanäppäimet
---

Pikatoiminnoilla voit yhdistää tietyn syötteen muokkaimeen vaikuttavaan toimintoon.

## Pikanäppäinten määritys {#configure}

Siirry ensin kohtaan `Asetukset` → `Syötteet` ja valitse määritettävä syöttötapa,
esimerkiksi `Hiiri`, `Kosketus`, `Näppäimistö` tai `Kosketuskynä`. Näet luettelon määritettävistä syötteistä
ja niihin tällä hetkellä liitetyistä toiminnoista.

Toiminnot jaetaan [työkalujen aktivointeihin](#tool-activators)
ja [asiakirjatoimintoihin](#document-actions).

**Huomaa:** Jos määrität kaksois- tai kolmoisnapautukselle pikatoiminnon, Butterfly puskuroi kyseisen hiiripainikkeen,
kosketuksen tai kosketuskynän tavallisen osoitinsyötteen. Lyhyt yksittäinen napautus
välitetään 500 ms vapauttamisen jälkeen. Jos osoitin liikkuu alkukohdasta yli 18 loogista pikseliä,
puskuroitu syöte välitetään heti, joten piirtämisen
ei tarvitse odottaa napautuksen aikarajan umpeutumista. Poista puskurointi valitsemalla kyseisen syötteen
kummankin pikatoiminnon asetukseksi `Ei mitään`. Pohjassa pidettävät pikanäppäimet sekä kahden ja kolmen sormen
napautukset eivät ota puskurointia käyttöön.

## Työkalujen aktivointi {#tool-activators}

Voit mukauttaa ohjausta valitsemalla, mitä työkaluja eri syötteet käyttävät.

**Huomaa:** Työkalujen aktivoinnit ohitetaan, kun valittuna on tietty työkalu, kuten Valitse,
Tunniste tai Alue.

- `Ei mitään`: Tällä syötteellä ei tapahdu mitään.
- `Aktiivinen työkalu`: Syöte käyttää työkalupalkista valittua työkalua.
- `Käsityökalu`: Syöte ottaa käsityökalun käyttöön [tilapäisenä työkaluna](../tools#temporary-tools),
  jolloin voit liikkua piirtoalueella.
- `Esiasetukset`: Valitse ydinpaketin tai käyttäjän paketin työkaluesiasetus
  [tilapäiseksi työkaluksi](../tools#temporary-tools) työkalupalkista riippumatta. Pikatoiminnon nimessä näkyy ensin työkalu ja sitten paketti. Asetuksiin tallennetaan
  vain paketti ja esiasetuksen polku, joten esiasetuksen päivitykset vaikuttavat myös syötteeseen.
- `Tietty työkalupalkin työkalu`: Syöte käyttää määrittämässäsi kohdassa olevaa työkalupalkin työkalua
  [tilapäisenä työkaluna](../tools#temporary-tools). Paikat
  lasketaan
  vasemmalta, joten kohta `1` valitsee ensimmäisen työkalun
  vasemmalta. Alla oleva kuvakaappaus näyttää, miten paikat numeroidaan. Ohjeet
  työkalujen järjestyksen muuttamiseen
  ovat kohdassa [Työkalupalkin mukauttaminen](../intro/#customizing-the-toolbar).

![Numeroitu työkalupalkki](toolbar_numbered.png)

## Asiakirjan toiminnot {#document-actions}

- `Ei mitään`: Mitään ei tapahdu
- `Pitkä painallus`: Avaa [kontekstivalikon](../context_menu)
- `Etsi`: Etsii asiakirjasta sivuja ja työkaluja
- `Kumoa`: Käyttää [Kumoa-työkalua](../tools/undo)
- `Tee uudelleen`: Käyttää [Tee uudelleen -työkalua](../tools/redo)
- `Tausta`: Avaa [taustaikkunan](../background)
- `Tallenna`: Tallentaa asiakirjan tilan
- `Muuta polkua`: Muuttaa asiakirjan tallennuspaikkaa suhteessa `Documents`-kansioon,
  joka sijaitsee [datakansiossa](../storage/#data-directory).
- `Lähennä`: Lähentää piirtoaluetta nykyisessä kohdassa. Katso [Kamera](../utilities/#camera).
- `Loitonna`: Loitontaa piirtoaluetta nykyisessä kohdassa. Katso [Kamera](../utilities/#camera).
- `Kierrä vasemmalle`: Kiertää piirtoaluetta vastapäivään. Katso [Kamera](../utilities/#camera).
- `Kierrä oikealle`: Kiertää piirtoaluetta myötäpäivään. Katso [Kamera](../utilities/#camera).
- `Koko näyttö`: Ottaa [koko näytön tilan](../tools/full_screen) käyttöön tai poistaa sen käytöstä
- `Piilota käyttöliittymä`: Piilottaa kaiken paitsi piirtoalueen. Poistu tästä näkymästä napsauttamalla oikean alakulman
  `Poistu`-painiketta.
- `Seuraava sivu`: Siirtyy seuraavalle [sivulle](../pages)
- `Edellinen sivu`: Siirtyy edelliselle [sivulle](../pages)
- `Valitse kaikki`: Valitsee kaikki piirtoalueen elementit
- `Liitä`: Liittää leikepöydän sisällön
- `Työkalu 1–10`: Aktivoi työkalupalkin määritetyssä kohdassa olevan työkalun

Voit muuttaa piirtoalueen kierto- ja zoomausaskelta kohdassa `Asetukset` → `Toiminta`.

---

## Hiiri

### Hiiren asetukset

|                 Ominaisuus | Oletus | Kuvaus                                                                              |
| -------------------------: | :----: | :---------------------------------------------------------------------------------- |
| Piilota osoitin piirtäessä |  true  | Piilottaa hiiren osoittimen piirtäessäsi, jotta se ei peitä viivaa. |

### Hiiren pikatoiminnot

**Työkalujen aktivointi**:

- `Vasen`: Kun pidät hiiren vasenta painiketta painettuna. Oletus on `Aktiivinen työkalu`
- `Keskellä`: Kun pidät hiiren rullaa painettuna. Oletus on `Käsityökalu`
- `Oikea`: Kun pidät hiiren oikeaa painiketta painettuna. Oletus on `Kohta työkalupalkissa: 2`
- `Takaisin`: Kun napsautat joidenkin hiirten kyljessä olevaa neljättä painiketta.
- `Eteenpäin`: Kun napsautat joidenkin hiirten kyljessä olevaa viidettä painiketta.

**Asiakirjan toiminnot**:

_Hiiren kaikkien asiakirjatoimintojen oletusasetus on `Ei mitään`._

- `2× Vasen`: Hiiren vasemman painikkeen kaksoisnapsautus
- `3× Vasen`: Hiiren vasemman painikkeen kolmoisnapsautus
- `2× Keskellä`: Hiiren rullan kaksoisnapsautus
- `3× Keskellä`: Hiiren rullan kolmoisnapsautus
- `2× Oikea`: Hiiren oikean painikkeen kaksoisnapsautus
- `3× Oikea`: Hiiren oikean painikkeen kolmoisnapsautus
- `2× Takaisin`: Joidenkin hiirten kyljessä olevan neljännen painikkeen kaksoisnapsautus
- `3× Takaisin`: Joidenkin hiirten kyljessä olevan neljännen painikkeen kolmoisnapsautus
- `2× Eteenpäin`: Joidenkin hiirten kyljessä olevan viidennen painikkeen kaksoisnapsautus
- `3× Eteenpäin`: Joidenkin hiirten kyljessä olevan viidennen painikkeen kolmoisnapsautus

## Kosketus

### Kosketusasetukset

|     Ominaisuus | Oletus | Kuvaus                                                                                                       |
| -------------: | :----: | :----------------------------------------------------------------------------------------------------------- |
|    Syöttöeleet |  true  | Voit siirtää ja zoomata piirtoaluetta kosketuseleillä myös piirtotyökalun ollessa valittuna. |
| Siirrä eleellä |  true  | Usean sormen eleet siirtävät piirtoaluetta muistiinpanon sisällön muokkaamisen sijaan.       |

### Kosketuksen pikatoiminnot

**Työkalujen aktivointi**:

- `Kosketus`: Kun kosketat näyttöä. Oletus on `Aktiivinen työkalu`

**Asiakirjan toiminnot**:

_Kosketuksen kaikkien asiakirjatoimintojen oletusasetus on `Ei mitään`._

- `Kaksoispainalluksen tehtävä`: Kaksoisnapautus
- `Kolmoispainalluksen toiminto`: Kolmoisnapautus
- `Kahden sormen napautus`: Napautus kahdella sormella yhtä aikaa
- `Kolmen sormen napautus`: Napautus kolmella sormella yhtä aikaa

## Näppäimistö {#keyboard}

Kohdassa **Asetukset → Syötteet → Näppäimistö** voit määrittää työkalujen aktivoinnit osiossa **Pohjassa pidettävät pikanäppäimet**,
asiakirjatoiminnot osioissa **Yleiset** ja **Projekti** sekä [tunnisteen muotoilun](#editing-a-label)
osiossa **Tunniste**.

Valitse toiminto ja paina uutta näppäinyhdistelmää. Jos yhdistelmä on jo käytössä toisella toiminnolla,
muuta ensin kyseistä määritystä. Palauta oletusarvo palautuspainikkeella.
Jos uusi oletusasetus on päivityksen jälkeen ristiriidassa tallentamasi pikanäppäimen kanssa,
oma pikanäppäimesi toimii edelleen. Näppäimistöasetuksissa näkyvät molemmat ristiriidassa olevat toiminnot.

### Pohjassa pidettävät pikanäppäimet

_Oletusasetuksia ei ole. Voit liittää haluamasi näppäimet
**työkalujen aktivointeihin**._

### Yleiset

- `Ctrl` + `N`: Uusi tiedosto
- `Ctrl` + `Shift` + `N`: Uusi tiedosto mallista
- `Ctrl` + `Shift` + `S`: Vie
- `Ctrl` + `Shift` + `E`: Vie tekstinä
- `Ctrl` + `Alt` + `Shift` + `E`: Vie kuvana
- `Ctrl` + `Shift` + `P`: Vie PDF:nä
- `Ctrl` + `Alt` + `E`: Vie SVG:nä
- `Ctrl` + `Alt` + `P`: Avaa paketit
- `Ctrl` + `Alt` + `S`: Avaa asetukset
- `Escape`: Esc

### Projekti

- `Ctrl` + `K`: Avaa haku
- `Ctrl` + `Z`: Kumoa
- `Ctrl` + `Y`: Tee uudelleen
- `Ctrl` + `Shift` + `B`: Avaa taustan asetukset
- `Ctrl` + `S`: Tallenna
- `Alt` + `S`: Muuta polkua
- `Ctrl` + `+`: Lähennä
- `Ctrl` + `-`: Loitonna
- `Ctrl` + `Shift` + `Left`: Kierrä vasemmalle
- `Ctrl` + `Shift` + `Right`: Kierrä oikealle
- Pidä `Shift` + `Space` painettuina ja vedä hiirellä tai kosketuskynällä kiertääksesi piirtoaluetta sen keskipisteen ympäri (määritettävissä kohdassa Asetukset → Syötteet → Näppäimistö → Projekti)
- `F11`: Koko näyttö
- `F12`: Piilota Käyttöliittymä
- `Arrow Right`: Seuraava dia
- `Arrow Left`: Edellinen dia
- `Page Down`: Seuraava sivu
- `Page Up`: Edellinen sivu
- `Ctrl` + `Space`: Keskeytä esitystapa
- `Ctrl` + `A`: Valitse kaikki
- `Ctrl` + `V`: Liitä
- `Ctrl` + (`1` - `0`): Vaihda työkaluun

### Tunnisteen muokkaaminen

Nämä pikanäppäimet toimivat tunnistetta muokattaessa. macOS:ssä ja iOS:ssä voit myös käyttää tunnisteiden oletuspikanäppäimissä
`Command`-näppäintä `Ctrl`-näppäimen sijaan.

| Pikanäppäin            | Muotoiltu teksti | Markdown              |
| ---------------------- | ---------------- | --------------------- |
| `Ctrl` + `B`           | Lihavointi       | Lihavointi            |
| `Ctrl` + `I`           | Kursivointi      | Kursivointi           |
| `Ctrl` + `U`           | Alleviivaa       | —                     |
| `Ctrl` + `Shift` + `X` | Yliviivaus       | Yliviivaus            |
| `Ctrl` + gravis        | —                | Tekstinsisäinen koodi |
| `Ctrl` + `L`           | Tasaa vasemmalle | —                     |
| `Ctrl` + `E`           | Keskitetty       | —                     |
| `Ctrl` + `R`           | Tasaa oikealle   | —                     |
| `Ctrl` + `J`           | Tasaa            | —                     |

Valitse muotoiltava teksti tai käytä pikanäppäintä ennen kirjoittamista. Markdownissa pikanäppäin ympäröi valinnan muotoilumerkeillä
tai sijoittaa kohdistimen niiden väliin.

## Kosketuskynä

### Kosketuskynän asetukset

|                   Ominaisuus |                 Arvot                 | Kuvaus                                                                                                                                                               |
| ---------------------------: | :-----------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|               Vain kynäsyöte | Automaattinen, Aina päällä, Aina pois | Kun vain kosketuskynällä voi piirtää, käsi tai hiiri ei jätä tahattomia jälkiä.                                                                      |
| Näytä Vain kynäsyöte -kytkin |              true, false              | Näyttää muokkaimessa Vain kynäsyöte -pikakytkimen, kun Butterfly tunnistaa kosketuskynän.                                                            |
|                  Ohita paine |     Ei koskaan, Ensimmäinen, Aina     | Määrittää, vaikuttaako kosketuskynän paine viivaan. Asetuksella voi välttää joidenkin kynien epätarkkojen painelukemien vaikutukset. |

### Kosketuskynän pikatoiminnot

Kosketuskynälle on oletuksena määritetty
seuraavat **työkalujen aktivoinnit**:

- `Kosketuskynä`: Kynän normaali käyttö. Oletus on `Aktiivinen työkalu`
- `Käännetty kosketuskynä`: Kynän käyttö käännettynä. Oletuksena on ydinpaketin polkupyyhekumin esiasetus (aiemmin tallennetut määritykset säilyvät)
- `Ensimmäinen`: Kun pidät kynän ensisijaista painiketta painettuna, jos kynä tukee sitä. Oletus on `Kohta työkalupalkissa: 3` (usein
  polkupyyhekumi)
- `Toinen`: Kun pidät kynän toissijaista painiketta painettuna, jos kynä tukee sitä. Oletus on `Kohta työkalupalkissa: 2`

_Kosketuskynän kaikkien **asiakirjatoimintojen** oletusasetus on `Ei mitään`._

- `2× Kosketuskynä`: Kaksoisnapautus kosketuskynällä
- `3× Kosketuskynä`: Kolmoisnapautus kosketuskynällä
- `2× Käännetty kosketuskynä`: Kaksoisnapautus käännetyllä kosketuskynällä
- `3× Käännetty kosketuskynä`: Kolmoisnapautus käännetyllä kosketuskynällä
- `2× Ensimmäinen`: Kaksoisnapautus kosketuskynällä sen ensisijainen painike painettuna
- `3× Ensimmäinen`: Kolmoisnapautus kosketuskynällä sen ensisijainen painike painettuna
- `2× Toinen`: Kaksoisnapautus kosketuskynällä sen toissijainen painike painettuna
- `3× Toinen`: Kolmoisnapautus kosketuskynällä sen toissijainen painike painettuna

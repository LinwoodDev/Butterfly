---
title: Kosketuskynän tuki
---

Tällä sivulla kerrotaan, miten kynäsyöte toimii Butterflyssa tällä hetkellä.

## Tuetut alustat

- **Android ja mobiililaitteet:** Kynäsyöte toimii parhaiten näillä alustoilla, ja niiden tukea kehitetään ensisijaisesti.
- **Työpöytä (Linux):** Flutterin syötetuki rajoittaa tällä hetkellä kynäsyötteen toimintaa.
- **Verkko:** Verkkoversio on usein hyvä vaihtoehto, jos kynä toimii työpöytäsovelluksessa epäjohdonmukaisesti.

## Kynän asetukset

Kynän asetukset löytyvät kohdasta **Asetukset → Syöte → Kynä**:

Muut syötteen ja näkymän säätimet esitellään sivulla [Asetukset](../settings/#inputs-and-view).

- **Vain kynäsyöte** (muutettu versiossa 2.5): auttaa estämään tahattomat jäljet, kun kosketat näyttöä sormella kynää käyttäessäsi.
- **Vain kynä -kytkin kynän tunnistuksen yhteydessä:** Kun kynä havaitaan, Vain kynä -tilan pikakytkin aktivoituu. Voit yhä poistaa sen käytöstä kohdassa **Asetukset → Syöte → Kynä**.
- **Ohita paine:** hyödyllinen, jos painetiedot ovat epäluotettavia. Asetus auttaa, kun Firefox ilmoittaa virheellisen paineen ensimmäisellä kosketuksella.
- **Syötetesti:** näyttää, mitä osoitin- tai kynätapahtumia laite parhaillaan ilmoittaa.

## Kynän pikatoiminnot ja osoitintesti

Butterfly tukee kynän pikatoimintoja. Painikemääritykset voivat vaihdella laitteen ja käyttöjärjestelmän mukaan. Jos pikatoiminnot eivät toimi odotetusti, avaa ensin **Syötetesti** ja tarkista painikkeiden arvot:

Voit liittää painikkeisiin [työkalujen aktivointeja ja asiakirjatoimintoja](../shortcuts/#tool-activators).

- **Ensisijainen painike** näkyy yleensä arvona `10` (`2`).
- **Toissijainen painike** näkyy yleensä arvona `100` (`4`) tai `100000` (`32`).

Arvot vastaavat osoittimen painikelippujen bittejä.

## Sovelluskehyksen tunnetut rajoitukset

Osa kynän ongelmista johtuu siitä, miten Flutter käsittelee syötteitä, eikä suoraan Butterflysta.

- S Pen -kynän seurantaongelma Androidissa: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Kynäongelma Linuxissa: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Jos ongelma koskee sinua, ilmoita siitä myös Butterflyn ongelmanseurannassa. Mainitse alusta, laitemalli ja sovellusversio.

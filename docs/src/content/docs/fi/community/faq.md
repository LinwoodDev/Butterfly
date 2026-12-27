---
title: Usein kysytyt kysymykset
---

Tässä muutamia usein kysyttyjä kysymyksiä.

## Verkko

### Miten voin asentaa web-version?

Voit asentaa verkkoversion napsauttamalla otsikkopalkin asennuspainiketta.
Sen jälkeen voit käyttää sovellusta ilman verkkoyhteyttä.

### Butterfly ei lataudu Brave-selaimessa

Jos käytät Bravea ja Shields-suojauksen sormenjälkitunnistuksen esto on asetettu tasolle ”Aggressive”, vaihda asetukseksi ”Standard” tai pelkkä ”Block Fingerprinting”.
Muuta asetusta napsauttamalla osoiterivin kilpikuvaketta.
Kokeile päivittää selaimesi uusimpaan versioon.

## Mobiili

### S Pen -kynää ei tunnisteta

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Katso nykyinen toiminta ja kiertotavat sivulta [Kosketuskynän tuki](/docs/v2/stylus-support/).

Käytän Flutter-sovelluskehyksen tarjoamaa syötteenkäsittelyä.
Voit seurata ongelman käsittelyä täällä: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly on hidas

Butterflyn suorituskykyä parannetaan jokaisessa päivityksessä, mutta joskus ongelma johtuu laitteestasi.

1. Poista ensin laitteesi virransäästötila käytöstä.
2. Aseta sitten näytön virkistystaajuus suurimpaan mahdolliseen arvoon, jos laitteesi tukee tätä.

Näin Butterfly voi päivittää näkymää nopeammin ja reagoida sujuvammin.

Jos nämä ohjeet eivät auta, kerro ongelmasta rohkeasti Matrixissa (suositus), Discordissa tai GitHubissa.

### Butterfly käynnistyy uudelleen taustalla

Poista akun käytön optimointi käytöstä Butterflyssa.  
Akun käytön optimointi säästää virtaa rajoittamalla sovellusten normaalia toimintaa taustalla.

Esimerkiksi Samsung rajoittaa yleensä voimakkaasti sellaisten sovellusten akunkäyttöä, jotka kaatuvat usein tai ylikuumentavat laitetta.

Jos et tiedä, miten akun käytön optimointi poistetaan käytöstä Butterflyssa, tästä sivustosta voi olla apua: [Dont kill my app!](https://dontkillmyapp.com/)

### iOS-tuki

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterflysta on saatavilla esikatseluversio iOS:lle. Lataa se [tästä](https://butterfly.linwood.dev/downloads/ios). [Lue täältä](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878), miksi sovellusta ei ole saatavilla App Storesta.

## Työpöytä

### Kosketuskynän syötettä ei tunnisteta

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Katso nykyinen toiminta, asetukset ja linkit virheraportteihin sivulta [Kosketuskynän tuki](/docs/v2/stylus-support/).

Käytän Flutter-sovelluskehyksen tarjoamaa syötteenkäsittelyä.
Ongelman käsittelyä voi jo seurata täällä:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Nämä ongelmat ovat jo hieman vanhempia. Verkkoversion pitäisi toistaiseksi toimia hyvin.

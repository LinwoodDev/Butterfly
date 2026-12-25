---
title: Tuonti Microsoft OneNotesta
---

:::note
Tämä toiminto on käytettävissä Butterfly-versiosta 2.6.0-beta.1 alkaen.
:::

Butterfly voi muuntaa Microsoft OneNoten osia ja pakattuja muistikirjoja Butterfly-asiakirjoiksi.

## Tuetut tiedostotyypit

Butterfly tukee seuraavia OneNote-muotoja:

- `.one` – yksittäinen OneNote-osa
- `.onepkg` – pakattu OneNote-muistikirja, jossa on useita osia ja osaryhmiä

Koko muistikirjan siirtoon kätevin muoto on yleensä `.onepkg`. Käytä `.one`-muotoa, kun haluat siirtää vain yhden osan.

Butterfly ei tällä hetkellä voi tuoda suoraan erillisiä `.onetoc2`-tiedostoja eikä OneNoten verkkoversiosta ladattuja ZIP-tiedostoja.

:::note
Säilytä alkuperäiset OneNote-tiedostot, kunnes olet tarkistanut tuodun asiakirjan.
Tuonnin yhteydessä tiedostomuoto muunnetaan, joten kaikkia OneNoten ominaisuuksia ei voi toistaa tarkasti Butterflyssa.
:::

## Vienti OneNoten työpöytäsovelluksesta

Seuraavat ohjeet koskevat Windowsin OneNote-työpöytäsovellusta, joka sisältyy Microsoft 365:een ja Microsoft Officen uusimpiin työpöytäversioihin.

Odota ennen vientiä, että OneNote saa muistikirjan synkronoinnin valmiiksi. Tämä on erityisen tärkeää OneDriveen tai SharePointiin tallennetuille muistikirjoille.

### Koko muistikirjan vienti

1. Avaa muistikirja OneNoten työpöytäsovelluksessa.
2. Valitse vasemmasta yläkulmasta **Tiedosto**.
3. Valitse **Vie**.
4. Valitse kohdasta **Vie nykyinen** vaihtoehto **Muistikirja**.
5. Valitse kohdasta **Valitse muoto** vaihtoehto **OneNote-paketti (`*.onepkg`)**.
6. Valitse **Vie**.
7. Valitse paikallinen kansio ja anna vietävälle tiedostolle nimi.
8. Valitse **Tallenna**.

Nyt voit tuoda luodun `.onepkg`-tiedoston Butterflyhin.

Paketti sisältää muistikirjan osat ja osaryhmät. Butterfly nimeää ja järjestää tuodut sivut tämän rakenteen perusteella.

:::note
Saatavilla olevat muodot voivat vaihdella OneNote-version mukaan. Jos **OneNote-paketti (`*.onepkg`)** ei ole valittavissa, vie osat erillisinä `.one`-tiedostoina alla olevien ohjeiden mukaisesti.
:::

### Yksittäisen osan vienti

1. Avaa muistikirja OneNoten työpöytäsovelluksessa.

2. Valitse vietävä osa.

3. Valitse **Tiedosto**.

4. Valitse **Vie**.

5. Valitse kohdasta **Vie nykyinen** vaihtoehto **Osa**.

6. Valitse kohdasta **Valitse muoto** vaihtoehto **OneNote-osa (`*.one`)**.

   OneNote-versiosta riippuen vaihtoehdon nimi voi olla **OneNote 2010–2016 -osa (`*.one`)**.

7. Valitse **Vie**.

8. Valitse paikallinen kansio ja anna osalle nimi.

9. Valitse **Tallenna**.

Toista vaiheet jokaiselle osalle, jonka haluat siirtää Butterflyhin.

Kun viet osat yksitellen, muistikirjan koko hierarkia ei säily yhdessä tiedostossa. Jokainen `.one`-tiedosto tuodaan erikseen.

### Älä vie PDF-muotoon, kun tarkoitus on tuoda OneNote-sisältöä

OneNoten vientinäkymässä on tarjolla myös esimerkiksi PDF- ja XPS-muodot. Nämä muodot säilyttävät sivujen ulkoasun, mutta eivät OneNoten alkuperäistä rakennetta.

Valitse `.one` tai `.onepkg`, jos haluat Butterflyn muuntavan muokattavaa sisältöä, kuten tekstiä, käsinkirjoitusta, kuvia, taulukoita ja liitteitä.

Käytä PDF-tuontia vain, jos OneNote-sivujen ulkoasu riittää eikä sisältöä tarvitse muokata.

## Vaihtoehto: muistikirjan lataaminen OneNoten verkkoversiosta

Microsoft mahdollistaa muistikirjan lataamisen myös OneNoten verkkoversion kautta.

Tämä menetelmä toimii tällä hetkellä vain henkilökohtaiselle OneDrive-tilille tallennettujen muistikirjojen kanssa. Sitä ei voi käyttää työpaikan tai oppilaitoksen OneDrive-tilille tai SharePointiin tallennetuille muistikirjoille.

1. Avaa OneNoten verkkoversio selaimessa.
2. Etsi haluamasi muistikirja luettelosta.
3. Napsauta muistikirjaa hiiren kakkospainikkeella.
4. Valitse **Vie muistikirja**.
5. Vahvista vienti.
6. Odota, kunnes muistikirja on ladattu.
7. Pura ladattu ZIP-arkisto.

Puretussa muistikirjassa on yleensä kunkin osan oma `.one`-tiedosto sekä sisällysluettelon `.onetoc2`-tiedosto.

Butterfly ei voi vielä tuoda ladattua ZIP-arkistoa tai `.onetoc2`-tiedostoa suoraan. Tuo arkiston sisältämät osien `.one`-tiedostot yksi kerrallaan.

Jos haluat tuoda koko muistikirjan ja säilyttää sen hierarkian mahdollisimman tarkasti, käytä ensisijaisesti Windowsin työpöytäsovelluksen `.onepkg`-vientiä, jos se on saatavilla.

## Tiedoston tuonti Butterflyhin

1. Avaa Butterfly.
2. Avaa olemassa oleva Butterfly-asiakirja tai luo uusi.
3. Avaa **Lisää**-valintaikkuna.
4. Valitse **OneNote**.
5. Valitse viemäsi `.one`- tai `.onepkg`-tiedosto.
6. Odota, kunnes Butterfly on lukenut ja muuntanut tiedoston.
7. Noudata mahdollisten upotettuja XPS-tulosteita koskevien valintaikkunoiden ohjeita.
8. Tarkista tuodut sivut.

Yhdestä `.one`-tiedostosta tuodaan yksi osa. Yksi `.onepkg`-tiedosto voi sisältää useita osia ja osaryhmiä.

Butterfly luo sivun kutakin tuettua OneNote-sivua varten ja pyrkii säilyttämään tuetun sisällön, kuten:

- Teksti ja perusmuotoilut
- Käsinkirjoitus ja kynänvedot
- Kuvat
- Taulukot
- Liitetiedostot
- Asiakirjojen tulostesivut, jos niiden XPS-tiedot voi muuntaa PDF-muotoon

Osien ja osaryhmien nimistä tulee osa Butterflyhin tuotujen sivujen polkuja.

## Tuonnin rajoitukset

OneNote ja Butterfly käyttävät erilaisia asiakirjamalleja. Siksi kaikkien sivujen ulkoasua ei aina voida säilyttää täysin samanlaisena eikä kaikkia osia välttämättä voi muokata.

Tarkista tuonnin jälkeen erityisesti seuraavat asiat:

- Tekstin sijainti ja rivittyminen
- Fontit, joita ei ole asennettu nykyiseen laitteeseen
- Monimutkaiset muotoilut
- Taulukot ja sisäkkäinen sisältö
- Yhtälöt ja harvoin käytetyt OneNote-objektit
- Upotetut tiedostot
- Sivujen taustat
- Tulostetut asiakirjat
- OneNote-sivujen väliset sisäiset linkit
- Salasanalla suojatut tai salatut osat

Tuntemattomat OneNote-objektit ja objektit, joita ei tueta, saatetaan jättää pois. Myös jäsennyksen aikana annetut varoitukset voidaan tallentaa tuodun asiakirjan tai sivun yhteyteen.

Suurten muistikirjojen tuonti voi kestää jonkin aikaa. Paljon kuvia, liitteitä tai asiakirjatulosteita sisältävät muistikirjat vaativat myös enemmän muistia ja levytilaa.

## Asiakirjatulosteet ja XPS-tiedostot

OneNote voi tallentaa lisätyt tiedostotulosteet XPS-tiedostoina. Butterfly näyttää nämä tulosteet PDF-elementteinä, joten XPS-tiedot on ensin muunnettava PDF-muotoon.

### Automaattinen muuntaminen

Työpöytäsovelluksessa Butterfly yrittää ensin suorittaa seuraavan komennon:

```text
xpstopdf
```

Automaattinen muuntaminen toimii vain, jos `xpstopdf` on asennettu ja löytyy järjestelmän `PATH`-ympäristömuuttujan kautta.

Jos komentoa ei löydy tai muuntaminen epäonnistuu, Butterfly opastaa muuntamaan tiedoston manuaalisesti.

Butterflyn verkkoversiossa XPS-tiedostojen automaattinen muuntaminen ei ole käytettävissä.

### Manuaalinen muuntaminen

Kun Butterfly pyytää muuntamaan XPS-tulosteen manuaalisesti:

1. Valitse **Muunna manuaalisesti**.
2. Valitse **Vie XPS**.
3. Tallenna viety `.xps`-tiedosto paikkaan, josta löydät sen helposti.
4. Muunna XPS-tiedosto PDF-muotoon toisella sovelluksella.
5. Palaa Butterflyhin.
6. Napsauta **Valitse muunnettu PDF**.
7. Valitse vastaava PDF-tiedosto.

Ennen tuonnin jatkamista Butterfly tarkistaa, että valittu tiedosto vaikuttaa kelvolliselta PDF-tiedostolta.

Jos peruutat tiedoston valinnan, palaat muunnosikkunaan. Koko OneNote-tuonti ei peruunnu.

Voit valita myös seuraavat vaihtoehdot:

- **Ohita tämä tiedosto** – jättää pois vain nykyisen tulosteen
- **Ohita kaikki XPS-tiedostot** – jättää jäljellä olevat XPS-tulosteet pois ja tuo muistikirjan muun sisällön
- **Vie XPS uudelleen** – tallentaa nykyisestä XPS-tiedostosta toisen kopion

XPS-tulosteen ohittaminen ei ohita OneNote-sivua eikä keskeytä muistikirjan muun sisällön tuontia. Vain kyseinen asiakirjatuloste jää pois.

:::caution[MuPDF ja OneNoten XPS-tiedostot]
MuPDF ei käsittele oikein OneNoten luomia tai upottamia XPS-tiedostoja.

Älä käytä näiden tiedostojen muuntamiseen MuPDF-pohjaisia työkaluja, kuten `mutool`.
Käytä muuta XPS–PDF-muunninta.
:::

Kun useat OneNoten tulostesivut viittaavat samaan XPS-asiakirjaan, Butterfly käyttää jo muunnettua PDF-tiedostoa eikä pyydä toistamaan muunnosta.

## Vianmääritys

### OneNote-vaihtoehto puuttuu Butterflysta

Varmista, että käyttämäsi Butterfly-versio tukee tuontia OneNotesta. Tuonti hyväksyy tiedostot, joiden pääte on `.one` tai `.onepkg`.

### OneNote ei tarjoa `.onepkg`-muotoa

Käytettävissä olevat vientimuodot riippuvat OneNote-versiosta ja tilin asetuksista.

Vie kukin osa erillisenä `.one`-tiedostona. Jos muistikirja on henkilökohtaisessa OneDrivessa, voit myös ladata sen OneNoten verkkoversiosta, purkaa arkiston ja tuoda `.one`-tiedostot erikseen.

### Butterfly pyytää `xpstopdf`-työkalua

Muistikirja sisältää yhden tai useamman XPS-muodossa tallennetun asiakirjatulosteen.

Asenna `xpstopdf` ja varmista, että se löytyy `PATH`-muuttujan kautta, tai muunna tiedosto manuaalisesti.

### Muunnettua PDF-tiedostoa ei hyväksytä

Varmista, että valitsit muunnetun PDF-tiedoston etkä alkuperäistä XPS-tiedostoa tai pelkästään uudelleen nimettyä tiedostoa.

Asiakirja ei muunnu vaihtamalla tiedostopääte muodosta `.xps` muotoon `.pdf`.

### Tuloste puuttuu tuonnin jälkeen

XPS-muunnos on saattanut epäonnistua tai tiedosto on ohitettu. Tuo muistikirja uudelleen ja valitse muunnettu PDF-tiedosto, kun Butterfly avaa muunnosikkunan.

### Sisältöä puuttuu tai sen muotoilu on muuttunut

OneNote-jäsennin tai Butterflyn asiakirjamalli ei ehkä vielä tue kyseistä objektia. Säilytä alkuperäinen OneNote-muistikirja ja vertaa sitä tuonnin tulokseen.

## Kiitokset

Butterflyn OneNote-tuonti käyttää Dart- ja Flutter-sidoksia, jotka perustuvat Rustilla kirjoitettuun avoimen lähdekoodin Microsoft OneNote -tiedostojen jäsentimeen [onenote.rs](https://github.com/msiemens/onenote.rs).

Erityiskiitos Matthias Siemensille ja kaikille `onenote.rs`-projektin osallistujille OneNote-tiedostomuotojen selvittämisestä ja tuen toteuttamisesta.
Ilman heidän projektiaan OneNote-tiedostoja ei voisi tuoda suoraan Butterflyhin.

`onenote.rs` on itsenäinen avoimen lähdekoodin projekti. Sillä ei ole yhteyttä Microsoftiin eikä Microsoftin virallista hyväksyntää.

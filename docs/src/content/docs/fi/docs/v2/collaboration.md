---
title: Yhteistyö
---

:::caution[🧪 Kokeilu]

Tämä ominaisuus on otettava käyttöön kokeellisista asetuksista. Lue lisää [täältä](/community/nightly#experiments).
Kaikki tässä osiossa kuvattu voi muuttua.

:::

## Johdanto

Butterfly on tukenut yhteistyötä 2.0-beetaversiosta lähtien. Useat ihmiset voivat siis muokata samaa tiedostoa yhtä aikaa. Tämä on hyödyllistä, kun haluatte työstää asiakirjaa yhdessä.

## Yhteistyön valinnat

Avaa **Yhteistyön valinnat** kohdasta **Asetukset → Toiminta** tai käytä hammasrataspainiketta, kun aloitat yhteistyöistunnon, liityt siihen tai tarkastelet sitä. Käytä valintoja tulevissa istunnoissa valitsemalla **Tallenna oletukseksi** tai korvaa asetukset nykyisen yhteyden ajaksi valitsemalla **Tallenna tälle istunnolle**.

- **Synkronoi työkalupalkki** jakaa työkalupalkin muutokset. Se on oletuksena pois käytöstä.
- **Synkronoi nykyinen sivu** seuraa sivunvaihtoja. Se on oletuksena pois käytöstä, joten osallistujat voivat työskennellä eri sivuilla. Muutokset päivittyvät silti sille sivulle, jolla ne tehtiin.
- **Synkronoi nykyinen alue** seuraa alueen vaihtoja, kun **Synkronoi nykyinen sivu** on käytössä. Se on oletuksena pois käytöstä.
- **Näytä muiden osallistujien osoittimet** ja **Näytä reaaliaikaiset esikatselut** määräävät, miten näet muiden toiminnan nykyisellä sivulla. Molemmat ovat oletuksena käytössä. Reaaliaikaisten esikatselujen piilottaminen voi parantaa hitaiden laitteiden suorituskykyä.

Työkalupalkin, sivun ja alueen synkronointi edellyttää, että sekä lähettäjä että vastaanottaja ottavat vastaavan asetuksen käyttöön. Istuntokohtaiset asetukset lakkaavat olemasta voimassa, kun katkaiset yhteyden.

## Swamp

Swamp on protokolla, jonka avulla voit jakaa asiakirjasi muiden kanssa etäpalvelimen kautta. Tämä on hyödyllistä, jos toinen käyttäjä on eri verkossa kuin sinä. Palvelin toimii vain välittäjänä eikä voi lukea tietoja, sillä kaikki tiedot salataan päästä päähän.

### Swampin määritys

Luo Swamp-palvelin [Swampin verkkosivustolla](https://swamp.linwood.dev).
Anna nyt palvelimen URL-osoite yhteistyönäkymässä. Osoitteen on oltava muotoa `wss://example.com` tai `ws://example.com`. Huomaa, että verkkoversiossa sallitaan vain suojatut yhteydet. Varmista myös, että palvelimeen saa yhteyden internetistä.

Voit nyt käynnistää palvelimen napsauttamalla `Aloita`. Saamallasi linkillä voit jakaa asiakirjan muiden kanssa. Heidän tarvitsee vain syöttää linkki yhteysikkunaan ja napsauttaa `Yhdistä`. Näin he muodostavat yhteyden palvelimeen ja voivat muokata asiakirjaa.

Butterfly yrittää liittyä vieraana, kun napsautat **Yhdistä** tai avaat kutsulinkin. Jos palvelin vaatii tunnistautumista, Butterfly avaa valintaikkunan käyttöoikeustunnusta varten.

Istunnon järjestäminen voi edellyttää tunnusta, jolla on oikeus luoda huoneita. Jos haluat vaatia tunnuksen järjestäjältä ja sallia vieraiden liittymisen, määritä tunnistautumislähde ja asetukset `SWAMP_AUTH_REQUIRE_CONNECTION=false` ja `SWAMP_AUTH_REQUIRE_CREATE=true`. Katso [Swampin tunnistautumisasetukset](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Valitse **Muista tämän palvelimen tunnus**, jos haluat säilyttää tunnuksen suojatussa tallennustilassa yhteyden muodostuttua. Butterfly muistaa järjestämiseen ja liittymiseen käytetyt tunnukset erikseen. Jos haluat poistaa tunnuksen muistista, poista valinta seuraavan kerran, kun käytät tunnusta yhteyden muodostamiseen. Kutsulinkit eivät sisällä käyttöoikeustunnuksia.

## WebSocket

Butterfly käyttää tietokoneellasi toimivaa WebSocket-palvelinta. Palvelimeen on saatava yhteys internetistä tai lähiverkosta. Asiakas muodostaa yhteyden tähän palvelimeen. Palvelin synkronoi kaikki muutokset ja tapahtumat kaikkien asiakkaiden kanssa.

### Palvelimen määritys

:::note

Tämä palvelintoiminto ei ole käytettävissä verkkoversiossa.

:::

Ota ensin kokeellinen yhteistyötoiminto käyttöön asetuksissa. Avaa sitten asiakirja, jonka haluat jakaa. Napsauta vasemmassa yläkulmassa otsikon oikealla puolella olevaa jakopainiketta. Valintaikkuna avautuu. Napsauta `Käynnistä palvelin`.

Oletuksena palvelin kuuntelee porttia `28005` kaikissa verkkoliitännöissä. Voit muuttaa tätä valintaikkunassa. Varmista, että asiakas saa yhteyden palvelimeen.
Lähiverkossa yhteyden pitäisi toimia ilman erillisiä asetuksia. Jos haluat käyttää palvelinta internetistä, määritä reitittimeen portinohjaus. Lisätietoja on [täällä](https://en.wikipedia.org/wiki/Port_forwarding/).

Jos portinohjaus ei onnistu, voit käyttää esimerkiksi [ngrok](https://ngrok.com/)-palvelua. Se luo tunnelin paikalliseen palvelimeesi. Näin voit helposti jakaa asiakirjan muiden kanssa.

ngrok-komento näyttää tältä:

```bash
ngrok http 28005
```

### Yhteyden muodostaminen palvelimeen

Muodosta nyt yhteys palvelimeen. Siirry aloitussivulle ja napsauta pluspainiketta aivan kuin olisit luomassa uutta asiakirjaa. Valikossa näkyy uusi kohta `Yhdistä`.

Napsauta sitä avataksesi valintaikkunan. Anna tähän yhteyden URL-osoite.
Jos olette samassa verkossa, voit käyttää palvelinta suorittavan tietokoneen paikallista IP-osoitetta.
Osoitteen on oltava muotoa `ws://{ip}:28005`. Korvaa `{ip}` tietokoneen IP-osoitteella. Saat IP-osoitteen selville Windowsissa komennolla `ipconfig` ja Linuxissa komennolla `ifconfig`. Androidissa IP-osoite löytyy Wi-Fi-asetuksista.

Jos olette eri verkoissa, sinun on käytettävä tietokoneen julkista IP-osoitetta. Saat sen selville hakemalla valitsemallasi hakukoneella `what is my IP`. URL-osoitteen tulee olla yllä esitettyä muotoa, mutta siinä käytetään julkista IP-osoitetta.

Jos käytät ngrokia, asetukset poikkeavat hieman tästä. Korvaa `https` arvolla `wss` ja lisää loppuun portti `:28005`. Osoitteen on oltava muotoa `wss://{random}:28005`. Korvaa satunnainen osa ngrokin antamalla arvolla.

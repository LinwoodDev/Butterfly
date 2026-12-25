---
title: Asetukset
---

Avaa **Asetukset** aloitusnäkymän hammasrataspainikkeella tai asiakirjan Butterfly-valikosta. Etsi asetusta nimellä hakukentästä. Monilla asetussivuilla on myös toiminto, jolla osion oletusasetukset voi palauttaa.

## Yleiset ja mukauttaminen

**Yleiset** näyttää nykyisen version sekä linkit julkaisutietoihin, tukeen, lähdekoodiin ja projektin tietoihin. **Mukauttaminen** sisältää sovelluksen teeman, ulkoasun, kielen, käyttöliittymän tiheyden, suuren kontrastin tilan ja tuetuilla alustoilla järjestelmän otsikkopalkin asetukset.

Valitse **Kopioi järjestelmän tiedot**, jos haluat kopioida Butterfly-version, saatavilla olevat laite- ja käyttöjärjestelmätiedot sekä ilmoitetun RAM-muistin määrän. **Ilmoita virheestä** antaa sinun tarkistaa tiedot ja valita, sisällytetäänkö ne GitHub-lomakkeeseen. Kentässä **Relevant log output** näkyvät järjestelmätiedot, nykyinen virhe ja pinon jäljitys, jos ne ovat saatavilla, sekä enintään kolme varoitusta tai virhettä viimeiseltä viideltä minuutilta. Pitkät merkinnät lyhennetään. Poista yksityiset tiedot esikatselusta ennen GitHubin avaamista. Linkki lähettää mukaan valitut tiedot Linwoodille ja GitHubille.

## Toiminta

Valitse, tallentaako Butterfly automaattisesti, tallentaako se viiveellä, pitääkö se Tallenna-painikkeen näkyvissä vai edellyttääkö se käsin tallentamista. Jos valitset viivästetyn automaattisen tallennuksen, määritä tässä myös viive. Voit myös valita, mitä käynnistyksen yhteydessä avataan ja käynnistyykö sovellus koko näytön tilassa.

Toiminta-asetusten **Asiakirjojen tilat** -sivulla voit valita, mitä muokkaimen tilatietoja Butterfly muistaa istuntojen välillä. Se voi muistaa nykyisen sivun, kameran sijainnin, lukitukset, valitun työkalun, navigaattorin, tasot ja alueet. Nämä näkymän ja muokkauksen asetukset ovat erillään asiakirjan sisällöstä.

**Pikkukuvan automaattinen rajaus** määrää, miten **Päivitä pikkukuva suljettaessa** tallentaa viimeksi aktiivisena olleen sivun. Oletusasetus **Koko sivun sisältö** sovittaa kaiken näkyvän sisällön pikkukuvaan. Valitse **Viimeisin näkymä**, jos haluat tallentaa näytölle jättämäsi näkymän. Automaattiset päivitykset ovat uusissa asiakirjoissa aluksi käytössä. Pikkukuvan tallentaminen käsin poistaa ne käytöstä kyseisessä asiakirjassa.

**Yhteistyön valinnat** määrittää työkalupalkin, sivun, alueen, osoittimien ja reaaliaikaisten esikatselujen oletustoiminnan uusissa [yhteistyöistunnoissa](../collaboration/#collaboration-options).

Muut toiminta-asetukset ohjaavat piirtoalueella liikkumista, renderöintiä ja tuodun sisällön sijoittamista. Esimerkiksi **Levitä sivuille** vaikuttaa sivupohjaiseen tuontiin ja **Kuvan mittakaava** muuttaa tuotavien kuvien kokoa.

### Kuvavälimuistin koko

**Asetukset → Toiminta → Kuvavälimuistin koko** rajoittaa kuvien välimuistin muistinkäyttöä **kutakin avointa asiakirjaa kohti**. Suurempi välimuisti voi sujuvoittaa runsaasti kuvia sisältävien muistiinpanojen vieritystä.

Oletusasetus **Automaattinen** valitsee rajan laitteen ilmoittaman RAM-muistin määrän perusteella. Määrä voi olla hieman ilmoitettua nimelliskapasiteettia pienempi.

| Laitteen tyypillinen RAM-muisti | Ilmoitettu RAM-muisti          | Automaattinen raja asiakirjaa kohti |
| ------------------------------- | ------------------------------ | ----------------------------------: |
| 4 GB tai vähemmän               | Alle 5 GiB                     |                             128 MiB |
| 6 GB                            | Vähintään 5 mutta alle 7 GiB   |                             192 MiB |
| 8 GB                            | Vähintään 7 mutta alle 10 GiB  |                             256 MiB |
| 12 GB                           | Vähintään 10 mutta alle 14 GiB |                             384 MiB |
| Vähintään 16 GB                 | Vähintään 14 GiB               |                             512 MiB |

Jos Butterfly ei pysty tunnistamaan RAM-muistin määrää, se käyttää 128 MiB:n rajaa.

Voit määrittää oman rajan vetämällä liukusäädintä tai antamalla tarkan arvon mebitavuina (MiB). **Laajennettu alue** sallii liukusäätimen vetämisen suurempiin arvoihin muuttamatta nykyistä valintaa. Palauta suositeltu raja valitsemalla **Automaattinen** ja sitten **Tallenna**.

## Syötteet ja näkymä {#inputs-and-view}

**Syötteet** sisältää omat sivut hiirelle, kosketukselle, näppäimistölle ja kosketuskynälle. Määritä työkalujen aktivoinnit ja asiakirjatoiminnot, säädä syötteen herkkyyttä ja tarkastele syötetapahtumia osoitintestillä. Tarkat ohjeet löydät sivuilta [Pikanäppäimet](../shortcuts/) ja [Kosketuskynän tuki](../stylus-support/).

**Näkymä** muuttaa muokkaimen asettelua, kuten zoomaussäätimiä, ominaisuuspaneelia, työkalupalkin sijaintia ja kokoa, navigointipalkkia ja navigaattorin esikatseluja. Sen Koti-osiossa voit valita, näytetäänkö tiedostojen pikkukuvat ja tiedostopäätteet. Nämä asetukset vaikuttavat kaikkien asiakirjojen käyttöliittymään. [Apuohjelmien Kamera-välilehti](../utilities/#camera) muuttaa nykyisen asiakirjan näkymää.

**Kameran hallinnan** vaihtoehdot ovat **Väliaikainen matkapuhelimessa** (oletus), **Piilotettu**, **Väliaikainen** ja **Aina**. Tilapäiset säätimet tulevat näkyviin zoomattaessa tai kierrettäessä ja häviävät viiden sekunnin käyttämättömyyden jälkeen. Ne pysyvät näkyvissä, kun käytät säätimiä tai muokkaat arvoa. Väliaikainen matkapuhelimessa pitää säätimet aina näkyvissä suuremmilla näytöillä. Valitse niiden sijainti, asettelu ja kierron näyttötapa erikseen Näkymä-asetuksissa.

## Tiedot ja yhteydet {#data-and-connections}

**Tiedot** sisältää varmuuskopioinnin ja datakansion asetukset, mallien ja pakettien hallinnan, tiedostojen viennin sekä asetusten tuonnin, viennin ja nollauksen. Ennen kuin muutat datakansiota, tarkista sivulta [Tallennus](../storage/#data-directory), missä Butterfly säilyttää asiakirjoja ja uudelleen käytettäviä resursseja.

**Yhteydet** hallitsee ulkoista tallennustilaa tuetuissa laitteelle asennetuissa sovelluksissa. Lisää yhteys, valitse oletusyhteys tai avaa yhteys hallintaa varten. WebDAV-asetukset ja synkronointi offline-tilassa esitellään kohdassa [Etätallennus](../storage/#remote). Yhteydet eivät ole käytettävissä verkkosovelluksessa.

## Kokeet ja lokit

**Kokeet** sisältää valinnaisia ominaisuuksia, jotka voivat muuttua, kuten [yhteistyön](../collaboration/). **Lokit** tarjoaa diagnostiikkatietoja ongelmien selvittämiseen ja virheistä ilmoittamiseen.

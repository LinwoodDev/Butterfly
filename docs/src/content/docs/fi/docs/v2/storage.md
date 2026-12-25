---
title: Tallennustila
sidebar_position: 2
---

Butterflyssa voi tallentaa muistiinpanoja monella tavalla.
Voit käyttää laitteen tallennustilaa tai pilvitallennusta (WebDAV).

## Datakansio {#data-directory}

Datakansioon tallennetaan asiakirjat, mallit ja paketit.
Tietokoneella se sijaitsee polussa `~/Documents/Linwood/Butterfly`.
Mobiililaitteella se on polussa `getExternalFilesDir(null)/Linwood/Butterfly`.
Voit muuttaa sitä myös kohdassa [Asetukset → Tiedot](../settings/#data-and-connections).

Tässä hakemistossa ovat kansiot `Documents`, `Templates` ja `Packs`.

Kun muutat asetusta **Asetukset → Tiedot → Datakansio**, nykyiset sovellustiedot siirtyvät
uuteen hakemistoon. Jos haluat säilyttää nykyisen hakemiston ja selata muita kansioita,
lisää paikallisia yhteyksiä.

## Paikalliset yhteydet {#local}

Avaa laitteelle asennetussa sovelluksessa **Asetukset → Yhteydet → Lisää yhteys → Paikallinen**.
Valitse nimi ja perushakemisto ja valitse sitten **Luo**. Lisää yhteys
jokaiselle tallennuspaikalle, jota haluat selata. Tiedostonäkymän **Lähteet**-valinnalla voit
vaihtaa oletustallennustilan ja yhteyksiesi välillä. Voit myös valita
oletusyhteyden asetuksissa.

Jos yhteyden perushakemisto on `/mnt/data/notes`, sen oletushakemistot ovat
muistiinpanoille `/mnt/data/notes/Documents`, malleille `/mnt/data/notes/Templates` ja paketeille
`/mnt/data/notes/Packs`. Vaihda hakemistoja avaamalla **Lisäasetukset**:

| Asiakirjojen hakemisto                                      | Muistiinpanojen tallennuspaikka                |
| ----------------------------------------------------------- | ---------------------------------------------- |
| Tyhjä                                                       | Asiakirjat eivät ole käytössä tässä yhteydessä |
| `Documents` (Oletusarvo)                 | `/mnt/data/notes/Documents`                    |
| `myfolder`                                                  | `/mnt/data/notes/myfolder`                     |
| `.`                                                         | Suoraan hakemistoon `/mnt/data/notes`          |
| `/mnt/other/notes` (absoluuttinen polku) | `/mnt/other/notes`                             |

Samat säännöt koskevat mallien ja pakettien hakemistokenttiä. Tyhjä kenttä poistaa kyseisen hakemistotyypin käytöstä tältä yhteydeltä
luomatta korvaavaa
kansiota. Käytä arvoa `.`, jos haluat tallentaa tiedostot suoraan peruskansioon.
Jos jätät perushakemiston tyhjäksi, jokaiselle käytössä olevalle hakemistolle on annettava absoluuttinen polku.
Hakemiston valitseminen antaa pääsyn kansioon. Sen sisältämiä tiedostoja
ei tuoda eikä siirretä. Aiemmat yhteydet säilyttävät määritetyn hakemistorakenteensa.

Polut **tiedostonäkymässä** ovat suhteessa valitun lähteen
Documents-hakemistoon. Esimerkiksi `/myfolder/note.bfly` yhteydessä, jonka Documents-hakemisto
on `/mnt/data/notes`, tarkoittaa levyllä polkua `/mnt/data/notes/myfolder/note.bfly`.
Älä anna laitteen koko polkua tiedostonäkymässä tai mallin muistiinpanohakemistossa.
Anna laitepolut yhteyden hakemistoasetuksissa.

### Yhteyksien avaaminen ja poistaminen

Yhteydestä avatun muistiinpanon polun perässä näkyy `@connection_name`,
josta tunnistat lähteen. Kun avaat `.bfly`- tai `.tbfly`-muistiinpanon laitteen tiedostonhallinnasta,
se käyttää laitteen polkua ja tallentuu samaan tiedostoon. Yhteyden nimeä
ei tarvita. Kun tuot muita tiedostomuotoja, tallennus luo uuden Butterfly-muistiinpanon.

Yhteyden poistaminen poistaa Butterflysta vain yhteyden asetukset. Yhdistettyjen hakemistojen muistiinpanoja, malleja tai paketteja
ei poisteta eikä siirretä. Voit selata niitä
lisäämällä yhteyden uudelleen. Jos avoimen asiakirjan yhteys poistettiin, sitä ei voi tallentaa kyseiseen yhteyteen.
Muodosta yhteys uudelleen tai vie muistiinpano toiseen kansioon.

## Web {#web}

Sovelluksen tiedot on tallennettu selaimeesi. Tiedot ovat selaimen paikallisessa tallennustilassa.
Avaa kehittäjän työkalut selaimessasi ja näet niiden tiedot.

## Laitteelle asennetut sovellukset

Oletuksena sovellus tallentaa tiedot asiakirjakansion alikansioon ”Linwood/Butterfly”. Kansio luodaan, kun tallennat tietoja ensimmäisen kerran. Tätä kansiota voidaan muuttaa asetuksissa.

## Etätallennustila {#remote}

:::note

Tämä ominaisuus ei ole käytettävissä verkossa.

:::

Sovelluksen tiedot voi tallentaa etäpalvelimelle. Tämä on hyödyllistä, jos haluat jakaa tietoja muiden ihmisten kanssa tai jos sinulla on useita tietokoneita. Tällä hetkellä vain `WebDAV`-protokolla on tuettu.

Lisää etäpalvelin avaamalla [Asetukset → Yhteydet](../settings/#data-and-connections) ja lisäämällä yhteys.
Lisää etäpalvelimen URL ja käyttäjätunnus ja salasana. Sen jälkeen voit määrittää kansion, jossa tiedot tallennetaan.

WebDAV-osoitteen saat palvelun ohjeista:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (osoitteen tulee olla muotoa `https://nextcloud.example.com/remote.php/dav/files/username/`. Korvaa `username` ja `nextcloud.example.com` oikeilla arvoilla.)

### Nextcloud-ohjeet

#### URL-osoitteen hakeminen

1. Avaa `Tiedostot`
  ![](@assets/img/webDAV/URLstep1.png)
2. Paina sivupalkin alareunan painiketta `Tiedostojen asetukset`
  ![](@assets/img/webDAV/URLstep2.png)
3. Vieritä alas kohtaan `WebDAV` ja kopioi siinä näkyvä koko URL-osoite
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Siirry Butterflyhin ja liitä osoite URL-osoitekenttään
  ![](@assets/img/webDAV/URLstep5.png)

#### Salasanan ja käyttäjänimen hakeminen

1. Avaa Nextcloud-tilisi tiedot painamalla kulmassa olevaa profiilikuvaa
2. Paina sitten `Asetukset`
  ![](@assets/img/webDAV/Name1.png)
3. Vieritä Suojaus-välilehdellä alas kohtaan `Laitteet ja istunnot`
4. Anna sovelluksen nimikenttään haluamasi nimi
   - ”Butterfly-yhteys” on hyvä nimi, koska se on selkeä ja helppo tunnistaa.
5. Paina `Luo uusi sovellussalasana` -painiketta
  ![](@assets/img/webDAV/Name2.png)
6. Tunnistauduttuasi kopioi sivulla näkyvä sovellussalasanan käyttäjätunnus ja liitä se Butterflyn käyttäjätunnuskenttään
  ![](@assets/img/webDAV/Name3.png)
7. Kopioi lopuksi salasana ja liitä se Butterflyn salasanakenttään
  ![](@assets/img/webDAV/Name4.png)

#### Yhteyden määrityksen viimeistely

Kun olet tehnyt edellä mainitut vaiheet, paina `Yhdistä`-painiketta.

Jos kaikki onnistui, ponnahdusikkunan alaosaan ilmestyy uusia valintoja.
![Ponnahdusikkunan luettelon loppuun ilmestyy kaksi uutta syöttökenttää](@assets/img/webDAV/Directory1.jpg)

Anna yhteydelle haluamasi nimi `Nimi`-kenttään.

Kirjoita sitten `Hakemisto`-kenttään, mihin Butterfly tallentaa tiedot tässä pilvitallennustilassa.

Esimerkiksi:
jos kirjoitat arvon `ButterflyDocs` kenttään `Hakemisto`, Butterfly tallentaa kaikki tiedostosi pilvitallennustilan kansioon `ButterflyDocs`.

:::note

- Vältä varmuuden vuoksi erikoismerkkejä kansioiden nimissä
- Butterfly luo kansion, jos sitä ei vielä ole
:::

Kun olet antanut muistiinpanojen tallennuskansion nimen, paina lopuksi `Luo`.

Valmista tuli. Pilvisynkronoinnin pitäisi nyt toimia. 🎉

### Offline-synkronointi {#offline}

Tämän ominaisuuden avulla voit muokata tiedostoja etäpalvelimilla ollessasi offline-tilassa.
Avaa tiedoston tai kansion pikavalikko ja napsauta `Synkronoi`. Tämä lataa tiedoston tai kansion ja tallentaa sen paikallisesti. Synkronoi koko juurihakemisto valitsemalla valintaruutu yhteyttä luodessasi tai avaamalla etäyhteys asetuksista ja valitsemalla valintaruutu Hallitse-osiossa.

On olemassa muutamia rajoituksia:

- Et voi poistaa tiedostoa tai kansiota offline-tilassa.
- Et voi lisätä, muokata tai poistaa malleja ollessasi offline-tilassa.

## Muut tallennustavat

Kun käytät laitteelle asennettua sovellusta, voit synkronoida sen hakemiston myös haluamasi palvelun avulla.
Google Drivelle on [virallinen Windows-sovellus](https://www.google.com/drive/download/) ja Play Kaupassa epävirallisia sovelluksia.
Linuxissa voit myös käyttää järjestelmän omaa etätallennusta ja vaihtaa datakansion sinne tai lisätä uuden ulkoisen tallennustilan napsauttamalla Lisää yhteys -painiketta.

## Tuetut tiedostotyypit {#supported-file-types}

Butterfly tukee SVG-kuvien, Butterfly-muistiinpanojen (.bfly) ja raakamuotoisten Butterfly-muistiinpanojen (.tbfly) tuontia.

Tiedostojen tuonti asiakirjaan ja vientitiedostojen luominen kuvataan sivuilla [Tuonti](../importing/) ja [Vienti](../exporting/).

### Butterfly-muistiinpano (.bfly)

Tätä tiedostomuotoa suositellaan muistiinpanojen tallentamiseen.

Se on ZIP-arkisto, joka sisältää muistiinpanon tiedot pääosin JSON-tiedostoina.
Arkiston JSON-tiedostoja ei ole suunniteltu luettaviksi sellaisinaan.

### Pakkaamaton Butterfly-muistiinpano (.tbfly)

Tätä tiedostomuotoa suositellaan Gitin kaltaisten versionhallintaohjelmistojen kanssa.

Tämä tiedosto **ei** ole ZIP-arkisto vaan _JSON_-tiedosto.
Se sisältää kaikki muistiinpanon tiedot yhdessä selkeästi muotoillussa, helppolukuisessa JSON-tiedostossa. Sen lataaminen on hitaampaa kuin tavallisen Butterfly-muistiinpanon.

### SVG

Tämä tiedostomuoto ei tallenna muistiinpanon tietoja!
Butterfly käsittelee tuotua tiedostoa yhtenä kuvana.

Käytä tätä muotoa _VAIN_, jos muistiinpanoa ei ole tarkoitus muokata Butterflyssa.

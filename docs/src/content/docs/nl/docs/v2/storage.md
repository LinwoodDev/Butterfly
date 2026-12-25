---
title: Opslagruimte
sidebar_position: 2
---

Je kunt notities in Butterfly op verschillende manieren opslaan.
Gebruik de opslagruimte van je apparaat of cloudopslag (WebDAV).

## Gegevensmap {#data-directory}

De gegevensmap bevat je documenten, sjablonen en pakketten.
Op de computer vind je de map in `
/Documents/Linwood/Butterfly`.
Op mobiel is het in `getExternalFilesDir(null)/Linwood/Butterfly`.
Je kunt dit ook wijzigen via [Instellingen → Gegevens](../settings/#data-and-connections).

In deze map vindt u de map `Documenten`, `Templates` en `Packs`.

Als je **Instellingen → Gegevens → Gegevensmap** wijzigt, verhuizen de bestaande appgegevens naar de nieuwe map. Voeg lokale verbindingen toe om andere mappen te bekijken en deze map te behouden.

## Lokale verbindingen {#local}

Open in de geïnstalleerde app **Instellingen → Verbindingen → Verbinding toevoegen → Lokaal**.
Kies een naam en basismap en selecteer **Maken**. Voeg voor elke opslaglocatie die je wilt bekijken een verbinding toe. Wissel via **Bronnen** in de bestandsweergave tussen de standaardopslag en je verbindingen. In de instellingen kun je ook een standaardverbinding kiezen.

Een verbinding met basismap `/mnt/data/notes` bewaart standaard notities in `/mnt/data/notes/Documents`, sjablonen in `/mnt/data/notes/Templates` en pakketten in `/mnt/data/notes/Packs`. Open **Geavanceerd** om deze mappen te wijzigen:

| Documentenmap                                        | Opslaglocatie van notities                    |
| ---------------------------------------------------- | --------------------------------------------- |
| Leeg                                                 | Documenten uitgeschakeld voor deze verbinding |
| `Documents` (Standaard)           | `/mnt/data/notes/Documents`                   |
| `myfolder`                                           | `/mnt/data/notes/myfolder`                    |
| `.`                                                  | Rechtstreeks in `/mnt/data/notes`             |
| `/mnt/other/notes` (absoluut pad) | `/mnt/other/notes`                            |

Dezelfde regels gelden voor de velden voor sjabloon- en pakketmappen. Een leeg veld schakelt dit maptype voor de verbinding uit zonder een vervangende map te maken. Gebruik `.` om bestanden direct in de basismap te bewaren.
Laat je de basismap leeg, geef dan voor elke ingeschakelde map een absoluut pad op.
Door een map te kiezen, krijg je toegang zonder de bestaande bestanden te importeren of te verplaatsen. Bestaande verbindingen behouden hun ingestelde mappenstructuur.

Paden **in de bestandsweergave** zijn relatief ten opzichte van de map Documenten van de gekozen bron. Bij een verbinding met `/myfolder/note.bfly` als bestandspad en `/mnt/data/notes` als documentenmap is het pad op schijf bijvoorbeeld `/mnt/data/notes/myfolder/note.bfly`.
Vul in de bestandsweergave of in de notitiemap van een sjabloon geen volledig apparaatpad in.
Voer apparaatpaden in bij de mapinstellingen van de verbinding.

### Verbindingen openen en verwijderen

Bij een notitie uit een verbinding staat `@connection_name` achter het pad om de bron aan te geven. Een `.bfly`- of `.tbfly`-notitie die je opent via het bestandsbeheer van je apparaat gebruikt het apparaatpad en wordt in hetzelfde bestand opgeslagen. Hiervoor is geen verbindingsnaam nodig. Bij import van andere indelingen ontstaat bij het opslaan een nieuwe Butterfly-notitie.

Als je een verbinding verwijdert, verdwijnt alleen de configuratie uit Butterfly. Notities, sjablonen en pakketten in de gekoppelde mappen blijven op hun plek. Voeg de verbinding opnieuw toe om ze te bekijken. Na verwijdering kun je een geopend document niet meer via die verbinding opslaan. Herstel de verbinding of exporteer de notitie naar een andere map.

## Web {#web}

De applicatiegegevens worden opgeslagen in uw browser. Het wordt opgeslagen in een lokale opslag.
Open de ontwikkelaarshulpmiddelen in uw browser en u zult de gegevens zien.

## Oorspronkelijke platformen

Standaard bewaart de app gegevens in de submap ‘Linwood/Butterfly’ van je documentenmap. De map wordt gemaakt wanneer je voor het eerst gegevens opslaat. Deze map kan worden gewijzigd in de instellingen.

## Externe opslag {#remote}

:::note

Deze functie is niet beschikbaar op het web.

:::

Je kunt de appgegevens op een externe server opslaan. Dit is handig als je de gegevens wilt delen met andere mensen of als je meerdere computers hebt. Momenteel wordt alleen het `WebDAV` protocol ondersteund.

Open [Instellingen → Verbindingen](../settings/#data-and-connections) en voeg een verbinding toe om een externe server te gebruiken.
Voeg de URL van de externe server en de gebruikersnaam en het wachtwoord toe. Daarna kunt u de map opgeven waar de gegevens worden opgeslagen.

Raadpleeg de documentatie voor de WebDAV-URL:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (bijvoorbeeld `https://nextcloud.example.com/remote.php/dav/files/username/`, vervang `username` en `nextcloud.example.com` door de juiste waarden)

### Instructies voor Nextcloud

#### De URL vinden

1. Ga naar `Bestanden`
  ![](@assets/img/webDAV/URLstep1.png)
2. Klik onderaan de zijbalk op `Bestandsinstellingen`
  ![](@assets/img/webDAV/URLstep2.png)
3. Scrol naar `WebDAV` en kopieer de volledige URL
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Ga terug naar Butterfly en plak de URL in het URL-veld
  ![](@assets/img/webDAV/URLstep5.png)

#### Het wachtwoord en de gebruikersnaam vinden

1. Klik op je profielfoto in de hoek om je Nextcloud-accountgegevens te openen.
2. Klik op `Instellingen`
  ![](@assets/img/webDAV/Name1.png)
3. Scrol op het tabblad Beveiliging naar `Apparaten en sessies`.
4. Vul een appnaam naar keuze in.
   - ‘Butterfly-verbinding’ is bijvoorbeeld duidelijk en herkenbaar.
5. Klik op `Nieuw appwachtwoord maken`
  ![](@assets/img/webDAV/Name2.png)
6. Kopieer na de verificatie de gebruikersnaam bij het appwachtwoord en plak die in het veld voor de gebruikersnaam in Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Kopieer ten slotte het wachtwoord en plak het in het wachtwoordveld van Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Het instellen van de verbinding afronden

Klik daarna op `Verbinden`.

Als alles klopt, verschijnen onderaan het venster nieuwe velden.
![Onderaan het venster verschijnen twee invoervelden](@assets/img/webDAV/Directory1.jpg)

Geef deze verbinding een naam naar keuze in het veld `Naam`.

Vul bij `Map` in waar Butterfly de gegevens in deze cloudopslag moet bewaren.

Vul je bijvoorbeeld `ButterflyDocs` in bij `Map`, dan bewaart Butterfly al je bestanden in de cloudmap `ButterflyDocs`.

:::note

- Vermijd voor de zekerheid speciale tekens in mapnamen.
- Butterfly maakt de map als deze nog niet bestaat.
:::

Klik na het invoeren van de mapnaam voor je Butterfly-notities op `Maken`.

Klaar! De synchronisatie met de cloud zou nu moeten werken. 🎉

### Offline synchronisatie {#offline}

Met deze functie kunt u uw bestanden op externe servers bewerken terwijl u offline bent.
Open het pop-upmenu in een bestand of map en klik op `Sync`. Dit zal het bestand of de map downloaden en lokaal opslaan. Om de hele hoofdmap te synchroniseren, klik op het vinkje in het dialoogvenster aanmaken of klik op de afstandsbediening in de instelling en klik op het vinkje in het beheer menu.

Er zijn enkele beperkingen:

- U kunt geen bestand of map verwijderen terwijl u offline bent.
- U kunt templates niet toevoegen, bewerken of verwijderen terwijl u offline bent.

## Andere opslagmethoden

Als je op een native apparaat bent, kun je ook de applicatiemap synchroniseren met je favoriete platform.
Google Drive heeft een [officiële app](https://www.google.com/drive/download/) voor Windows. In de Play Store vind je ook onofficiële apps.
In Linux kun je de ingebouwde externe opslag gebruiken. Stel je gegevensmap daarop in of voeg externe opslag toe via Verbinding toevoegen.

## Ondersteunde bestandstypen {#supported-file-types}

Butterfly kan SVG, Butterfly-notities (.bfly) en onbewerkte Butterfly-notities (.tbfly) importeren.

Zie [Importeren](../importing/) en [Exporteren](../exporting/) voor het toevoegen van bestanden aan documenten en het maken van uitvoerbestanden.

### Butterfly-notitie (.bfly)

Dit is de aanbevolen bestandsindeling voor notities.

Het is een ZIP-archief met gegevens over de notitie, vooral in JSON-bestanden.
De ruwe JSON-bestanden zijn niet opgemaakt voor menselijke lezers.

### Onverpakte Butterfly-notitie (.tbfly)

Gebruik dit bestand bij voorkeur met versiebeheer zoals Git.

Dit is **geen** ZIP-archief, maar een _JSON_-bestand.
Alle gegevens van de notitie staan in één overzichtelijk, leesbaar JSON-bestand. Het laden duurt langer dan bij een gewone Butterfly-notitie.

### SVG

Dit bestandstype bewaart geen gegevens over de notitie!
Butterfly importeert dit bestand als één afbeelding.

Gebruik dit _ALLEEN_ als de notitie niet meer in Butterfly bewerkt mag worden.

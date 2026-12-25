---
title: Lagerplads
sidebar_position: 2
---

Du kan gemme noter i Butterfly på flere måder.
Brug lageret på din enhed eller i skyen (WebDAV).

## Datamappe {#data-directory}

Datamappen indeholder dokumenter, skabeloner og pakker.
På computeren finder du den i `
/Documents/Linwood/Butterfly`.
På mobilen findes den i `getExternalFilesDir(null)/Linwood/Butterfly`.
Du kan også ændre det under [Indstillinger → Data](../settings/#data-and-connections).

I denne mappe finder du undermapperne `Documents`, `Templates` og `Packs`.

Ændrer du **Indstillinger → Data → Datamappe**, flyttes appens eksisterende data til den nye mappe. Tilføj lokale forbindelser for at gennemse andre mapper og beholde denne mappe.

## Lokale forbindelser {#local}

Åbn **Indstillinger → Forbindelser → Tilføj forbindelse → Lokal** i den installerede app.
Vælg navn og basismappe, og vælg **Opret**. Tilføj en forbindelse for hver lagerplacering, du vil gennemse. Brug **Kilder** i filoversigten til at skifte mellem standardlageret og dine forbindelser. Du kan også vælge en standardforbindelse i indstillingerne.

En forbindelse med basismappen `/mnt/data/notes` gemmer som standard noter i `/mnt/data/notes/Documents`, skabeloner i `/mnt/data/notes/Templates` og pakker i `/mnt/data/notes/Packs`. Åbn **Avanceret** for at ændre mapperne:

| Dokumenter mappe                                    | Her gemmes noterne                            |
| --------------------------------------------------- | --------------------------------------------- |
| Tom                                                 | Dokumenter er slået fra for denne forbindelse |
| `Documents` (Standard)           | `/mnt/data/notes/Documents`                   |
| `myfolder`                                          | `/mnt/data/notes/myfolder`                    |
| `.`                                                 | Direkte i `/mnt/data/notes`                   |
| `/mnt/other/notes` (absolut sti) | `/mnt/other/notes`                            |

Samme regler gælder for felterne til skabelon- og pakkemapper. Et tomt felt deaktiverer mappetypen for forbindelsen uden at oprette en erstatningsmappe. Brug `.` for at gemme filer direkte i basismappen.
Hvis basismappen er tom, skal alle aktiverede mapper have en absolut sti.
Valg af en mappe giver adgang til den uden at importere eller flytte filerne. Eksisterende forbindelser bevarer deres mappestruktur.

Stier **i filoversigten** er relative til den valgte kildes Documents-mappe. For eksempel svarer `/myfolder/note.bfly` i en forbindelse med Documents-mappen `/mnt/data/notes` til `/mnt/data/notes/myfolder/note.bfly` på disken.
Angiv ikke hele enhedsstien i filoversigten eller en skabelons notemappe.
Angiv enhedsstier i forbindelsens mappeindstillinger.

### Åbn og fjern forbindelser

En note åbnet via en forbindelse viser `@connection_name` efter stien for at angive kilden. En `.bfly`- eller `.tbfly`-note åbnet fra enhedens filhåndtering bruger enhedens sti og gemmes i samme fil. Den kræver ikke et forbindelsesnavn. Ved import af andre formater oprettes en ny Butterfly-note, når du gemmer.

Fjerner du en forbindelse, slettes kun dens opsætning i Butterfly. Noter, skabeloner og pakker i de tilknyttede mapper slettes eller flyttes ikke. Tilføj forbindelsen igen for at gennemse dem. Et åbent dokument kan ikke gemmes via en fjernet forbindelse. Genopret forbindelsen, eller eksportér noten til en anden mappe.

## Web {#web}

Applikationsdataene er gemt i din browser. De gemmes lokalt i browseren.
Åbn udviklerværktøjerne i din browser, og du vil se data.

## Installerede apps

Som standard gemmer appen data i undermappen ”Linwood/Butterfly” i din dokumentmappe. Mappen oprettes, første gang du gemmer data. Denne mappe kan ændres i indstillingerne.

## Ekstern lagerplads {#remote}

:::note

Denne funktion er ikke tilgængelig på nettet.

:::

Appens data kan gemmes på en fjernserver. Dette er nyttigt, hvis du ønsker at dele data med andre mennesker, eller hvis du har flere computere. I øjeblikket understøttes kun protokollen `WebDAV`.

Tilføj en fjernserver ved at åbne [Indstillinger → Forbindelser](../settings/#data-and-connections) og tilføje en forbindelse.
Tilføj webadressen på den eksterne server og brugernavn og adgangskode. Derefter kan du angive mappen, hvor dataene er gemt.

Find WebDAV-adressen i dokumentationen:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (f.eks. `https://nextcloud.example.com/remote.php/dav/files/username/`, erstat `username` og `nextcloud.example.com` med de korrekte værdier)

### Vejledning til Nextcloud

#### Sådan finder du URL’en

1. Gå til `Filer`
  ![](@assets/img/webDAV/URLstep1.png)
2. Klik på `Filindstillinger` nederst i sidepanelet
  ![](@assets/img/webDAV/URLstep2.png)
3. Rul ned til `WebDAV`, og kopiér hele den viste URL
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Skift til Butterfly, og indsæt adressen i URL-feltet
  ![](@assets/img/webDAV/URLstep5.png)

#### Sådan finder du adgangskoden og brugernavnet

1. Klik på profilbilledet i hjørnet for at se dine kontooplysninger i Nextcloud.
2. Klik derefter på `Indstillinger`
  ![](@assets/img/webDAV/Name1.png)
3. Rul ned til `Enheder og sessioner` på fanen Sikkerhed.
4. Angiv et valgfrit navn i feltet til appens navn.
   - ”Butterfly-forbindelse” er f.eks. et tydeligt og genkendeligt navn.
5. Klik på `Opret ny appadgangskode`
  ![](@assets/img/webDAV/Name2.png)
6. Efter godkendelse skal du kopiere brugernavnet ved appadgangskoden og indsætte det i feltet Brugernavn i Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Kopiér til sidst adgangskoden, og indsæt den i adgangskodefeltet i Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Afslut opsætningen af forbindelsen

Klik derefter på `Opret forbindelse`.

Hvis alt er korrekt, vises nye felter nederst i dialogboksen.
![To nye felter vises nederst i dialogboksen](@assets/img/webDAV/Directory1.jpg)

Giv forbindelsen et valgfrit navn i feltet `Navn`.

Angiv i feltet `Mappe`, hvor Butterfly skal gemme data i skyen.

Skriver du f.eks. `ButterflyDocs` i feltet `Mappe`, gemmer Butterfly alle dine filer i mappen `ButterflyDocs` i skyen.

:::note

- Undgå specialtegn i mappenavne for en sikkerheds skyld.
- Butterfly opretter mappen, hvis den ikke findes.
:::

Klik på `Opret`, når du har angivet navnet på den mappe, hvor Butterfly skal gemme noterne.

Så er du færdig. Nu burde synkronisering med skyen virke. 🎉

### Offline synkronisering {#offline}

Denne funktion giver dig mulighed for at redigere dine filer på eksterne servere, mens du er offline.
Åbn filens eller mappens genvejsmenu, og klik på `Synkroniser`. Dette vil downloade filen eller mappen og gemme den lokalt. Du kan synkronisere hele rodmappen ved at markere afkrydsningsfeltet, når du opretter forbindelsen, eller ved at åbne fjernforbindelsen i indstillingerne og markere afkrydsningsfeltet under Administrer.

Der er et par begrænsninger:

- Du kan ikke slette en fil eller mappe, mens du er offline.
- Du kan ikke tilføje, redigere eller slette skabeloner, mens du er offline.

## Andre lagringsmetoder

Hvis du bruger den installerede app, kan du også synkronisere appens mappe med din foretrukne tjeneste.
Google Drev har [en officiel app](https://www.google.com/drive/download/) til Windows. I Play Butik findes der uofficielle apps.
I Linux kan du også bruge systemets indbyggede fjernlager. Flyt datamappen dertil, eller tilføj et eksternt lager via Tilføj forbindelse.

## Understøttede filtyper {#supported-file-types}

Butterfly kan importere SVG, Butterfly-noter (.bfly) og rå Butterfly-noter (.tbfly).

Se [Import](../importing/) og [Eksport](../exporting/) for at indsætte filer i dokumentet eller oprette outputfiler.

### Butterfly-note (.bfly)

Dette er det anbefalede format til at gemme noter.

Det er et ZIP-arkiv med notens data, især i JSON-filer.
De rå JSON-filer er ikke formateret til at være lette at læse for mennesker.

### Rå Butterfly-note (.tbfly)

Filen anbefales til versionsstyring med f.eks. Git.

Filen er **ikke** et ZIP-arkiv. Den er i _JSON_-format.
Alle notens oplysninger er samlet i én overskuelig, læsevenlig JSON-fil. Den indlæses langsommere end en almindelig Butterfly-note.

### SVG

Denne filtype gemmer ingen oplysninger om noten!
Butterfly importerer filen som ét billede.

Brug _KUN_ formatet, når noten ikke skal ændres i Butterfly.

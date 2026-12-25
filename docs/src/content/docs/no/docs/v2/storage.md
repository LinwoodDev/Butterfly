---
title: Lagring
sidebar_position: 2
---

Det finnes flere måter å lagre notater på i Butterfly.
Du kan bruke lagringsplassen på enheten eller skylagring (WebDAV).

## Datamappe {#data-directory}

Datamappen er mappen der dokumenter, maler og pakker lagres.
På datamaskiner finner du den i `~/Documents/Linwood/Butterfly`.
På mobilen er den i `getExternalFilesDir(null)/Linwood/Butterfly`.
Du kan også endre den under [Innstillinger → Data](../settings/#data-and-connections).

Her finner du undermappene `Documents`, `Templates` og `Packs`.

Endrer du **Innstillinger → Data → Datamappe**, flyttes eksisterende appdata
til den nye mappen. Hvis du vil bla gjennom flere mapper og beholde denne mappen,
kan du legge til lokale tilkoblinger i stedet.

## Lokale tilkoblinger {#local}

I den installerte appen åpner du **Innstillinger → Tilkoblinger → Legg til tilkobling → Lokal**.
Velg et navn og en basismappe, og velg deretter **Opprett**. Legg til en tilkobling for
hvert lagringssted du vil bla gjennom. Bruk **Kilder** i filvisningen for å
bytte mellom standardlagringen og tilkoblingene dine. Du kan også velge en
standardtilkobling i innstillingene.

Som standard lagrer en tilkobling med basismappen `/mnt/data/notes` notater i
`/mnt/data/notes/Documents`, maler i `/mnt/data/notes/Templates` og pakker
i `/mnt/data/notes/Packs`. Åpne **Avansert** for å endre disse mappene:

| Dokumentmappe                                         | Hvor notater lagres                             |
| ----------------------------------------------------- | ----------------------------------------------- |
| Tom                                                   | Dokumenter er deaktivert for denne tilkoblingen |
| `Documents` (Standard)             | `/mnt/data/notes/Documents`                     |
| `myfolder`                                            | `/mnt/data/notes/myfolder`                      |
| `.`                                                   | Direkte i `/mnt/data/notes`                     |
| `/mnt/other/notes` (absolutt bane) | `/mnt/other/notes`                              |

De samme reglene gjelder for mappefeltene for maler og pakker. Et tomt felt
deaktiverer den aktuelle mappetypen for tilkoblingen uten å opprette en ny
mappe. Bruk `.` for å lagre filer direkte i basismappen.
Hvis du lar basismappen stå tom, må alle aktiverte mapper ha en absolutt bane.
Når du velger en mappe, får du tilgang til den uten at eksisterende filer
importeres eller flyttes. Eksisterende tilkoblinger beholder mappeoppsettet sitt.

Baner **i filvisningen** er relative til dokumentmappen til den valgte
kilden. Eksempelvis betyr `/myfolder/note.bfly` i en tilkobling med dokumentmappen
`/mnt/data/notes` at filen ligger på `/mnt/data/notes/myfolder/note.bfly` på disken.
Ikke skriv inn hele banen på enheten i filvisningen eller i notatmappen til en mal.
Skriv i stedet inn baner på enheten i mappeinnstillingene for tilkoblingen.

### Åpne og fjerne tilkoblinger

Når du åpner et notat fra en tilkobling, vises `@connection_name` etter banen for å
angi kilden. Et notat i formatet `.bfly` eller `.tbfly` som åpnes fra enhetens
filbehandler, bruker banen på enheten og lagres tilbake i samme fil. Det trenger ikke noe
tilkoblingsnavn. Når du importerer andre formater, opprettes et nytt Butterfly-notat ved lagring.

Fjerner du en tilkobling, fjernes bare oppsettet for den fra Butterfly. Ingen notater, maler eller pakker i de tilkoblede mappene
slettes eller flyttes. Legg til
tilkoblingen igjen for å bla gjennom dem. Et åpent dokument kan ikke lagres via en fjernet tilkobling.
Koble til på nytt eller eksporter notatet til en annen mappe.

## Nettversjon {#web}

Appdataene lagres i nettleseren. De ligger i nettleserens lokale lager.
Åpne utviklerverktøyene i nettleseren din og du vil se dataene.

## Installerte apper

Som standard lagrer appen data i undermappen «Linwood/Butterfly» i dokumentmappen din. Denne mappen opprettes første gang du lagrer data. Denne mappen kan endres i innstillingene.

## Ekstern lagring {#remote}

:::note

Denne funksjonen er ikke tilgjengelig i nettversjonen.

:::

Appdataene kan lagres på en ekstern server. Dette er nyttig hvis du vil dele dataene med andre personer, eller hvis du har flere datamaskiner. For øyeblikket støttes bare `WebDAV`-protokollen.

Åpne [Innstillinger → Tilkoblinger](../settings/#data-and-connections) og legg til en tilkobling for å legge til en ekstern server.
Skriv inn URL-en til den eksterne serveren samt brukernavn og passord. Deretter kan du angi mappen der dataene skal lagres.

Se dokumentasjonen for å finne WebDAV-adressen:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (adressen bør se slik ut: `https://nextcloud.example.com/remote.php/dav/files/username/`. Bytt ut `username` og `nextcloud.example.com` med riktige verdier)

### Veiledning for Nextcloud

#### Slik finner du nettadressen

1. Gå til `Files`
  ![](@assets/img/webDAV/URLstep1.png)
2. Trykk på knappen `Files settings` nederst i sidepanelet
  ![](@assets/img/webDAV/URLstep2.png)
3. Rull ned til delen `WebDAV` og kopier hele URL-en som vises der
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Bytt til Butterfly og lim inn URL-en i URL-feltet
  ![](@assets/img/webDAV/URLstep5.png)

#### Slik finner du passord og brukernavn

1. Åpne kontoinformasjonen i Nextcloud ved å trykke på profilbildet i hjørnet
2. Trykk deretter på `Settings`
  ![](@assets/img/webDAV/Name1.png)
3. Rull ned til `Devices & sessions` på fanen Sikkerhet
4. Skriv inn et valgfritt navn i feltet for appnavn
   - «Butterfly-tilkobling» er et godt navn fordi det er tydelig og lett å kjenne igjen.
5. Trykk på knappen `Create new app password`
  ![](@assets/img/webDAV/Name2.png)
6. Etter autentisering kopierer du brukernavnet for app-passordet fra siden og limer det inn i brukernavnfeltet i Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Kopier til slutt passordet og lim det inn i passordfeltet i Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Fullfør oppsettet av tilkoblingen

Når du har gjort dette, trykker du på knappen `Connect`.

Hvis alt er riktig, vises det nå nye felt lenger ned i dialogboksen.
![To nye felt vises lenger ned i listen i dialogboksen](@assets/img/webDAV/Directory1.jpg)

Gi tilkoblingen et valgfritt navn i feltet `Name`.

I feltet `Directory` angir du deretter hvor i skylageret Butterfly skal lagre innholdet.

Eksempel:
Skriver du `ButterflyDocs` i feltet `Directory`, lagrer Butterfly alle filene i mappen `ButterflyDocs` i skylageret ditt.

:::note

- Unngå spesialtegn i mappenavn for sikkerhets skyld
- Butterfly oppretter mappen hvis den ikke finnes
:::

Når du har skrevet inn navnet på mappen der Butterfly skal lagre notatene, trykker du på `Create`.

Da er du ferdig. Synkronisering med skyen skal nå fungere. 🎉

### Frakoblet synkronisering {#offline}

Denne funksjonen lar deg redigere dine filer på eksterne servere mens du er frakoblet.
Åpne popup-menyen på en fil eller mappe og klikk på `Sync`. Da lastes filen eller mappen ned og lagres lokalt. For å synkronisere hele rotmappen klikker du på avmerkingsboksen når du oppretter tilkoblingen. Du kan også velge den eksterne tilkoblingen i innstillingene og merke av under Administrer.

Det finnes noen begrensninger:

- Du kan ikke slette en fil eller mappe mens du er frakoblet.
- Du kan ikke legge til, redigere eller slette maler mens du er frakoblet.

## Andre lagringsmetoder

Bruker du den installerte appen, kan du også synkronisere appmappen med plattformen du foretrekker.
Google Drive har [en offisiell app](https://www.google.com/drive/download/) for Windows, og det finnes uoffisielle apper i Play Store.
På Linux kan du også bruke systemets innebygde støtte for ekstern lagring og flytte datamappen dit, eller legge til et nytt eksternt lagringssted med knappen for å legge til en tilkobling.

## Støttede filtyper {#supported-file-types}

Butterfly støtter import av SVG, Butterfly-notater (.bfly) og rå Butterfly-notater (.tbfly).

Se [Import](../importing/) og [Eksport](../exporting/) for å lære hvordan du henter filer inn i et dokument eller lager filer fra det.

### Butterfly-notat (.bfly)

Vi anbefaler dette filformatet når du lagrer notater.

Det er et ZIP-arkiv med informasjon om notatet, hovedsakelig i JSON-filer.
Disse JSON-filene er ikke tilrettelagt for å leses direkte av mennesker.

### Rått Butterfly-notat (.tbfly)

Vi anbefaler denne filtypen for versjonskontrollsystemer som Git.

Dette er **ikke** et ZIP-arkiv, men en _JSON_-fil.
All informasjon om notatet er samlet i én pent formatert JSON-fil som er lett å lese. Den tar lengre tid å laste inn enn et vanlig Butterfly-notat.

### SVG

Denne filtypen lagrer ingen informasjon om notatet!
Når filen importeres til Butterfly, behandles den som ett enkelt bilde.

Bruk dette _BARE_ når notatet ikke skal endres i Butterfly.

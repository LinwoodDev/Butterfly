---
title: Import fra Microsoft OneNote
---

:::note
Denne funktion er kun tilgængelig i Butterfly 2.6.0-beta.1 og nyere.
:::

Butterfly kan konvertere sektioner og pakkede notesbøger fra Microsoft OneNote til Butterfly-dokumenter.

## Understøttede filtyper

Butterfly understøtter følgende OneNote-formater:

- `.one` — en enkelt OneNote-sektion
- `.onepkg` — en pakket OneNote-notesbog med flere sektioner og sektionsgrupper

Hvis du vil overføre en hel notesbog, er `.onepkg` normalt det nemmeste format at bruge. Brug `.one`, hvis du kun vil overføre én sektion.

Butterfly kan endnu ikke importere enkeltstående `.onetoc2`-filer eller ZIP-filer hentet fra OneNote på internettet direkte.

:::note
Gem de oprindelige OneNote-filer, indtil du har gennemgået det importerede dokument.
Filerne konverteres under importen, og visse OneNote-funktioner kan ikke gengives nøjagtigt i Butterfly.
:::

## Eksport fra OneNote-skrivebordsappen

Vejledningen nedenfor gælder OneNote-skrivebordsappen til Windows, der følger med Microsoft 365 og nyere skrivebordsversioner af Microsoft Office.

Vent med at eksportere, til OneNote er færdig med at synkronisere notesbogen. Det er især vigtigt for notesbøger på OneDrive eller SharePoint.

### Eksport af en hel notesbog

1. Åbn notesbogen i OneNote-skrivebordsappen.
2. Vælg **Filer** øverst til venstre.
3. Vælg **Eksporter**.
4. Under **Eksportér aktuelle** skal du vælge **Notesbog**.
5. Under **Vælg format** skal du vælge **OneNote-pakke (`*.onepkg`)**.
6. Vælg **Eksporter**.
7. Vælg en lokal mappe, og angiv et navn til den eksporterede fil.
8. Vælg **Gem**.

Du kan nu importere den oprettede `.onepkg`-fil i Butterfly.

Pakken indeholder notesbogens sektioner og sektionsgrupper. Butterfly bruger denne struktur til at navngive og organisere de importerede sider.

:::note
De tilgængelige formater kan variere mellem OneNote-versioner. Hvis **OneNote-pakke (`*.onepkg`)** ikke vises, skal du følge vejledningen nedenfor og eksportere sektionerne enkeltvis som `.one`-filer.
:::

### Eksport af en enkelt sektion

1. Åbn notesbogen i OneNote-skrivebordsappen.

2. Vælg den sektion, du vil eksportere.

3. Vælg **Fil**.

4. Vælg **Eksporter**.

5. Under **Eksportér aktuelle** skal du vælge **Sektion**.

6. Under **Vælg format** skal du vælge **OneNote-sektion (`*.one`)**.

   Afhængigt af din OneNote-version kan indstillingen hedde **OneNote 2010–2016-sektion (`*.one`)**.

7. Vælg **Eksporter**.

8. Vælg en lokal mappe, og angiv et navn til sektionen.

9. Vælg **Gem**.

Gentag trinnene for hver sektion, du vil flytte til Butterfly.

Hvis du eksporterer sektionerne enkeltvis, bevares hele notesbogens hierarki ikke i én fil. Hver `.one`-fil importeres separat.

### Undgå at eksportere til PDF ved import fra OneNote

På eksportskærmen i OneNote kan du også vælge formater som PDF og XPS. Disse formater gemmer sidernes udseende, men bevarer ikke den oprindelige OneNote-struktur.

Vælg `.one` eller `.onepkg`, hvis Butterfly skal konvertere redigerbart indhold som tekst, håndskrift, billeder, tabeller og vedhæftede filer.

Brug kun PDF-import, hvis det er tilstrækkeligt at kunne se OneNote-siderne uden at redigere dem.

## Alternativ metode: Hent en notesbog fra OneNote på internettet

Microsoft tilbyder også at hente notesbøger via OneNote på internettet.

Denne metode kan i øjeblikket kun bruges til notesbøger på en personlig OneDrive-konto. Den er ikke tilgængelig for notesbøger på en OneDrive-konto til arbejde eller skole eller på SharePoint.

1. Åbn OneNote på internettet i en browser.
2. Find notesbogen på listen over notesbøger.
3. Højreklik på notesbogen.
4. Vælg **Eksportér notesbog**.
5. Bekræft eksporten.
6. Vent, til notesbogen er hentet.
7. Pak den hentede ZIP-fil ud.

Den udpakkede notesbog indeholder normalt en `.one`-fil for hver sektion og en `.onetoc2`-fil med indholdsfortegnelsen.

Butterfly kan endnu ikke importere den hentede ZIP-fil eller `.onetoc2`-filen direkte. Importér `.one`-filerne med sektionerne én ad gangen.

Vil du importere hele notesbogen og bevare mest muligt af hierarkiet, så vælg om muligt eksport til `.onepkg` i skrivebordsappen til Windows.

## Import af filen i Butterfly

1. Åbn Butterfly.
2. Åbn et eksisterende Butterfly-dokument, eller opret et nyt.
3. Åbn dialogboksen **Tilføj**.
4. Vælg **OneNote**.
5. Vælg den eksporterede `.one`- eller `.onepkg`-fil.
6. Vent, mens Butterfly læser og konverterer filen.
7. Følg anvisningerne i eventuelle dialogbokse om indlejrede XPS-udskrifter.
8. Gennemgå de importerede sider.

En `.one`-fil importerer én sektion. En `.onepkg`-fil kan indeholde flere sektioner og sektionsgrupper.

Butterfly opretter en side for hver understøttet OneNote-side og forsøger at bevare det understøttede indhold, bl.a.:

- Tekst og grundlæggende tekstformatering
- Håndskrift og pennestrøg
- Billeder
- Tabeller
- Vedhæftede filer
- Udskrevne dokumentsider, hvis deres XPS-data kan konverteres til PDF

Navnene på sektioner og sektionsgrupper indgår i stierne til de importerede Butterfly-sider.

## Begrænsninger ved import

OneNote og Butterfly bruger forskellige dokumentmodeller. Derfor kan importen ikke garantere, at alle sider får nøjagtigt samme udseende, eller at alt kan redigeres.

Efter importen bør du især kontrollere følgende:

- Tekstplacering og linjeskift
- Skrifttyper, der ikke er installeret på enheden
- Kompleks formatering
- Tabeller og indlejret indhold
- Ligninger og sjældent brugte OneNote-objekter
- Indlejrede filer
- Sidebaggrunde
- Udskrevne dokumenter
- Interne links mellem OneNote-sider
- Adgangskodebeskyttede eller krypterede sektioner

Ukendte OneNote-objekter og objekter, der ikke understøttes, kan blive udeladt. Advarsler fra filanalysen kan også blive gemt sammen med det importerede dokument eller den importerede side.

Det kan tage lidt tid at importere store notesbøger. Notesbøger med mange billeder, vedhæftede filer eller udskrevne dokumenter kræver også mere hukommelse og diskplads.

## Udskrevne dokumenter og XPS-filer

OneNote kan gemme indsatte filudskrifter som XPS-filer. Butterfly viser disse udskrifter som PDF-elementer, så XPS-dataene skal først konverteres til PDF.

### Automatisk konvertering

I den indbyggede skrivebordsapp prøver Butterfly først at køre følgende kommando:

```text
xpstopdf
```

Automatisk konvertering virker kun, hvis `xpstopdf` er installeret og tilgængelig via systemets `PATH`.

Hvis kommandoen mangler, eller konverteringen mislykkes, guider Butterfly dig gennem en manuel konvertering.

Webversionen af Butterfly understøtter ikke automatisk XPS-konvertering.

### Manuel konvertering

Når Butterfly beder dig om at konvertere en XPS-udskrift manuelt:

1. Vælg **Konvertér manuelt**.
2. Vælg **Eksportér XPS**.
3. Gem den eksporterede `.xps`-fil et sted, hvor du let kan finde den igen.
4. Konvertér XPS-filen til PDF med et andet program.
5. Gå tilbage til Butterfly.
6. Klik på **Vælg konverteret PDF**.
7. Vælg den tilhørende PDF-fil.

Butterfly kontrollerer, om den valgte fil ser ud til at være en gyldig PDF, før importen fortsætter.

Hvis du annullerer filvalget, vender du tilbage til konverteringsdialogen. Hele OneNote-importen annulleres ikke.

Du kan også vælge:

- **Spring denne fil over** — udelad kun den aktuelle udskrift
- **Spring alle XPS-filer over** — udelad alle resterende XPS-udskrifter, og importér resten af notesbogen
- **Eksportér XPS igen** — gem endnu en kopi af den aktuelle XPS-fil

Hvis du springer en XPS-udskrift over, importeres OneNote-siden stadig, og importen af resten af notesbogen fortsætter. Kun den pågældende udskrift udelades.

:::caution[MuPDF og XPS-filer fra OneNote]
MuPDF kan ikke håndtere XPS-filer, der er oprettet eller indlejret af OneNote, korrekt.

Brug ikke værktøjer baseret på MuPDF, herunder `mutool`, til at konvertere disse filer.
Brug et andet værktøj til at konvertere XPS til PDF.
:::

Hvis flere udskriftssider i OneNote henviser til samme XPS-dokument, genbruger Butterfly den konverterede PDF, så du kun skal konvertere filen én gang.

## Fejlfinding

### OneNote mangler i Butterfly

Kontrollér, at din version af Butterfly understøtter import fra OneNote. Du kan importere filer med filtypenavnet `.one` eller `.onepkg`.

### OneNote tilbyder ikke formatet `.onepkg`

De tilgængelige eksportformater afhænger af din OneNote-udgave og kontoopsætning.

Eksportér i stedet hver sektion som en `.one`-fil. Hvis notesbogen ligger på dit personlige OneDrive, kan du også hente den via OneNote på internettet, pakke arkivet ud og importere `.one`-filerne enkeltvis.

### Butterfly beder om `xpstopdf`

Notesbogen indeholder en eller flere udskrifter gemt som XPS.

Installér `xpstopdf`, og sørg for, at værktøjet kan findes via `PATH`, eller brug manuel konvertering.

### Den konverterede PDF afvises

Kontrollér, at du har valgt den konverterede PDF og ikke den oprindelige XPS-fil eller en fil, der blot er omdøbt.

Det er ikke nok at ændre filtypenavnet fra `.xps` til `.pdf` for at konvertere dokumentet.

### Der mangler en udskrift efter importen

XPS-konverteringen kan være mislykkedes, eller filen kan være blevet sprunget over. Importér notesbogen igen, og vælg en konverteret PDF, når Butterfly viser konverteringsdialogen.

### Noget indhold mangler eller er formateret anderledes

OneNote-parseren eller Butterflys dokumentmodel understøtter muligvis endnu ikke objektet. Gem den oprindelige OneNote-notesbog, og sammenlign den med resultatet af importen.

## Tak

Butterflys OneNote-import bruger Dart- og Flutter-bindinger baseret på [onenote.rs](https://github.com/msiemens/onenote.rs), en open source-parser til Microsoft OneNote-filer skrevet i Rust.

En særlig tak til Matthias Siemens og alle bidragyderne til `onenote.rs` for deres arbejde med at forstå og implementere OneNotes filformater.
Uden deres projekt ville det ikke være muligt at importere OneNote-filer direkte i Butterfly.

`onenote.rs` er et uafhængigt open source-projekt uden tilknytning til eller godkendelse fra Microsoft.

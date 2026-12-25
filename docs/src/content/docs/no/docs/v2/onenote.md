---
title: Import fra Microsoft OneNote
---

:::note
Denne funksjonen er bare tilgjengelig i Butterfly 2.6.0-beta.1 og nyere.
:::

Butterfly kan konvertere inndelinger og pakkede notatblokker fra Microsoft OneNote til
Butterfly-dokumenter.

## Støttede filtyper

Butterfly støtter disse OneNote-formatene:

- `.one` – én OneNote-inndeling
- `.onepkg` – en pakket OneNote-notatblokk med flere inndelinger og
  inndelingsgrupper

For å overføre en hel notatblokk er `.onepkg` vanligvis det mest praktiske
formatet. Bruk `.one` når du bare vil overføre én inndeling.

Butterfly kan foreløpig ikke importere enkeltstående `.onetoc2`-filer eller ZIP-filer
lastet ned fra OneNote på nettet direkte.

:::note
Behold de opprinnelige OneNote-filene til du har gått gjennom det importerte dokumentet.
Importen innebærer en konvertering, og enkelte OneNote-funksjoner kan ikke gjengis
helt nøyaktig i Butterfly.
:::

## Eksport fra OneNote-skrivebordsappen

Instruksjonene nedenfor gjelder OneNote-skrivebordsappen for Windows,
slik den følger med Microsoft 365 og nyere skrivebordsversjoner av Microsoft
Office.

La OneNote synkronisere notatblokken ferdig før du eksporterer. Dette er
særlig viktig for notatblokker lagret i OneDrive eller SharePoint.

### Eksportere en hel notatblokk

1. Åpne notatblokken i OneNote-skrivebordsappen.
2. Velg **Fil** øverst til venstre.
3. Velg **Eksporter**.
4. Velg **Notatblokk** under **Eksporter gjeldende**.
5. Under **Velg format** velger du **OneNote-pakke (`*.onepkg`)**.
6. Velg **Eksporter**.
7. Velg en lokal mappe og skriv inn et navn på den eksporterte filen.
8. Velg **Lagre**.

Du kan nå importere den resulterende `.onepkg`-filen i Butterfly.

Pakken inneholder notatblokkens inndelinger og inndelingsgrupper. Butterfly
bruker denne strukturen til å navngi og organisere de importerte sidene.

:::note
Tilgjengelige formater kan variere mellom OneNote-versjoner. Hvis **OneNote-pakke
(`*.onepkg`)** ikke vises, eksporterer du inndelingene hver for seg som `.one`-filer
ved å følge instruksjonene nedenfor.
:::

### Eksportere én inndeling

1. Åpne notatblokken i OneNote-skrivebordsappen.

2. Velg inndelingen du vil eksportere.

3. Velg **Fil**.

4. Velg **Eksporter**.

5. Under **Eksporter gjeldende** velger du **Inndeling**.

6. Under **Velg format** velger du **OneNote-inndeling (`*.one`)**.

   Avhengig av OneNote-versjonen kan dette alternativet hete
   **OneNote 2010–2016-inndeling (`*.one`)**.

7. Velg **Eksporter**.

8. Velg en lokal mappe og skriv inn et navn på inndelingen.

9. Velg **Lagre**.

Gjenta trinnene for hver inndeling du vil flytte til Butterfly.

Hvis du eksporterer inndelingene enkeltvis, bevares ikke hele notatblokkens
hierarki i én fil. Hver `.one`-fil importeres separat.

### Ikke eksporter som PDF for OneNote-import

I eksportvisningen i OneNote finner du også formater som PDF og XPS. Disse
formatene inneholder en gjengitt kopi av sidene uten den opprinnelige
OneNote-strukturen.

Velg `.one` eller `.onepkg` når du vil at Butterfly skal konvertere redigerbart innhold
som tekst, håndskrift, bilder, tabeller og vedlegg.

Bruk bare PDF-import når det holder med en visuell kopi av OneNote-sidene
som ikke kan redigeres.

## Alternativ: Last ned en notatblokk fra OneNote på nettet

Microsoft lar deg også laste ned notatblokker via OneNote på nettet.

Denne metoden er foreløpig begrenset til notatblokker lagret på en personlig
OneDrive-konto. Den er ikke tilgjengelig for notatblokker lagret på en jobb- eller skolekonto
i OneDrive eller i SharePoint.

1. Åpne OneNote på nettet i en nettleser.
2. Finn notatblokken i listen over notatblokker.
3. Høyreklikk på notatblokken.
4. Velg **Eksporter notatblokk**.
5. Bekreft eksporten.
6. Vent til notatblokken er lastet ned.
7. Pakk ut det nedlastede ZIP-arkivet.

Den utpakkede notatblokken inneholder vanligvis separate `.one`-filer for inndelinger og
en `.onetoc2`-fil med innholdsfortegnelsen.

Butterfly kan foreløpig ikke importere det nedlastede ZIP-arkivet eller
`.onetoc2`-filen direkte. Importer de medfølgende `.one`-filene én om
gangen.

Hvis du vil importere en hel notatblokk og bevare mer av hierarkiet, bør du velge
`.onepkg`-eksport fra Windows-skrivebordsappen når alternativet er
tilgjengelig.

## Importere filen i Butterfly

1. Åpne Butterfly.
2. Åpne et eksisterende Butterfly-dokument eller opprett et nytt.
3. Åpne dialogboksen **Legg til**.
4. Velg **OneNote**.
5. Velg den eksporterte `.one`- eller `.onepkg`-filen.
6. Vent mens Butterfly leser og konverterer filen.
7. Fullfør eventuelle dialoger om innebygde XPS-utskrifter.
8. Gå gjennom de importerte sidene.

En `.one`-fil importerer én inndeling. En `.onepkg`-fil kan inneholde flere
inndelinger og inndelingsgrupper.

Butterfly oppretter en side for hver OneNote-side som støttes, og prøver å
bevare støttet innhold, blant annet:

- Tekst og enkel rik tekst-formatering
- Håndskrift og pennestrøk
- Bilder
- Tabeller
- Vedlagte filer
- Utskrevne dokumentsider når XPS-dataene kan konverteres til PDF

Navn på inndelinger og inndelingsgrupper brukes i banene til de importerte
Butterfly-sidene.

## Begrensninger ved import

OneNote og Butterfly bruker ulike dokumentmodeller. Importverktøyet kan derfor
ikke garantere en pikselnøyaktig eller fullt redigerbar kopi av hver side.

Etter import bør du særlig kontrollere:

- Tekstplassering og linjebryting
- Skrifter som ikke er installert på den aktuelle enheten
- Kompleks formatering
- Tabeller og nøstet innhold
- Ligninger og uvanlige OneNote-objekter
- Innebygde filer
- Sidebakgrunner
- Utskrevne dokumenter
- Interne lenker mellom OneNote-sider
- Passordbeskyttede eller krypterte inndelinger

Ukjente OneNote-objekter eller objekter som ikke støttes, kan bli utelatt. Advarsler fra parseren kan
også lagres sammen med det importerte dokumentet eller den importerte siden.

Det kan ta litt tid å importere store notatblokker. Notatblokker med mange
bilder, vedlegg eller dokumentutskrifter krever også mer minne og
diskplass.

## Dokumentutskrifter og XPS-filer

OneNote kan lagre innsatte filutskrifter som XPS-filer. Butterfly viser
disse utskriftene som PDF-elementer, så XPS-dataene må først konverteres til
PDF.

### Automatisk konvertering

I skrivebordsappen prøver Butterfly først å kjøre følgende
kommando:

```text
xpstopdf
```

Automatisk konvertering fungerer bare når `xpstopdf` er installert og tilgjengelig
via systemets `PATH`.

Hvis kommandoen mangler eller konverteringen mislykkes, åpner Butterfly veiviseren for manuell
konvertering.

Automatisk XPS-konvertering er ikke tilgjengelig i nettversjonen av Butterfly.

### Manuell konvertering

Når Butterfly ber deg konvertere en XPS-utskrift manuelt:

1. Velg **Konverter manuelt**.
2. Velg **Eksporter XPS**.
3. Lagre den eksporterte `.xps`-filen et sted du finner den igjen.
4. Konverter XPS-filen til PDF med en ekstern app.
5. Gå tilbake til Butterfly.
6. Velg **Velg konvertert PDF**.
7. Velg den tilhørende PDF-filen.

Butterfly kontrollerer at den valgte filen ser ut til å være en gyldig PDF før
importen fortsetter.

Avbryter du filvelgeren, kommer du tilbake til konverteringsdialogen uten å avbryte
hele OneNote-importen.

Du kan også velge:

- **Hopp over denne filen** – Utelat bare den gjeldende utskriften
- **Hopp over alle XPS-filer** – Utelat alle gjenværende XPS-utskrifter og importer
  resten av notatblokken
- **Eksporter XPS på nytt** – Lagre en ny kopi av gjeldende XPS-fil

Når du hopper over en XPS-utskrift, beholdes OneNote-siden og importen av resten av
notatblokken fortsetter. Bare den aktuelle dokumentutskriften utelates.

:::caution[MuPDF og XPS-filer fra OneNote]
MuPDF håndterer ikke XPS-filer som OneNote oppretter eller bygger inn, på riktig måte.

Ikke bruk MuPDF-baserte verktøy, inkludert `mutool`, til å konvertere disse filene.
Bruk et annet verktøy for å konvertere XPS til PDF.
:::

Når flere utskriftssider i OneNote viser til samme XPS-dokument, gjenbruker Butterfly
den konverterte PDF-filen slik at du slipper å gjenta konverteringen.

## Feilsøking

### OneNote-valget mangler i Butterfly

Kontroller at du bruker en Butterfly-versjon som støtter
OneNote-import. Importverktøyet godtar filer med endelsene `.one` og `.onepkg`.

### OneNote tilbyr ikke formatet `.onepkg`

Tilgjengelige eksportformater avhenger av OneNote-utgaven og
kontooppsettet.

Eksporter hver inndeling som en `.one`-fil i stedet. For personlige OneDrive-notatblokker
kan du også laste ned notatblokken via OneNote på nettet, pakke ut
arkivet og importere `.one`-filene hver for seg.

### Butterfly ber om `xpstopdf`

Notatblokken inneholder én eller flere dokumentutskrifter lagret som XPS.

Installer `xpstopdf` og sjekk at den er tilgjengelig via `PATH`, eller bruk veiviseren for
manuell konvertering.

### Den konverterte PDF-filen avvises

Kontroller at du valgte den konverterte PDF-filen og ikke den opprinnelige XPS-filen
eller en fil som bare har fått nytt navn.

Å endre filendelsen fra `.xps` til `.pdf` konverterer ikke dokumentet.

### En utskrift mangler etter import

XPS-konverteringen kan ha mislyktes, eller filen kan ha blitt hoppet over. Importer
notatblokken på nytt og velg en konvertert PDF når Butterfly viser
konverteringsdialogen.

### Noe innhold mangler eller har en annen formatering

Det kan hende at OneNote-parseren eller dokumentmodellen til Butterfly ennå ikke
støtter objektet. Behold den opprinnelige OneNote-notatblokken og sammenlign den med
resultatet av importen.

## Takk til bidragsyterne

OneNote-importen i Butterfly bruker Dart- og Flutter-bindinger basert på
[onenote.rs](https://github.com/msiemens/onenote.rs), en parser for Microsoft
OneNote-filer skrevet i Rust med åpen kildekode.

En særlig takk til Matthias Siemens og alle som har bidratt til `onenote.rs` for
arbeidet med å forstå og implementere OneNote-filformatene.
Uten prosjektet deres ville innebygd import av OneNote-filer i Butterfly ikke vært
mulig.

`onenote.rs` er et uavhengig prosjekt med åpen kildekode uten tilknytning til
eller godkjenning fra Microsoft.

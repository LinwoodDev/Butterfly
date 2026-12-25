---
title: Import från Microsoft OneNote
---

:::note
Den här funktionen finns bara i Butterfly 2.6.0-beta.1 och senare.
:::

Butterfly kan konvertera avsnitt och paketerade anteckningsböcker från Microsoft OneNote till
Butterfly-dokument.

## Filtyper som stöds

Butterfly stöder följande OneNote-format:

- `.one` – ett enskilt OneNote-avsnitt
- `.onepkg` – en paketerad OneNote-anteckningsbok med flera avsnitt och
  avsnittsgrupper

För att överföra en hel anteckningsbok är `.onepkg` oftast det smidigaste
formatet. Använd `.one` om du bara vill överföra ett avsnitt.

Butterfly kan för närvarande inte direktimportera fristående `.onetoc2`-filer eller en zip-fil
som hämtats från OneNote för webben.

:::note
Behåll de ursprungliga OneNote-filerna tills du har granskat det importerade dokumentet.
Vid importen konverteras innehållet och vissa OneNote-funktioner kan inte återges
exakt i Butterfly.
:::

## Exportera från skrivbordsappen OneNote

Anvisningarna nedan gäller skrivbordsappen OneNote för Windows
som ingår i Microsoft 365 och nyare skrivbordsversioner av Microsoft
Office.

Låt OneNote slutföra synkroniseringen av anteckningsboken före exporten. Det är
särskilt viktigt för anteckningsböcker som lagras i OneDrive eller SharePoint.

### Exportera en hel anteckningsbok

1. Öppna anteckningsboken i skrivbordsappen OneNote.
2. Välj **Arkiv** uppe till vänster.
3. Välj **Exportera**.
4. Under **Exportera aktuellt** väljer du **Anteckningsbok**.
5. Under **Välj format** väljer du **OneNote-paket (`*.onepkg`)**.
6. Välj **Exportera**.
7. Välj en lokal mapp och ange ett namn för den exporterade filen.
8. Välj **Spara**.

Du kan nu importera den skapade `.onepkg`-filen i Butterfly.

Paketet innehåller anteckningsbokens avsnitt och avsnittsgrupper. Butterfly
använder strukturen för att namnge och organisera de importerade sidorna.

:::note
Tillgängliga format kan variera mellan OneNote-versioner. Om **OneNote-paket
(`*.onepkg`)** saknas exporterar du avsnitten separat som `.one`-filer
enligt anvisningarna nedan.
:::

### Exportera ett enskilt avsnitt

1. Öppna anteckningsboken i skrivbordsappen OneNote.

2. Välj avsnittet du vill exportera.

3. Välj **Fil**.

4. Välj **Exportera**.

5. Under **Exportera aktuellt** väljer du **Avsnitt**.

6. Under **Välj format** väljer du **OneNote-avsnitt (`*.one`)**.

   Beroende på OneNote-versionen kan alternativet heta
   **OneNote 2010–2016-avsnitt (`*.one`)**.

7. Välj **Exportera**.

8. Välj en lokal mapp och ange ett namn för avsnittet.

9. Välj **Spara**.

Upprepa stegen för varje avsnitt du vill flytta till Butterfly.

När du exporterar avsnitt var för sig bevaras inte hela anteckningsbokens
hierarki i en enda fil. Varje `.one`-fil importeras separat.

### Undvik PDF-export vid OneNote-import

I exportvyn i OneNote finns även format som PDF och XPS. Dessa
format innehåller en renderad kopia av sidorna utan den ursprungliga
OneNote-strukturen.

Välj `.one` eller `.onepkg` om du vill att Butterfly ska konvertera redigerbart innehåll
som text, handskrift, bilder, tabeller och bifogade filer.

Använd PDF-import bara när det räcker med en visuell kopia av OneNote-sidorna
som inte går att redigera.

## Alternativ metod för att hämta en anteckningsbok från OneNote för webben

Microsoft låter dig också hämta en anteckningsbok via OneNote för webben.

Metoden är för närvarande begränsad till anteckningsböcker som lagras på ett personligt
OneDrive-konto. Den är inte tillgänglig för anteckningsböcker på ett OneDrive-konto för arbete eller skola
eller i SharePoint.

1. Öppna OneNote för webben i en webbläsare.
2. Leta upp anteckningsboken i listan över anteckningsböcker.
3. Högerklicka på anteckningsboken.
4. Välj **Exportera anteckningsbok**.
5. Bekräfta exporten.
6. Vänta tills anteckningsboken har hämtats.
7. Packa upp det hämtade zip-arkivet.

Den uppackade anteckningsboken brukar innehålla separata avsnittsfiler i formatet `.one` och
en innehållsförteckning i formatet `.onetoc2`.

Butterfly kan för närvarande inte importera det hämtade zip-arkivet eller
`.onetoc2`-filen direkt. Importera avsnittsfilerna i formatet `.one` en i
taget.

För att importera hela anteckningsboken och bevara mer av hierarkin bör du välja
`.onepkg`-export från skrivbordsappen för Windows när det alternativet finns
tillgängligt.

## Importera filen i Butterfly

1. Öppna Butterfly.
2. Öppna ett befintligt Butterfly-dokument eller skapa ett nytt.
3. Öppna dialogrutan **Lägg till**.
4. Välj **OneNote**.
5. Välj den exporterade `.one`- eller `.onepkg`-filen.
6. Vänta medan Butterfly läser och konverterar filen.
7. Gå igenom eventuella dialogrutor om inbäddade XPS-utskrifter.
8. Granska de importerade sidorna.

En `.one`-fil importerar ett avsnitt. En `.onepkg`-fil kan innehålla flera
avsnitt och avsnittsgrupper.

Butterfly skapar en sida för varje OneNote-sida som stöds och försöker
bevara innehåll som stöds, bland annat:

- Text och grundläggande textformatering
- Handskrift och pennstreck
- Bilder
- Tabeller
- Bifogade filer
- Utskrivna dokumentsidor när deras XPS-data kan konverteras till PDF

Avsnittens och avsnittsgruppernas namn ingår i sökvägarna till de importerade
Butterfly-sidorna.

## Begränsningar vid import

OneNote och Butterfly använder olika dokumentmodeller. Importfunktionen kan därför
inte garantera en pixelperfekt eller helt redigerbar kopia av varje sida.

Kontrollera särskilt följande efter importen:

- Textplacering och radbrytning
- Typsnitt som inte är installerade på den aktuella enheten
- Komplex formatering
- Tabeller och nästlat innehåll
- Ekvationer och ovanliga OneNote-objekt
- Inbäddade filer
- Sidbakgrunder
- Utskrivna dokument
- Interna länkar mellan OneNote-sidor
- Lösenordsskyddade eller krypterade avsnitt

Okända OneNote-objekt eller objekt som saknar stöd kan utelämnas. Varningar från filtolken kan
också sparas tillsammans med det importerade dokumentet eller den importerade sidan.

Stora anteckningsböcker kan ta tid att importera. Anteckningsböcker med många
bilder, bifogade filer eller utskrivna dokument kräver också mer minne och
diskutrymme.

## Utskrivna dokument och XPS-filer

OneNote kan lagra infogade filutskrifter som XPS-filer. Butterfly visar
utskrifterna som PDF-element, så XPS-innehållet måste först konverteras till
PDF.

### Automatisk konvertering

I datorappen försöker Butterfly först köra följande
kommando:

```text
xpstopdf
```

Automatisk konvertering fungerar bara om `xpstopdf` är installerat och tillgängligt
via systemets `PATH`.

Om kommandot saknas eller konverteringen misslyckas startar Butterfly den manuella
konverteringen.

Automatisk XPS-konvertering är inte tillgänglig i webbversionen av Butterfly.

### Manuell konvertering

När Butterfly ber dig konvertera en XPS-utskrift manuellt:

1. Välj **Konvertera manuellt**.
2. Välj **Exportera XPS**.
3. Spara den exporterade `.xps`-filen på en plats där du hittar den igen.
4. Konvertera XPS-filen till PDF i ett annat program.
5. Gå tillbaka till Butterfly.
6. Välj **Välj konverterad PDF**.
7. Välj motsvarande PDF-fil.

Butterfly kontrollerar att den valda filen verkar vara en giltig PDF-fil innan
importen fortsätter.

Om du avbryter filväljaren återgår du till konverteringsdialogen utan att avbryta
hela OneNote-importen.

Du kan också välja:

- **Hoppa över den här filen** – utelämna bara den aktuella utskriften
- **Hoppa över alla XPS-filer** – utelämna alla återstående XPS-utskrifter och importera
  resten av anteckningsboken
- **Exportera XPS igen** – spara ytterligare en kopia av den aktuella XPS-filen

Om du hoppar över en XPS-utskrift importeras ändå OneNote-sidan och resten av
anteckningsboken. Bara den berörda dokumentutskriften utelämnas.

:::caution[MuPDF och XPS-filer från OneNote]
MuPDF kan inte hantera XPS-filer som OneNote skapar eller bäddar in på rätt sätt.

Använd inte MuPDF-baserade verktyg som `mutool` för att konvertera dessa filer.
Använd ett annat program för att konvertera XPS till PDF.
:::

När flera utskriftssidor i OneNote hänvisar till samma XPS-dokument återanvänder Butterfly
den konverterade PDF-filen så att du inte behöver göra om samma konvertering.

## Felsökning

### OneNote-alternativet saknas i Butterfly

Kontrollera att du använder en version av Butterfly som stöder
OneNote-import. Importfunktionen godtar filer som slutar på `.one` och `.onepkg`.

### OneNote erbjuder inte formatet `.onepkg`

Vilka exportformat som finns beror på OneNote-utgåvan och kontots
inställningar.

Exportera i stället varje avsnitt som en `.one`-fil. Om anteckningsboken ligger på ett personligt OneDrive-konto
kan du också hämta den via OneNote för webben, packa upp
arkivet och importera `.one`-filerna separat.

### Butterfly efterfrågar `xpstopdf`

Anteckningsboken innehåller ett eller flera utskrivna dokument i XPS-format.

Installera `xpstopdf` och kontrollera att det är tillgängligt via `PATH` eller använd
manuell konvertering.

### Den konverterade PDF-filen godtas inte

Kontrollera att du har valt den konverterade PDF-filen och inte den ursprungliga XPS-filen
eller en fil som bara har bytt namn.

Att ändra filändelsen från `.xps` till `.pdf` konverterar inte dokumentet.

### En utskrift saknas efter importen

XPS-konverteringen kan ha misslyckats eller så kan filen ha hoppats över. Importera
anteckningsboken igen och välj en konverterad PDF-fil när Butterfly visar
konverteringsdialogen.

### En del innehåll saknas eller har annan formatering

Objektet kanske ännu inte stöds av OneNote-tolken eller av Butterflys
dokumentmodell. Behåll den ursprungliga OneNote-anteckningsboken och jämför den med
resultatet av importen.

## Tack

Butterflys OneNote-import använder bindningar för Dart och Flutter som bygger på
[onenote.rs](https://github.com/msiemens/onenote.rs), en filtolk för Microsoft
OneNote med öppen källkod, skriven i Rust.

Ett särskilt tack till Matthias Siemens och alla som bidragit till `onenote.rs` för
arbetet med att förstå och implementera OneNotes filformat.
Utan deras projekt skulle direktimport av OneNote-filer i Butterfly inte vara
möjlig.

`onenote.rs` är ett oberoende projekt med öppen källkod och har ingen koppling till
eller officiellt stöd från Microsoft.

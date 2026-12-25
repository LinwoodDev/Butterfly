---
title: Lagring
sidebar_position: 2
---

Du kan lagra anteckningar i Butterfly på flera sätt.
Använd enhetens lagring eller molnlagring (WebDAV).

## Datakatalog {#data-directory}

Datakatalogen är den katalog där dokument, mallar och paket sparas.
På datorn hittar du den under `~/Documents/Linwood/Butterfly`.
På mobilen finns det i `getExternalFilesDir(null)/Linwood/Butterfly`.
Du kan också ändra den under [Inställningar → Data](../settings/#data-and-connections).

I den här katalogen finns mapparna `Documents`, `Templates` och `Packs`.

Om du ändrar **Inställningar → Data → Datakatalog** flyttas appens befintliga data
till den nya katalogen. Om du vill bläddra i fler mappar och behålla katalogen
kan du lägga till lokala anslutningar i stället.

## Lokala anslutningar {#local}

I den installerade appen öppnar du **Inställningar → Anslutningar → Lägg till anslutning → Lokal**.
Välj ett namn och en baskatalog och välj sedan **Skapa**. Lägg till en anslutning för
varje lagringsplats du vill bläddra i. Använd **Källor** i filvyn för att
växla mellan standardlagringen och dina anslutningar. Du kan också välja en
standardanslutning i inställningarna.

En anslutning med baskatalogen `/mnt/data/notes` sparar som standard anteckningar i
`/mnt/data/notes/Documents`, mallar i `/mnt/data/notes/Templates` och paket
i `/mnt/data/notes/Packs`. Öppna **Avancerat** för att ändra katalogerna:

| Katalog för dokument                                   | Var anteckningar sparas                            |
| ------------------------------------------------------ | -------------------------------------------------- |
| Tom                                                    | Dokument har inaktiverats för den här anslutningen |
| `Documents` (Standard)              | `/mnt/data/notes/Documents`                        |
| `myfolder`                                             | `/mnt/data/notes/myfolder`                         |
| `.`                                                    | Direkt i `/mnt/data/notes`                         |
| `/mnt/other/notes` (absolut sökväg) | `/mnt/other/notes`                                 |

Samma regler gäller för katalogfälten för mallar och paket. Ett tomt fält
inaktiverar katalogtypen för anslutningen utan att skapa någon
ersättningsmapp. Ange `.` för att spara filer direkt i basmappen.
Om du lämnar baskatalogen tom måste du ange en absolut sökväg för varje aktiverad katalog.
När du väljer en katalog får du åtkomst till mappen. Befintliga filer i den
importeras eller flyttas inte. Befintliga anslutningar behåller den inställda katalogstrukturen.

Sökvägar **i filvyn** är relativa till den valda källans
Documents-katalog. Exempelvis betyder `/myfolder/note.bfly` i en anslutning med Documents-katalogen
`/mnt/data/notes` att filen finns på `/mnt/data/notes/myfolder/note.bfly` på disken.
Ange inte enhetens fullständiga sökväg i filvyn eller i en malls anteckningskatalog.
Ange i stället enhetens sökvägar i anslutningens kataloginställningar.

### Öppna och ta bort anslutningar

En anteckning som öppnas från en anslutning visar `@connection_name` efter sökvägen för att
ange källan. När du öppnar en `.bfly`- eller `.tbfly`-anteckning från enhetens filhanterare
används sökvägen på enheten och ändringarna sparas i samma fil. Inget anslutningsnamn
behövs. När du importerar andra format skapas en ny Butterfly-anteckning när du sparar.

När du tar bort en anslutning tas bara dess inställningar bort från Butterfly. Anteckningar, mallar och paket i de anslutna katalogerna
tas inte bort och flyttas inte. Lägg till
anslutningen igen för att bläddra bland dem. Ett öppet dokument vars anslutning har tagits bort kan inte sparas där.
Återanslut eller exportera anteckningen till en annan mapp.

## Web {#web}

Applikationsdata lagras i din webbläsare. De sparas lokalt i webbläsaren.
Öppna utvecklarverktygen i din webbläsare och du kommer att se uppgifterna.

## Installerade appar

Som standard sparar appen alla data i undermappen ”Linwood/Butterfly” i din dokumentmapp. Mappen skapas första gången du sparar data. Denna mapp kan ändras i inställningarna.

## Fjärrlagring {#remote}

:::note

Denna funktion är inte tillgänglig på webben.

:::

Du kan lagra appens data på en fjärrserver. Detta är användbart om du vill dela data med andra människor eller om du har flera datorer. För närvarande stöds endast `WebDAV`-protokollet.

Lägg till en fjärrserver genom att öppna [Inställningar → Anslutningar](../settings/#data-and-connections) och lägga till en anslutning.
Lägg till URL till fjärrservern och användarnamn och lösenord. Därefter kan du ange den mapp där data lagras.

Så här hittar du WebDAV-adressen i dokumentationen:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (adressen ska ha formatet `https://nextcloud.example.com/remote.php/dav/files/username/`. Ersätt `username` och `nextcloud.example.com` med rätt värden.)

### Anvisningar för Nextcloud

#### Så hittar du webbadressen

1. Gå till `Filer`
  ![](@assets/img/webDAV/URLstep1.png)
2. Tryck på knappen `Filinställningar` längst ned i sidofältet
  ![](@assets/img/webDAV/URLstep2.png)
3. Bläddra ned till avsnittet `WebDAV` och kopiera hela adressen som visas där
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Växla till Butterfly och klistra in adressen i URL-fältet
  ![](@assets/img/webDAV/URLstep5.png)

#### Så hittar du lösenord och användarnamn

1. Öppna dina kontouppgifter i Nextcloud genom att trycka på profilbilden i hörnet
2. Tryck sedan på `Inställningar`
  ![](@assets/img/webDAV/Name1.png)
3. Bläddra ned till `Enheter och sessioner` på fliken Säkerhet
4. Ange ett valfritt namn i fältet för appens namn
   - ”Butterfly-anslutning” är ett bra namn eftersom det är tydligt och lätt att känna igen.
5. Tryck på knappen `Skapa nytt applösenord`
  ![](@assets/img/webDAV/Name2.png)
6. Efter autentiseringen kopierar du användarnamnet för applösenordet som visas på sidan och klistrar in det i användarnamnsfältet i Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Kopiera till sist lösenordet och klistra in det i lösenordsfältet i Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Slutför anslutningsinställningarna

När du är klar med stegen ovan trycker du på `Anslut`.

Om allt gick bra visas nya alternativ längre ned i dialogrutan.
![Två nya inmatningsfält visas längre ned i listan i dialogrutan](@assets/img/webDAV/Directory1.jpg)

Ange ett valfritt namn för anslutningen i fältet `Namn`.

Ange sedan i fältet `Katalog` var i molnlagringen Butterfly ska spara dina filer.

Exempel:
Om du skriver `ButterflyDocs` i fältet `Katalog` lagrar Butterfly alla dina filer i mappen `ButterflyDocs` i molnlagringen.

:::note

- Undvik specialtecken i mappnamn för säkerhets skull
- Butterfly skapar mappen om den inte finns
:::

När du har angett namnet på mappen där Butterfly ska spara dina anteckningar trycker du på `Skapa`.

Klart! Nu bör molnsynkroniseringen fungera. 🎉

### Offline-synkronisering {#offline}

Den här funktionen låter dig redigera dina filer på fjärrservrar medan du är offline.
Öppna filens eller mappens snabbmeny och klicka på `Synkronisera`. Detta kommer att ladda ner filen eller mappen och spara den lokalt. Synkronisera hela rotkatalogen genom att markera kryssrutan när du skapar anslutningen eller öppna fjärranslutningen i inställningarna och markera kryssrutan under Hantera.

Det finns några begränsningar:

- Du kan inte ta bort en fil eller mapp när du är offline.
- Du kan inte lägga till, redigera eller ta bort mallar medan du är offline.

## Andra lagringsmetoder

Om du använder den installerade appen kan du också synkronisera appkatalogen med valfri tjänst.
Google Drive har [en officiell app](https://www.google.com/drive/download/) för Windows och det finns inofficiella appar i Play Butik.
I Linux kan du även använda systemets inbyggda fjärrlagring och flytta datakatalogen dit eller lägga till ny extern lagring med knappen Lägg till anslutning.

## Filtyper som stöds {#supported-file-types}

Butterfly stöder import av SVG, Butterfly-anteckningar (.bfly) och Butterfly-anteckningar i råformat (.tbfly).

Se [Import](../importing/) och [Export](../exporting/) för anvisningar om hur du hämtar filer till ett dokument eller skapar utdatafiler.

### Butterfly-anteckning (.bfly)

Det här är det rekommenderade filformatet för att spara anteckningar.

Det är ett zip-arkiv som innehåller information om anteckningen, främst i JSON-filer.
JSON-filerna i arkivet är inte utformade för att vara lättlästa i råformat.

### Obehandlad Butterfly-anteckning (.tbfly)

Den här filtypen rekommenderas för versionshanteringsprogram som Git.

Filen är **inte** ett zip-arkiv utan en _JSON_-fil.
All information om anteckningen finns i en enda välformaterad och lättläst JSON-fil. Den tar längre tid att läsa in än en vanlig Butterfly-anteckning.

### SVG

Den här filtypen sparar ingen information om anteckningen!
När filen importeras i Butterfly hanteras den som en enda bild.

Använd den här typen _BARA_ när anteckningen inte ska ändras i Butterfly.

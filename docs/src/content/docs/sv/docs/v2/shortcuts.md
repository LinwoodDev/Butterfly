---
title: Genvägar
---

Med genvägar kan du koppla en viss inmatning till en åtgärd i redigeraren.

## Konfigurera kortkommandon {#configure}

Börja med att gå till `Inställningar` → `Inmatningsenheter` och välj sedan den inmatningsmetod du vill anpassa,
till exempel `Mus`, `Pekskärm`, `Tangentbord` eller `Digital penna`. Du ser en lista över inmatningar som kan anpassas
och de åtgärder som de för närvarande är kopplade till.

Åtgärderna är indelade i [verktygsaktiveringar](#tool-activators)
och [dokumentåtgärder](#document-actions).

**Obs:** När du tilldelar en genväg för dubbel- eller trippeltryck buffras den vanliga pekarinmatningen
för motsvarande musknapp, pekinmatning eller digitala penna. Ett kort enstaka
tryck skickas vidare 500 ms efter att du släpper. Om du flyttar pekaren mer än 18 logiska pixlar
från startpositionen skickas den buffrade inmatningen vidare direkt,
så du kan börja rita utan att vänta på att tidsgränsen löper ut. Ställ in båda genvägarna för den
inmatningen på `Ingen` för att stänga av buffringen. Kortkommandon som hålls ned och tryck med två eller
tre fingrar aktiverar inte buffringen.

## Aktivera verktyg {#tool-activators}

Du kan anpassa styrningen genom att ändra vilka verktyg som kopplas till olika inmatningar.

**Obs:** Verktygsaktiveringar ignoreras medan vissa verktyg är valda, till exempel markeringsverktyget,
etikettverktyget och områdesverktyget.

- `Ingen`: Ingenting händer när du använder den här inmatningen.
- `Aktivt verktyg`: Inmatningen använder det verktyg som är valt i verktygsfältet.
- `Handverktyg`: Inmatningen använder handverktyget som [tillfälligt verktyg](../tools#temporary-tools)
  så att du kan förflytta dig på ritytan.
- `Förval`: Välj ett verktygsförval från kärnpaketet eller ett användarpaket som
  [tillfälligt verktyg](../tools#temporary-tools), oberoende av verktygsfältet. Genvägens etikett visar verktygets namn följt av paketets namn. Inställningarna
  sparar bara paketet och sökvägen till förvalet, så uppdateringar av förvalet gäller även för inmatningen.
- `Specifikt verktyg i verktygsfältet`: Inmatningen använder verktyget på den angivna platsen i verktygsfältet som
  [tillfälligt verktyg](../tools#temporary-tools). Platserna
  räknas
  från vänster, så om du anger plats `1` väljs det första verktyget
  från vänster. Skärmbilden nedan visar hur positionerna numreras. Mer
  information om hur du ändrar ordningen på verktygen
  finns i [Anpassa verktygsfältet](../intro/#customizing-the-toolbar).

![toolbar numrerad](toolbar_numbered.png)

## Dokumentåtgärder {#document-actions}

- `Ingen`: Ingenting händer
- `Långtryck`: Öppnar [kontextmenyn](../context_menu)
- `Sök`: Söker efter sidor och verktyg i dokumentet
- `Ångra`: Aktiverar [verktyget Ångra](../tools/undo)
- `Gör om`: Aktiverar [verktyget Gör om](../tools/redo)
- `Bakgrund`: Öppnar [bakgrundsdialogen](../background)
- `Spara`: Sparar dokumentets tillstånd
- `Ändra sökväg`: Ändrar var dokumentet sparas i förhållande till mappen `Documents`
  i [datakatalogen](../storage/#data-directory).
- `Zooma in`: Zoomar in på den aktuella positionen på ritytan. Se [Kamera](../utilities/#camera).
- `Zooma ut`: Zoomar ut från den aktuella positionen på ritytan. Se [Kamera](../utilities/#camera).
- `Rotera vänster`: Roterar ritytan moturs. Se [Kamera](../utilities/#camera).
- `Rotera höger`: Roterar ritytan medurs. Se [Kamera](../utilities/#camera).
- `Helskärm`: Växlar [helskärmsläge](../tools/full_screen)
- `Dölj gränssnitt`: Döljer allt utom ritytan. Lämna vyn genom att klicka på `Avsluta` längst
  ned till höger.
- `Nästa sida`: Går till nästa [sida](../pages)
- `Föregående sida`: Går till föregående [sida](../pages)
- `Markera alla`: Markerar alla element på ritytan
- `Klistra in`: Klistrar in innehållet i urklipp
- `Verktyg 1–10`: Aktiverar verktyget på angiven plats i verktygsfältet

Du kan ändra ritytans rotations- och zoomsteg under `Inställningar` → `Beteenden`.

---

## Mus

### Musinställningar

|                     Egenskap | Standard | Beskrivning                                                                        |
| ---------------------------: | :------: | :--------------------------------------------------------------------------------- |
| Dölj markören medan du ritar |   true   | Döljer muspekaren medan du ritar så att den inte skymmer strecket. |

### Musgenvägar

**Aktivera verktyg**:

- `Vänster`: När du håller ned vänster musknapp. Standardvärdet är `Aktivt verktyg`
- `Mitten`: När du håller ned mushjulet. Standardvärdet är `Handverktyg`
- `Höger`: När du håller ned höger musknapp. Standardvärdet är `Plats i verktygsfältet: 2`
- `Tillbaka`: När du klickar på den fjärde knappen som finns på sidan av vissa möss.
- `Framåt`: När du klickar på den femte knappen som finns på sidan av vissa möss.

**Dokumentåtgärder**:

_Som standard är alla dokumentåtgärder för musen inställda på `Ingen`._

- `2× Vänster`: Dubbelklick med vänster musknapp
- `3× Vänster`: Trippelklick med vänster musknapp
- `2× Mitten`: Dubbelklick med mushjulet
- `3× Mitten`: Trippelklick med mushjulet
- `2× Höger`: Dubbelklick med höger musknapp
- `3× Höger`: Trippelklick med höger musknapp
- `2× Tillbaka`: Dubbelklick med den fjärde knappen på sidan av vissa möss
- `3× Tillbaka`: Trippelklick med den fjärde knappen på sidan av vissa möss
- `2× Framåt`: Dubbelklick med den femte knappen på sidan av vissa möss
- `3× Framåt`: Trippelklick med den femte knappen på sidan av vissa möss

## Pekskärm

### Pekinställningar

|          Egenskap | Standard | Beskrivning                                                                                                        |
| ----------------: | :------: | :----------------------------------------------------------------------------------------------------------------- |
|  Inmatningsgester |   true   | Låter dig flytta och zooma ritytan med pekgester även när du har valt ett ritverktyg.              |
| Flytta med gester |   true   | Låter gester med flera fingrar flytta ritytan i stället för att påverka innehållet i anteckningen. |

### Pekgenvägar

**Aktivera verktyg**:

- `Pekskärm`: När du rör vid skärmen. Standardvärdet är `Aktivt verktyg`

**Dokumentåtgärder**:

_Som standard är alla dokumentåtgärder för pekskärmen inställda på `Ingen`._

- `Åtgärd vid dubbeltryck`: Ett dubbeltryck
- `Åtgärd vid trippeltryck`: Ett trippeltryck
- `Tryck med två fingrar`: Ett samtidigt tryck med två fingrar
- `Tryck med tre fingrar`: Ett samtidigt tryck med tre fingrar

## Tangentbord {#keyboard}

Under **Inställningar → Inmatningsenheter → Tangentbord** använder du **Kortkommandon som hålls ned** för verktygsaktiveringar,
**Allmänt** och **Projekt** för dokumentåtgärder samt **Etikett** för
[etikettformatering](#editing-a-label).

Välj en åtgärd och tryck på den nya tangentkombinationen. Om en annan åtgärd redan
använder kombinationen behöver du ändra den kopplingen först. Använd återställningsknappen för att återställa standardvärdet.
Om en ny standardgenväg efter en uppdatering krockar med en sparad egen genväg
fortsätter din egen genväg att fungera. Tangentbordsinställningarna visar båda åtgärderna som krockar.

### Kortkommandon som hålls ned

_Det finns ingen standardkonfiguration. Du kan koppla valfria tangenter
till **verktygsaktiveringar**._

### Allmänt

- `Ctrl` + `N`: Ny fil
- `Ctrl` + `Shift` + `N`: Ny fil från mallen
- `Ctrl` + `Shift` + `S`: Exportera
- `Ctrl` + `Shift` + `E`: Exportera som text
- `Ctrl` + `Alt` + `Shift` + `E`: Exportera som bild
- `Ctrl` + `Shift` + `P`: Exportera som PDF
- `Ctrl` + `Alt` + `E`: Exportera som SVG
- `Ctrl` + `Alt` + `P`: Öppna paket
- `Ctrl` + `Alt` + `S`: Öppna inställningar
- `Escape`: Esc

### Projekt

- `Ctrl` + `K`: Öppna sökning
- `Ctrl` + `Z`: Ångra
- `Ctrl` + `Y`: Gör om
- `Ctrl` + `Shift` + `B`: Öppna dialogrutan för bakgrund
- `Ctrl` + `S`: Spara
- `Alt` + `S`: Ändra sökväg
- `Ctrl` + `+`: Zooma in
- `Ctrl` + `-`: Zooma ut
- `Ctrl` + `Shift` + `Left`: Rotera vänster
- `Ctrl` + `Shift` + `Right`: Rotera höger
- Håll ned `Shift` + `Space` och dra med mus eller digital penna för att rotera runt ritytans mitt (kan ändras under Inställningar → Inmatningsenheter → Tangentbord → Projekt)
- `F11`: Helskärm
- `F12`: Dölj gränssnitt
- `Arrow Right`: Nästa bild
- `Arrow Left`: Föregående bild
- `Page Down`: Nästa sida
- `Page Up`: Föregående sida
- `Ctrl` + `Space`: Pausa presentation
- `Ctrl` + `A`: Markera alla
- `Ctrl` + `V`: Klistra in
- `Ctrl` + (`1` - `0`): Växla till verktyget

### Redigera en etikett

De här kortkommandona fungerar när du redigerar en etikett. I macOS och iOS kan du också
använda `Command` i stället för `Ctrl` i etikettens standardkortkommandon.

| Kortkommando           | Formaterad text | Markdown           |
| ---------------------- | --------------- | ------------------ |
| `Ctrl` + `B`           | Fet             | Fet                |
| `Ctrl` + `I`           | Kursiv          | Kursiv             |
| `Ctrl` + `U`           | Understruken    | —                  |
| `Ctrl` + `Shift` + `X` | Genomstruken    | Genomstruken       |
| `Ctrl` + grav accent   | —               | Kod i löpande text |
| `Ctrl` + `L`           | Vänsterjustera  | —                  |
| `Ctrl` + `E`           | Centrera        | —                  |
| `Ctrl` + `R`           | Högerjustera    | —                  |
| `Ctrl` + `J`           | Justera         | —                  |

Markera text för att formatera den eller använd ett kortkommando innan du skriver. I Markdown omger kortkommandot
markeringen med formateringstecken eller placerar markören mellan dem.

## Digital penna

### Inställningar för pekpenna

|                               Egenskap |              Värden              | Beskrivning                                                                                                             |
| -------------------------------------: | :------------------------------: | :---------------------------------------------------------------------------------------------------------------------- |
|                   Endast penninmatning | Automatisk, Alltid på, Alltid av | Förhindrar oavsiktliga märken från handen eller musen när det bara går att rita med digital penna.      |
| Visa reglaget för enbart penninmatning |            true, false           | Visar ett snabbreglage för enbart penninmatning i redigeraren när Butterfly upptäcker en digital penna. |
|                         Ignorera tryck |      Aldrig, Första, Alltid      | Styr om penntrycket påverkar strecket och kan kompensera för felaktiga tryckvärden från vissa pennor.   |

### Genvägar för pekpenna

Som standard använder den digitala pennan
följande **verktygsaktiveringar**:

- `Digital penna`: När du använder pennan som vanligt. Standardvärdet är `Aktivt verktyg`
- `Omvänd digital penna`: När du använder pennan upp och ned. Standardvärdet är kärnpaketets förval för bansuddgummit (befintliga sparade kopplingar behålls)
- `Första`: När du håller ned pennans primära knapp, om den stöds. Standardvärdet är `Plats i verktygsfältet: 3` (ofta
  bansuddgummit)
- `Andra`: När du håller ned pennans sekundära knapp, om den stöds. Standardvärdet är `Plats i verktygsfältet: 2`

_Som standard är alla **dokumentåtgärder** för den digitala pennan inställda på `Ingen`._

- `2× Digital penna`: Dubbeltryck med digital penna
- `3× Digital penna`: Trippeltryck med digital penna
- `2× Omvänd digital penna`: Dubbeltryck med pennan upp och ned
- `3× Omvänd digital penna`: Trippeltryck med pennan upp och ned
- `2× Första`: Dubbeltryck med pennans primära knapp nedtryckt
- `3× Första`: Trippeltryck med pennans primära knapp nedtryckt
- `2× Andra`: Dubbeltryck med pennans sekundära knapp nedtryckt
- `3× Andra`: Trippeltryck med pennans sekundära knapp nedtryckt

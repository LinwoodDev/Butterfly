---
title: Snarveier
---

Med snarveier kan du knytte bestemte inndata til en handling i redigeringsverktøyet.

## Konfigurer snarveier {#configure}

Gå først til `Settings` → `Inputs` og velg inndatametoden du vil tilpasse, for
eksempel `Mouse`, `Touch`, `Keyboard` eller `Stylus`. Du får se en liste over inndata som kan tilpasses,
og handlingene de er knyttet til nå.

Handlingene er delt inn i [verktøyaktivering](#tool-activators)
og [dokumenthandlinger](#document-actions).

**Merk:** Når du angir en snarvei for dobbelt- eller trippeltrykk, mellomlagres vanlige pekerinndata
fra den aktuelle museknappen, berøringen eller digitale pennen. Et kort enkelttrykk
sendes videre 500 ms etter at du slipper. Flytter du pekeren mer enn 18 logiske
piksler fra startposisjonen, sendes de mellomlagrede inndataene videre med en gang, slik at
du kan tegne uten å vente på at tidsfristen for trykk går ut. Sett begge snarveiene for disse
inndataene til `None` for å slå av mellomlagringen. Snarveier der du holder inne taster eller trykker med to eller
tre fingre, aktiverer ikke mellomlagring.

## Aktivering av verktøy {#tool-activators}

Du kan tilpasse betjeningen ved å endre hvilke verktøy som knyttes til ulike inndata.

**Merk:** Verktøyaktivering ignoreres når visse verktøy er valgt, for eksempel utvalgsverktøyet,
etikettverktøyet og områdeverktøyet.

- `None`: Ingenting skjer når du bruker disse inndataene.
- `Active Tool`: Inndataene bruker verktøyet som er valgt på verktøylinjen.
- `Hand Tool`: Inndataene bruker håndverktøyet som [midlertidig verktøy](../tools#temporary-tools),
  slik at du kan bevege deg rundt på lerretet.
- `Presets`: Velg en forhåndsinnstilling fra en innebygd pakke eller en brukerpakke som
  [midlertidig verktøy](../tools#temporary-tools) uavhengig av verktøylinjen. Snarveiene merkes med verktøynavnet etterfulgt av pakkenavnet. Innstillingene
  lagrer bare pakken og banen til forhåndsinnstillingen. Dermed gjelder endringer i forhåndsinnstillingen også for inndataene.
- `Specific Tool on Toolbar`: Inndataene bruker verktøyet på den angitte posisjonen på verktøylinjen som
  et [midlertidig verktøy](../tools#temporary-tools). Posisjonene
  telles
  fra venstre. Angir du posisjon `1`, velges det første verktøyet
  fra venstre. Skjermbildet nedenfor viser et eksempel på hvordan posisjonene telles. For
  informasjon om hvordan du endrer rekkefølgen på verktøyene,
  se [Tilpasse verktøylinjen](../intro/#customizing-the-toolbar).

![Nummerert verktøylinje](toolbar_numbered.png)

## Dokumenthandlinger {#document-actions}

- `None`: Ingenting skjer
- `Long press`: Åpner [hurtigmenyen](../context_menu)
- `Search`: Søker etter sider og verktøy i dokumentet
- `Undo`: Aktiverer [angreverktøyet](../tools/undo)
- `Redo`: Aktiverer [gjentaverktøyet](../tools/redo)
- `Background`: Åpner [bakgrunnsdialogen](../background)
- `Save`: Lagrer dokumentets tilstand
- `Change path`: Endrer lagringsstedet for dokumentet i forhold til mappen `Documents`
  i [datamappen](../storage/#data-directory).
- `Zoom in`: Zoomer inn på gjeldende posisjon på lerretet. Se [Kamera](../utilities/#camera).
- `Zoom out`: Zoomer ut fra gjeldende posisjon på lerretet. Se [Kamera](../utilities/#camera).
- `Rotate left`: Roterer lerretet mot klokken. Se [Kamera](../utilities/#camera).
- `Rotate right`: Roterer lerretet med klokken. Se [Kamera](../utilities/#camera).
- `Full screen`: Slår [fullskjermmodus](../tools/full_screen) av eller på
- `Hide UI`: Skjuler alt unntatt lerretet. Klikk på knappen `Exit` nederst
  til høyre for å forlate denne visningen.
- `Next page`: Går til neste [side](../pages)
- `Previous page`: Går til forrige [side](../pages)
- `Select all`: Velger alle elementene på lerretet
- `Paste`: Limer inn innholdet på utklippstavlen
- `Tool 1-10`: Aktiverer verktøyet på den angitte posisjonen på verktøylinjen

Du kan endre trinnstørrelsen for rotasjon og zoom på lerretet under `Settings` → `Behaviours`.

---

## Mus

### Museinnstillinger

|                     Egenskap | Standard | Beskrivelse                                                                          |
| ---------------------------: | :------: | :----------------------------------------------------------------------------------- |
| Skjul markøren under tegning |   true   | Skjuler musepekeren mens du tegner, slik at den ikke dekker streken. |

### Musesnarveier

**Aktivering av verktøy**:

- `Left`: Når du holder venstre museknapp inne. Standardverdien er `Active Tool`
- `Middle`: Når du holder musehjulet inne. Standardverdien er `Hand Tool`
- `Right`: Når du holder høyre museknapp inne. Standardverdien er `Toolbar Position 2`
- `Back`: Når du klikker på den fjerde museknappen på siden av enkelte mus.
- `Forward`: Når du klikker på den femte museknappen på siden av enkelte mus.

**Dokumenthandlinger**:

_Som standard er alle dokumenthandlinger for mus satt til `None`._

- `2× Venstre`: Klikk to ganger på venstre museknapp
- `3× Venstre`: Klikk tre ganger på venstre museknapp
- `2× Midten`: Klikk to ganger på musehjulet
- `3× Midten`: Klikk tre ganger på musehjulet
- `2× Høyre`: Klikk to ganger på høyre museknapp
- `3× Høyre`: Klikk tre ganger på høyre museknapp
- `2× Tilbake`: Klikk to ganger på den fjerde knappen på siden av musen, hvis den finnes
- `3× Tilbake`: Klikk tre ganger på den fjerde knappen på siden av musen, hvis den finnes
- `2× Frem`: Klikk to ganger på den femte knappen på siden av musen, hvis den finnes
- `3× Frem`: Klikk tre ganger på den femte knappen på siden av musen, hvis den finnes

## Berøring

### Berøringsinnstillinger

|             Egenskap | Standard | Beskrivelse                                                                                                    |
| -------------------: | :------: | :------------------------------------------------------------------------------------------------------------- |
|           Bevegelser |   true   | Lar deg flytte og zoome på lerretet med berøringsbevegelser selv når et tegneverktøy er valgt. |
| Flytt med bevegelser |   true   | Lar deg flytte lerretet med flere fingre uten å påvirke innholdet i notatet.                   |

### Berøringssnarveier

**Aktivering av verktøy**:

- `Touch`: Når du berører skjermen. Standardverdien er `Active Tool`

**Dokumenthandlinger**:

_Som standard er alle dokumenthandlinger for berøring satt til `None`._

- `Handling ved dobbelttrykk`: Trykk to ganger
- `Handling ved trippeltrykk`: Trykk tre ganger
- `Trykk med to fingre`: Trykk med to fingre samtidig
- `Trykk med tre fingre`: Trykk med tre fingre samtidig

## Tastatur {#keyboard}

Under **Innstillinger → Inndata → Tastatur** bruker du **Hold inne** for verktøyaktivering,
**Generelt** og **Prosjekt** for dokumenthandlinger og **Etikett** for
[etikettformatering](#editing-a-label).

Velg en handling og trykk på den nye tastekombinasjonen. Hvis en annen handling allerede
bruker den, må du først endre den tilordningen. Bruk tilbakestillingsknappen for å gjenopprette standardvalget.
Hvis en ny standardsnarvei kommer i konflikt med en lagret egendefinert snarvei etter en oppdatering,
fortsetter den egendefinerte snarveien å virke. Tastaturinnstillingene viser begge handlingene som er i konflikt.

### Snarveier ved langt trykk

_Det finnes ikke noe standardoppsett. Du kan knytte valgfrie taster
til **verktøyaktivering**._

### Generelt

- `Ctrl` + `N`: Ny fil
- `Ctrl` + `Shift` + `N`: Ny fil fra mal
- `Ctrl` + `Shift` + `S`: Eksporter
- `Ctrl` + `Shift` + `E`: Eksporter som tekst
- `Ctrl` + `Alt` + `Shift` + `E`: Eksporter som bilde
- `Ctrl` + `Shift` + `P`: Eksporter som PDF
- `Ctrl` + `Alt` + `E`: Eksporter som SVG
- `Ctrl` + `Alt` + `P`: Åpne pakker
- `Ctrl` + `Alt` + `S`: Åpne innstillinger
- `Escape`: Escape

### Prosjekt

- `Ctrl` + `K`: Åpne søk
- `Ctrl` + `Z`: Angre
- `Ctrl` + `Y`: Gjenta
- `Ctrl` + `Shift` + `B`: Åpne dialogboksen for bakgrunn
- `Ctrl` + `S`: Lagre
- `Alt` + `S`: Endre bane
- `Ctrl` + `+`: Zoom inn
- `Ctrl` + `-`: Zoom ut
- `Ctrl` + `Shift` + `Left`: Roter mot venstre
- `Ctrl` + `Shift` + `Right`: Roter mot høyre
- Hold inne `Shift` + `Space` og dra med mus eller digital penn for å rotere rundt midten av lerretet (kan tilpasses under Innstillinger → Inndata → Tastatur → Prosjekt)
- `F11`: Full skjerm
- `F12`: Skjul brukergrensesnitt
- `Arrow Right`: Neste lysbilde i presentasjonen
- `Arrow Left`: Forrige lysbilde i presentasjonen
- `Page Down`: Neste side
- `Page Up`: Forrige side
- `Ctrl` + `Space`: Sett presentasjonen på pause
- `Ctrl` + `A`: Velg alle
- `Ctrl` + `V`: Lim inn fra utklippstavlen
- `Ctrl` + (`1` - `0`): Bytt til verktøy

### Rediger en etikett

Disse snarveiene virker mens du redigerer en etikett. På macOS og iOS kan du også
bruke `Command` i stedet for `Ctrl` i standardsnarveiene for etiketter.

| Snarvei                | Rik tekst       | Markdown        |
| ---------------------- | --------------- | --------------- |
| `Ctrl` + `B`           | Fet             | Fet             |
| `Ctrl` + `I`           | Kursiv          | Kursiv          |
| `Ctrl` + `U`           | Understreking   | —               |
| `Ctrl` + `Shift` + `X` | Gjennomstreking | Gjennomstreking |
| `Ctrl` + grav aksent   | —               | Innebygd kode   |
| `Ctrl` + `L`           | Venstrejuster   | —               |
| `Ctrl` + `E`           | Midtstilt       | —               |
| `Ctrl` + `R`           | Høyrejuster     | —               |
| `Ctrl` + `J`           | Juster          | —               |

Merk teksten for å formatere den, eller bruk en snarvei før du skriver. I Markdown setter
snarveien markører rundt utvalget eller plasserer skrivemerket mellom dem.

## Digital penn

### Innstillinger for digital penn

|                     Egenskap |              Verdier             | Beskrivelse                                                                                                              |
| ---------------------------: | :------------------------------: | :----------------------------------------------------------------------------------------------------------------------- |
|                    Bare penn | Automatisk, Alltid på, Alltid av | Hindrer utilsiktede merker fra hånden eller musen når du bare kan tegne med digital penn.                |
| Vis bryteren for «Bare penn» |            true, false           | Viser en hurtigbryter for «Bare penn» i redigeringsverktøyet når Butterfly registrerer en digital penn.  |
|                Ignorer trykk |       Aldri, Første, Alltid      | Styrer om pennetrykket påvirker streken, og kompenserer for unøyaktige trykkmålinger fra enkelte penner. |

### Snarveier for digital penn

Som standard er den digitale pennen konfigurert med
følgende **verktøyaktiveringer**:

- `Stylus`: Når du bruker pennen på vanlig måte. Standardverdien er `Active Tool`
- `Inverted Stylus`: Når du bruker pennen i omvendt modus. Standardvalget er den innebygde forhåndsinnstillingen for baneviskelæret (lagrede tilordninger beholdes)
- `First`: Mens du holder inne hovedknappen, hvis den støttes. Standardverdien er `Toolbar Position 3` (ofte
  baneviskelæret)
- `Second`: Mens du holder inne den andre knappen, hvis den støttes. Standardverdien er `Toolbar Position 2`

_Som standard er alle **dokumenthandlinger** for digital penn satt til `None`._

- `2× Digital penn`: Trykk to ganger med pennen
- `3× Digital penn`: Trykk tre ganger med pennen
- `2× Omvendt digital penn`: Trykk to ganger med pennen snudd opp ned
- `3× Omvendt digital penn`: Trykk tre ganger med pennen snudd opp ned
- `2× Første`: Trykk to ganger med pennen mens du holder inne den første knappen
- `3× Første`: Trykk tre ganger med pennen mens du holder inne den første knappen
- `2× Andre`: Trykk to ganger med pennen mens du holder inne den andre knappen
- `3× Andre`: Trykk tre ganger med pennen mens du holder inne den andre knappen

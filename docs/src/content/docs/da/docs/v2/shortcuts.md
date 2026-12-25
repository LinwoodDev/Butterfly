---
title: Genveje
---

Med genveje kan du knytte bestemte input til handlinger i editoren.

## Konfigurer genveje {#configure}

Gå til `Indstillinger` → `Input`, og vælg, hvad du vil indstille, f.eks. `Mus`, `Berøring`, `Tastatur` eller `Pen`. Du får en liste over de input, du kan indstille, og deres nuværende handlinger.

Handlingerne er opdelt i [værktøjsaktivering](#tool-activators) og [dokumenthandlinger](#document-actions).

**Bemærk:** En genvej til dobbelt- eller tredobbelttryk forsinker almindelige input fra den pågældende museknap, berøring eller pen. Et enkelt kort tryk behandles 500 ms efter, at du slipper. Bevæger du dig mere end 18 logiske pixels fra startpunktet, frigives input straks, så du kan tegne uden ventetid. Sæt begge genveje for det input til `Ingen` for at fjerne forsinkelsen. Genveje med tastetryk, der holdes nede, og tryk med to eller tre fingre giver ingen forsinkelse.

## Aktivering af værktøjer {#tool-activators}

Tilpas betjeningen ved at vælge, hvilke værktøjer dine input aktiverer.

**Bemærk:** Værktøjsaktivering ignoreres, når visse værktøjer er valgt, f.eks. Vælg, Etiket eller Område.

- `Ingen`: der sker ingenting.
- `Aktivt værktøj`: bruger det værktøj, der er valgt på værktøjslinjen.
- `Hånd`: bruger hånden som [midlertidigt værktøj](../tools#temporary-tools) til at bevæge dig rundt på lærredet.
- `Forudindstillinger`: vælg en indstilling fra en indbygget eller egen pakke som [midlertidigt værktøj](../tools#temporary-tools) uafhængigt af værktøjslinjen. Genveje viser værktøjets navn efterfulgt af pakkens navn. Kun stien til pakken og forudindstillingen gemmes, så ændringer gælder også for det tilknyttede input.
- `Bestemt værktøj på værktøjslinjen`: bruger værktøjet på den angivne plads som [midlertidigt værktøj](../tools#temporary-tools). Pladser tælles fra venstre, så plads `1` vælger det første værktøj til venstre. Skærmbilledet nedenfor viser, hvordan positionerne tælles. Se [Tilpas værktøjslinjen](../intro/#customizing-the-toolbar) for at ændre rækkefølgen.

![værktøjslinje nummereret](toolbar_numbered.png)

## Dokumenthandlinger {#document-actions}

- `Ingen`: der sker ingenting.
- `Langt tryk`: åbner [genvejsmenuen](../context_menu).
- `Søg`: søger efter sider og værktøjer i dokumentet.
- `Fortryd`: aktiverer [Fortryd](../tools/undo).
- `Annuller fortryd`: aktiverer [Annuller fortryd](../tools/redo).
- `Baggrund`: åbner [baggrundsdialogen](../background).
- `Gem`: gemmer dokumentets tilstand.
- `Skift sti`: ændrer dokumentets placering i forhold til mappen `Documents` i [datamappen](../storage/#data-directory).
- `Zoom ind`: zoomer ind på den aktuelle position på lærredet. Se [Kamera](../utilities/#camera).
- `Zoom ud`: zoomer ud fra den aktuelle position på lærredet. Se [Kamera](../utilities/#camera).
- `Drej til venstre`: drejer lærredet mod uret. Se [Kamera](../utilities/#camera).
- `Drej til højre`: drejer lærredet med uret. Se [Kamera](../utilities/#camera).
- `Fuld skærm`: slår [fuld skærm](../tools/full_screen) til eller fra.
- `Skjul brugerfladen`: skjuler alt undtagen lærredet. Klik på `Afslut` nederst til højre for at forlade visningen.
- `Næste side`: går til næste [side](../pages).
- `Forrige side`: går til forrige [side](../pages).
- `Markér alt`: markerer alle elementer på lærredet.
- `Sæt ind`: indsætter indholdet af udklipsholderen.
- `Værktøj 1–10`: aktiverer værktøjet på den angivne plads.

Tilpas trinstørrelsen for rotation og zoom under `Indstillinger` → `Adfærd`.

---

## Mus

### Museindstillinger

|                   Egenskab | Standard | Varebeskrivelse                                                                   |
| -------------------------: | :------: | :-------------------------------------------------------------------------------- |
| Skjul markør under tegning |   true   | Skjuler musemarkøren, mens du tegner, så den ikke dækker stregen. |

### Musegenveje

**Aktivering af værktøjer**:

- `Venstre`: når du holder venstre museknap nede. Standard: `Aktivt værktøj`
- `Midterste`: når du holder musehjulet nede. Standard: `Hånd`
- `Højre`: når du holder højre museknap nede. Standard: `Plads 2 på værktøjslinjen`
- `Tilbage`: klik på den fjerde knap på siden af visse mus.
- `Frem`: klik på den femte knap på siden af visse mus.

**Dokumenthandlinger**:

_Alle dokumenthandlinger med musen er som standard sat til `Ingen`._

- `Dobbeltklik – venstre`: klik to gange på venstre museknap
- `Tredobbeltklik – venstre`: klik tre gange på venstre museknap
- `Dobbeltklik – midterste`: klik to gange på musehjulet
- `Tredobbeltklik – midterste`: klik tre gange på musehjulet
- `Dobbeltklik – højre`: klik to gange på højre museknap
- `Tredobbeltklik – højre`: klik tre gange på højre museknap
- `Dobbeltklik – tilbage`: klik to gange på den fjerde knap på siden af musen
- `Tredobbeltklik – tilbage`: klik tre gange på den fjerde knap på siden af musen
- `Dobbeltklik – frem`: klik to gange på den femte knap på siden af musen
- `Tredobbeltklik – frem`: klik tre gange på den femte knap på siden af musen

## Berøring

### Berøringsindstillinger

|          Egenskab | Standard | Varebeskrivelse                                                                                    |
| ----------------: | :------: | :------------------------------------------------------------------------------------------------- |
|        Bevægelser |   true   | Flyt og zoom lærredet med berøringsbevægelser, også når et tegneværktøj er valgt.  |
| Flyt på bevægelse |   true   | Lader multi-touch fagter flytte lærred i stedet for at interagere med nodeindhold. |

### Berøringsgenveje

**Aktivering af værktøjer**:

- `Berøring`: når du rører skærmen. Standard: `Aktivt værktøj`

**Dokumenthandlinger**:

_Alle dokumenthandlinger ved berøring er som standard sat til `Ingen`._

- `Handling ved dobbelttryk`: to tryk
- `Handling ved tredobbelt tryk`: tre tryk
- `Tryk med to fingre`: tryk med to fingre samtidig
- `Tryk med tre fingre`: tryk med tre fingre samtidig

## Tastatur {#keyboard}

Under **Indstillinger → Input → Tastatur** bruges **Genveje ved langt tryk** til værktøjsaktivering, **Generelt** og **Projekt** til dokumenthandlinger og **Etiket** til [etiketformatering](#editing-a-label).

Vælg en handling, og tryk på den nye tastekombination. Bruger en anden handling allerede kombinationen, skal du ændre den genvej først. Brug nulstillingsknappen til at gendanne standardgenvejen.
Hvis en ny standardgenvej efter en opdatering er i konflikt med din egen gemte genvej, virker din egen fortsat. Tastaturindstillingerne viser begge modstridende handlinger.

### Genveje, der holdes nede

_Der er ingen standardopsætning. Du kan knytte vilkårlige taster til **værktøjsaktivering**._

### Generelt

- `Ctrl` + `N`: Ny fil
- `Ctrl` + `Shift` + `N`: Ny fil fra skabelon
- `Ctrl` + `Shift` + `S`: Eksporter
- `Ctrl` + `Shift` + `E`: Eksporter som tekst
- `Ctrl` + `Alt` + `Shift` + `E`: Eksporter som billede
- `Ctrl` + `Shift` + `P`: Eksporter som PDF
- `Ctrl` + `Alt` + `E`: Eksporter som SVG
- `Ctrl` + `Alt` + `P`: Åbn pakker
- `Ctrl` + `Alt` + `S`: Åbn indstillinger
- `Escape`: annullér

### Projekt

- `Ctrl` + `K`: Åbn søgning
- `Ctrl` + `Z`: Fortryd
- `Ctrl` + `Y`: Fortryd
- `Ctrl` + `Shift` + `B`: Åbn dialogboksen Baggrund
- `Ctrl` + `S`: Gem
- `Alt` + `S`: Skift sti
- `Ctrl` + `+`: Zoom ind
- `Ctrl` + `-`: Zoom ud
- `Ctrl` + `Shift` + `Left`: Rotér til venstre
- `Ctrl` + `Shift` + `Right`: Roter til højre
- Hold `Shift` + `Mellemrum` nede, og træk med mus eller pen for at dreje om lærredets midte (Indstillinger → Input → Tastatur → Projekt).
- `F11`: Fuld skærm
- `F12`: Skjul Brugerflade
- `Arrow Right`: Næste dias
- `Arrow Left`: Forrige dias
- `Page Down`: Næste side
- `Page Up`: Forrige side
- `Ctrl` + `Space`: Pause præsentation
- `Ctrl` + `A`: Vælg alle
- `Ctrl` + `V`: Indsæt
- `Ctrl` + (`1` - `0`): Skift til værktøj

### Rediger en etiket

Disse genveje virker, mens du redigerer en etiket. På macOS og iOS kan du også bruge `Command` i stedet for `Ctrl` til etiketternes standardgenveje.

| Genvej                 | Formateret tekst | Markdown       |
| ---------------------- | ---------------- | -------------- |
| `Ctrl` + `B`           | Fed              | Fed            |
| `Ctrl` + `I`           | Kursiv           | Kursiv         |
| `Ctrl` + `U`           | Understreget     | —              |
| `Ctrl` + `Shift` + `X` | Gennemstreget    | Gennemstreget  |
| `Ctrl` + accent grave  | —                | Kode i teksten |
| `Ctrl` + `L`           | Venstrejustér    | —              |
| `Ctrl` + `E`           | Centreret        | —              |
| `Ctrl` + `R`           | Højrejustér      | —              |
| `Ctrl` + `J`           | Lige margener    | —              |

Markér tekst for at formatere den, eller brug en genvej, før du skriver. I Markdown sætter genvejen markører om den valgte tekst eller placerer markøren mellem dem.

## Digital pen

### Indstillinger for pen

|                            Egenskab |                 Værdier                | Varebeskrivelse                                                                                            |
| ----------------------------------: | :------------------------------------: | :--------------------------------------------------------------------------------------------------------- |
|                      Kun penneinput | Automatisk, Altid tændt, Altid slukket | Forebygger utilsigtede streger med hånden eller musen ved kun at tillade tegning med pen.  |
| Vis knappen til kun at bruge pennen |               true, false              | Viser en hurtig stylus-only switch i editoren efter Butterfly registrerer en stylus.       |
|                        Ignorér tryk |          Aldrig, Første, Altid         | Styrer, om pennetryk ændrer stregen, og afhjælper unøjagtige trykmålinger fra visse penne. |

### Genveje til pen

Pennen bruger som standard følgende former for **værktøjsaktivering**:

- `Pen`: almindelig brug af pennen. Standard: `Aktivt værktøj`
- `Omvendt pen`: brug af pennen på hovedet. Standard er det indbyggede baneviskelæder. Gemte tilknytninger bevares.
- `Første`: når du holder den primære knap nede, hvis den understøttes. Standard: `Plads 3 på værktøjslinjen` (ofte baneviskelæderet)
- `Anden`: når du holder den sekundære knap nede, hvis den understøttes. Standard: `Plads 2 på værktøjslinjen`

_Alle **dokumenthandlinger** med pennen er som standard sat til `Ingen`._

- `Dobbelttryk – pen`: tryk to gange med pennen
- `Tredobbelt tryk – pen`: tryk tre gange med pennen
- `Dobbelttryk – omvendt pen`: tryk to gange med pennen vendt om
- `Tredobbelt tryk – omvendt pen`: tryk tre gange med pennen vendt om
- `Dobbelttryk – første knap`: tryk to gange med pennen, mens du holder den primære knap nede
- `Tredobbelt tryk – første knap`: tryk tre gange med pennen, mens du holder den primære knap nede
- `Dobbelttryk – anden knap`: tryk to gange med pennen, mens du holder den sekundære knap nede
- `Tredobbelt tryk – anden knap`: tryk tre gange med pennen, mens du holder den sekundære knap nede

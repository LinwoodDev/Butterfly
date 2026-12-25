---
title: Snelkoppelingen
---

Met sneltoetsen en gebaren koppel je specifieke invoer aan acties in de editor.

## Sneltoetsen instellen {#configure}

Ga naar `Instellingen` → `Invoer` en kies een invoermethode, zoals `Muis`, `Aanraking`, `Toetsenbord` of `Stylus`. Je ziet alle instelbare invoeracties en de acties die eraan zijn gekoppeld.

Deze acties zijn verdeeld in [gereedschap activeren](#tool-activators) en [documentacties](#document-actions).

**Opmerking:** bij een snelkoppeling voor dubbel of driemaal tikken wordt de gewone invoer van de betreffende muisknop, aanraking of stylus tijdelijk gebufferd. Een korte enkele tik wordt 500 ms na het loslaten verwerkt. Zodra je meer dan 18 logische pixels van het beginpunt beweegt, wordt de invoer direct verwerkt. Je kunt dus meteen tekenen. Stel beide snelkoppelingen voor die invoer in op `Geen` om de vertraging uit te schakelen. Snelkoppelingen voor het ingedrukt houden van toetsen of tikken met twee of drie vingers veroorzaken geen vertraging.

## Gereedschap activeren {#tool-activators}

Pas de bediening aan door andere gereedschappen aan je invoeracties toe te wijzen.

**Opmerking:** bij sommige gereedschappen, zoals Selecteren, Label en Gebied, werken sneltoetsen voor het activeren van gereedschappen niet.

- `Geen`: er gebeurt niets.
- `Actief gereedschap`: de invoer gebruikt het geselecteerde gereedschap op de werkbalk.
- `Handje`: gebruikt het handje als [tijdelijk gereedschap](../tools#temporary-tools) om over het canvas te bewegen.
- `Voorinstellingen`: kies een voorinstelling uit een ingebouwd of eigen pakket als [tijdelijk gereedschap](../tools#temporary-tools), los van de werkbalk. De snelkoppeling toont de naam van het gereedschap, gevolgd door de pakketnaam. De instellingen bewaren alleen het pad naar pakket en voorinstelling. Wijzigingen gelden daardoor ook voor de invoer.
- `Specifiek gereedschap op de werkbalk`: gebruikt het gereedschap op de opgegeven werkbalkpositie als [tijdelijk gereedschap](../tools#temporary-tools). De posities tellen vanaf links. Positie `1` kiest dus het meest linkse gereedschap. De schermafbeelding hieronder laat zien hoe de posities worden geteld. Lees hoe je de volgorde wijzigt in [De werkbalk aanpassen](../intro/#customizing-the-toolbar).

![werkbalk nummerd](toolbar_numbered.png)

## Documentacties {#document-actions}

- `Geen`: er gebeurt niets.
- `Lang indrukken`: opent het [contextmenu](../context_menu).
- `Zoeken`: zoekt pagina’s en gereedschappen in het document.
- `Ongedaan maken`: activeert [Ongedaan maken](../tools/undo).
- `Opnieuw`: activeert [Opnieuw](../tools/redo).
- `Achtergrond`: opent het venster [Achtergrond](../background).
- `Opslaan`: bewaart de huidige staat van het document.
- `Pad wijzigen`: wijzigt de opslaglocatie ten opzichte van de map `Documents` in de [gegevensmap](../storage/#data-directory).
- `Inzoomen`: zoomt in op de huidige plek op het canvas. Zie [Camera](../utilities/#camera).
- `Uitzoomen`: zoomt uit op de huidige plek op het canvas. Zie [Camera](../utilities/#camera).
- `Linksom draaien`: draait het canvas tegen de klok in. Zie [Camera](../utilities/#camera).
- `Rechtsom draaien`: draait het canvas met de klok mee. Zie [Camera](../utilities/#camera).
- `Volledig scherm`: schakelt [volledig scherm](../tools/full_screen) in of uit.
- `Interface verbergen`: verbergt alles behalve het canvas. Klik rechtsonder op `Afsluiten` om deze weergave te verlaten.
- `Volgende pagina`: gaat naar de volgende [pagina](../pages).
- `Vorige pagina`: gaat naar de vorige [pagina](../pages).
- `Alles selecteren`: selecteert alle elementen op het canvas.
- `Plakken`: plakt de inhoud van het klembord.
- `Gereedschap 1–10`: activeert het gereedschap op de gekozen werkbalkpositie.

Stel de draaihoek en zoomstap van het canvas in via `Instellingen` → `Gedrag`.

---

## Muis

### Muisinstellingen

|                     Eigenschap | Standaard | Beschrijving                                                                                    |
| -----------------------------: | :-------: | :---------------------------------------------------------------------------------------------- |
| Verberg cursor tijdens tekenen |    true   | Verbergt de muisaanwijzer tijdens het tekenen, zodat je de lijn goed kunt zien. |

### Muissnelkoppelingen

**Gereedschap activeren**:

- `Links`: linkermuisknop ingedrukt houden. Standaard `Actief gereedschap`
- `Midden`: muiswiel ingedrukt houden. Standaard `Handje`
- `Rechts`: rechtermuisknop ingedrukt houden. Standaard `Werkbalkpositie 2`
- `Terug`: klikken op de vierde knop aan de zijkant van sommige muizen.
- `Vooruit`: klikken op de vijfde knop aan de zijkant van sommige muizen.

**Documentacties**:

_Alle documentacties voor de muis staan standaard op `Geen`._

- `Dubbel links`: dubbelklikken op de linkermuisknop
- `Driemaal links`: driemaal klikken op de linkermuisknop
- `Dubbel midden`: dubbelklikken op het muiswiel
- `Driemaal midden`: driemaal klikken op het muiswiel
- `Dubbel rechts`: dubbelklikken op de rechtermuisknop
- `Driemaal rechts`: driemaal klikken op de rechtermuisknop
- `Dubbel terug`: dubbelklikken op de vierde muisknop aan de zijkant
- `Driemaal terug`: driemaal klikken op de vierde muisknop aan de zijkant
- `Dubbel vooruit`: dubbelklikken op de vijfde muisknop aan de zijkant
- `Driemaal vooruit`: driemaal klikken op de vijfde muisknop aan de zijkant

## Aanraking

### Aanraakinstellingen

|            Eigenschap | Standaard | Beschrijving                                                                                                        |
| --------------------: | :-------: | :------------------------------------------------------------------------------------------------------------------ |
|         Invoergebaren |    true   | Verplaats het canvas en zoom met aanraakgebaren, ook als je een tekengereedschap hebt geselecteerd. |
| Verplaats naar gebaar |    true   | Laat multi-touch gebaren het canvas verplaatsen in plaats van interactie met notitie-inhoud.        |

### Snelkoppelingen voor aanraking

**Gereedschap activeren**:

- `Aanraking`: het scherm aanraken. Standaard `Actief gereedschap`

**Documentacties**:

_Alle documentacties voor aanraking staan standaard op `Geen`._

- `Actie bij dubbeltik`: tweemaal tikken
- `Actie bij driemaal tikken`: driemaal tikken
- `Tikken met twee vingers`: tegelijk met twee vingers tikken
- `Tikken met drie vingers`: tegelijk met drie vingers tikken

## Toetsenbord {#keyboard}

Ga naar **Instellingen → Invoer → Toetsenbord**. Gebruik **Ingedrukt houden** voor gereedschappen, **Algemeen** en **Project** voor documentacties en **Label** voor [labelopmaak](#editing-a-label).

Kies een actie en druk op de nieuwe toetsencombinatie. Gebruikt een andere actie die combinatie al, wijzig dan eerst die koppeling. Herstel de standaardinstelling met de resetknop.
Botst na een update een nieuwe standaardsneltoets met je eigen sneltoets, dan blijft je eigen sneltoets werken. De toetsenbordinstellingen tonen beide conflicterende acties.

### Sneltoetsen bij ingedrukt houden

_Er is geen standaardconfiguratie. Je kunt zelf toetsen koppelen aan **gereedschappen activeren**._

### Algemeen

- `Ctrl` + `N`: Nieuw bestand
- `Ctrl` + `Shift` + `N`: Nieuw bestand van template
- `Ctrl` + `Shift` + `S`: Exporteren
- `Ctrl` + `Shift` + `E`: Exporteer als tekst
- `Ctrl` + `Alt` + `Shift` + `E`: Exporteren als afbeelding
- `Ctrl` + `Shift` + `P`: Exporteren als PDF
- `Ctrl` + `Alt` + `E`: Exporteren als SVG
- `Ctrl` + `Alt` + `P`: Pakketten openen
- `Ctrl` + `Alt` + `S`: Instellingen openen
- `Escape`: annuleren

### Project

- `Ctrl` + `K`: zoeken openen
- `Ctrl` + `Z`: Herstel
- `Ctrl` + `Y`: Opnieuw
- `Ctrl` + `Shift` + `B`: achtergrondvenster openen
- `Ctrl` + `S`: Opslaan
- `Alt` + `S`: verander pad
- `Ctrl` + `+`: Inzoomen
- `Ctrl` + `-`: Uitzoomen
- `Ctrl` + `Shift` + `Left`: Linksom draaien
- `Ctrl` + `Shift` + `Right`: Rechts draaien
- Houd `Shift` + `Spatie` ingedrukt en sleep met de muis of stylus om rond het midden van het canvas te draaien (instelbaar via Instellingen → Invoer → Toetsenbord → Project).
- `F11`: Volledig scherm
- `F12`: Verberg UI
- `Arrow Right`: Volgende slide
- `Arrow Left`: Vorige slide
- `Page Down`: Volgende pagina
- `Page Up`: Vorige pagina
- `Ctrl` + `Space`: Presentatie pauzeren
- `Ctrl` + `A`: Alles selecteren
- `Ctrl` + `V`: Plakken
- `Ctrl` + (`1` - `0`): Wissel naar tool

### Een label bewerken

Deze sneltoetsen werken tijdens het bewerken van een label. Op macOS en iOS kun je bij de standaardsneltoetsen voor labels ook `Command` gebruiken in plaats van `Ctrl`.

| Sneltoets              | Opgemaakte tekst | Markdown         |
| ---------------------- | ---------------- | ---------------- |
| `Ctrl` + `B`           | Vet              | Vet              |
| `Ctrl` + `I`           | Cursief          | Cursief          |
| `Ctrl` + `U`           | Onderstrepen     | —                |
| `Ctrl` + `Shift` + `X` | Doorhalen        | Doorhalen        |
| `Ctrl` + accent grave  | —                | Code in de tekst |
| `Ctrl` + `L`           | Links uitlijnen  | —                |
| `Ctrl` + `E`           | Gecentreerd      | —                |
| `Ctrl` + `R`           | Rechts uitlijnen | —                |
| `Ctrl` + `J`           | Uitlijnen        | —                |

Selecteer tekst om die op te maken of gebruik een sneltoets voordat je typt. In Markdown omsluit de sneltoets de selectie met markeringen of zet de cursor ertussen.

## Stylus

### Stylusinstellingen

|                          Eigenschap |                    Waarden                    | Beschrijving                                                                                                       |
| ----------------------------------: | :-------------------------------------------: | :----------------------------------------------------------------------------------------------------------------- |
|                    Alleen peninvoer | Automatisch, Altijd aan, Altijd uitgeschakeld | Voorkomt onbedoelde strepen met je hand of muis door alleen tekenen met de stylus toe te staan.    |
| Schakelaar ‘Alleen peninvoer’ tonen |                  true, false                  | Toont de schakelaar ‘Alleen peninvoer’ in de editor zodra Butterfly een stylus detecteert.         |
|                         Negeer druk |             Nooit, Eerste, altijd             | Bepaalt of pendruk de lijn beïnvloedt en omzeilt onnauwkeurige drukmetingen van sommige stylussen. |

### Snelkoppelingen voor de stylus

De stylus gebruikt standaard de volgende **activeringen van gereedschappen**:

- `Stylus`: de stylus normaal gebruiken. Standaard `Actief gereedschap`
- `Omgekeerde stylus`: de stylus omgekeerd gebruiken. Standaard de ingebouwde voorinstelling voor de padgum. Bestaande koppelingen blijven behouden.
- `Eerste`: de primaire knop ingedrukt houden, indien ondersteund. Standaard `Werkbalkpositie 3` (vaak de padgum)
- `Tweede`: de secundaire knop ingedrukt houden, indien ondersteund. Standaard `Werkbalkpositie 2`

_Alle **documentacties** voor de stylus staan standaard op `Geen`._

- `Dubbel – stylus`: dubbeltikken met de stylus
- `Driemaal – stylus`: driemaal tikken met de stylus
- `Dubbel – omgekeerde stylus`: dubbeltikken met de omgekeerde stylus
- `Driemaal – omgekeerde stylus`: driemaal tikken met de omgekeerde stylus
- `Dubbel – eerste knop`: dubbeltikken met de stylus terwijl je de primaire knop ingedrukt houdt
- `Driemaal – eerste knop`: driemaal tikken met de stylus terwijl je de primaire knop ingedrukt houdt
- `Dubbel – tweede knop`: dubbeltikken met de stylus terwijl je de secundaire knop ingedrukt houdt
- `Driemaal – tweede knop`: driemaal tikken met de stylus terwijl je de secundaire knop ingedrukt houdt

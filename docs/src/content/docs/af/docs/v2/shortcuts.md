---
title: Kortpaaie
---

Met kortpaaie koppel jy spesifieke invoere aan aksies wat die redigeerder beïnvloed.

## Stel kortpaaie op {#configure}

Gaan eers na `Settings` → `Inputs` en kies die invoermetode wat jy wil opstel,
byvoorbeeld `Mouse`, `Touch`, `Keyboard` of `Stylus`. Jy sal ’n lys sien van die invoere wat jy kan aanpas
en die aksies waaraan hulle tans gekoppel is.

Hierdie aksies word verdeel in [gereedskapaktiveerders](#tool-activators)
en [dokumentaksies](#document-actions).

**Let wel:** Wanneer jy ’n kortpad vir ’n dubbel- of driedubbele tik toewys, word gewone wyserinvoer
vir die betrokke muisknoppie, raakinvoer of skryfpeninvoer gebuffer. ’n Kort enkeltik
word 500 ms nadat jy laat los het, deurgegee. As jy meer as 18 logiese pixels
van die beginposisie af beweeg, word die gebufferde invoer onmiddellik deurgegee
sodat jy nie vir die tiktydperk hoef te wag om te teken nie. Stel albei kortpaaie vir dié
invoer op `None` om die buffering af te skakel. Kortpaaie waar jy ’n sleutel inhou of met twee of
drie vingers tik, skakel dit nie aan nie.

## Gereedskapaktivering {#tool-activators}

Pas jou kontroles aan deur te verander watter gereedskap elke invoer aktiveer.

**Let wel:** Gereedskapaktiveerders word geïgnoreer terwyl sekere gereedskap gekies is, soos die kiesgereedskap,
die etiketgereedskap en die gebiedsgereedskap.

- `None`: Niks gebeur wanneer jy hierdie invoer gebruik nie.
- `Active Tool`: Die invoer gebruik die gereedskap wat tans op die nutsbalk gekies is.
- `Hand Tool`: Die invoer gebruik die handgereedskap as [tydelike gereedskap](../tools#temporary-tools)
  sodat jy oor die doek kan beweeg.
- `Presets`: Kies ’n gereedskapvoorafinstelling uit ’n kern- of gebruikerspak om onafhanklik van die nutsbalk
  as [tydelike gereedskap](../tools#temporary-tools) te gebruik. Kortpadetikette wys die gereedskap se naam gevolg deur die pak se naam. Die instellings
  stoor net die pad na die pak en die voorafinstelling. Bywerkings aan die voorafinstelling geld dus ook vir die invoer.
- `Specific Tool on Toolbar`: Die invoer gebruik die gereedskap op die aangeduide posisie op die nutsbalk as
  [tydelike gereedskap](../tools#temporary-tools). Die posisies
  word
  van links af getel. As jy posisie `1` kies, word die eerste stuk gereedskap links
  gekies. Die skermskoot hieronder wys hoe die posisies genommer word. Vir
  inligting oor hoe om jou gereedskap te herrangskik,
  sien [Pas die nutsbalk aan](../intro/#customizing-the-toolbar).

![Genommerde nutsbalk](toolbar_numbered.png)

## Dokumentaksies {#document-actions}

- `None`: Niks gebeur nie
- `Long press`: Maak die [kontekskieslys](../context_menu) oop
- `Search`: Soek na bladsye en gereedskap in die dokument
- `Undo`: Aktiveer [Ontdoen](../tools/undo)
- `Redo`: Aktiveer [Herdoen](../tools/redo)
- `Background`: Maak die [agtergronddialoog](../background) oop
- `Save`: Stoor die dokument se toestand
- `Change path`: Verander die stoorplek van die dokument relatief tot die `Documents`-gids
  in die [datagids](../storage/#data-directory).
- `Zoom in`: Zoem op die huidige posisie op die doek in. Sien [Kamera](../utilities/#camera).
- `Zoom out`: Zoem op die huidige posisie op die doek uit. Sien [Kamera](../utilities/#camera).
- `Rotate left`: Draai die doek antikloksgewys. Sien [Kamera](../utilities/#camera).
- `Rotate right`: Draai die doek kloksgewys. Sien [Kamera](../utilities/#camera).
- `Full screen`: Skakel [volskerm](../tools/full_screen) aan of af
- `Hide UI`: Versteek alles behalwe die doek. Klik op die `Exit`-knoppie regs
  onder om dié aansig te verlaat.
- `Next page`: Gaan na die volgende [bladsy](../pages)
- `Previous page`: Gaan na die vorige [bladsy](../pages)
- `Select all`: Kies al die elemente op die doek
- `Paste`: Plak die knipbordinhoud
- `Tool 1-10`: Aktiveer die gereedskap op die aangeduide nutsbalkposisie

Verander die doek se draai- en zoemstap onder `Settings` → `Behaviours`.

---

## Muis

### Muisinstellings

|                    Eienskap | Verstek | Beskrywing                                                                              |
| --------------------------: | :-----: | :-------------------------------------------------------------------------------------- |
| Versteek wyser tydens teken |   true  | Versteek die muiswyser terwyl jy teken sodat dit nie die lyn bedek nie. |

### Muiskortpaaie

**Gereedskapaktivering**:

- `Left`: Wanneer jy die linkermuisknoppie inhou. Die verstek is `Active Tool`
- `Middle`: Wanneer jy die muiswiel inhou. Die verstek is `Hand Tool`
- `Right`: Wanneer jy die regtermuisknoppie inhou. Die verstek is `Toolbar Position 2`
- `Back`: Wanneer jy op die vierde knoppie aan die kant van sommige muise klik.
- `Forward`: Wanneer jy op die vyfde knoppie aan die kant van sommige muise klik.

**Dokumentaksies**:

_Die muis se dokumentaksies is by verstek almal op `None` gestel._

- `2× Links`: Klik twee keer op die linkermuisknoppie
- `3× Links`: Klik drie keer op die linkermuisknoppie
- `2× Middel`: Klik twee keer op die muiswiel
- `3× Middel`: Klik drie keer op die muiswiel
- `2× Regs`: Klik twee keer op die regtermuisknoppie
- `3× Regs`: Klik drie keer op die regtermuisknoppie
- `2× Terug`: Klik twee keer op die vierde knoppie aan die kant van die muis, indien beskikbaar
- `3× Terug`: Klik drie keer op die vierde knoppie aan die kant van die muis, indien beskikbaar
- `2× Vorentoe`: Klik twee keer op die vyfde knoppie aan die kant van die muis, indien beskikbaar
- `3× Vorentoe`: Klik drie keer op die vyfde knoppie aan die kant van die muis, indien beskikbaar

## Raak

### Raakinstellings

|         Eienskap | Verstek | Beskrywing                                                                                                              |
| ---------------: | :-----: | :---------------------------------------------------------------------------------------------------------------------- |
|     Invoergebare |   true  | Laat jou met raakgebare oor die doek beweeg en zoem, selfs terwyl tekengereedskap gekies is.            |
| Skuif met gebare |   true  | Gebruik gebare met meer as een vinger om die doek te skuif eerder as om die nota se inhoud te verander. |

### Raakkortpaaie

**Gereedskapaktivering**:

- `Touch`: Wanneer jy aan die skerm raak. Die verstek is `Active Tool`

**Dokumentaksies**:

_Die dokumentaksies vir raakinvoer is by verstek almal op `None` gestel._

- `Aksie met dubbel druk`: Tik twee keer
- `Aksie met drievoudige druk`: Tik drie keer
- `Tik met twee vingers`: Tik met twee vingers tegelyk
- `Tik met drie vingers`: Tik met drie vingers tegelyk

## Sleutelbord {#keyboard}

Onder **Instellings → Invoere → Sleutelbord**, gebruik **Inhoukortpaaie** vir gereedskapaktiveerders,
**Algemeen** en **Projek** vir dokumentaksies en **Etiket** vir
[etiketformatering](#editing-a-label).

Kies ’n aksie en druk die nuwe sleutelkombinasie. As ’n ander aksie dit reeds
gebruik, verander eers daardie toewysing. Gebruik die terugstelknoppie om die verstek te herstel.
As ’n nuwe verstek ná ’n opdatering met ’n gestoorde pasgemaakte kortpad bots,
bly die pasgemaakte kortpad werk. Die sleutelbordinstellings wys albei botsende aksies.

### Kortpaaie vir ingehoue sleutels

_Daar is geen verstekopstelling nie. Jy kan enige sleutelkombinasies
by die **gereedskapaktiveerders** voeg._

### Algemeen

- `Ctrl` + `N`: Nuwe lêer
- `Ctrl` + `Shift` + `N`: Nuut uit sjabloon
- `Ctrl` + `Shift` + `S`: Voer uit
- `Ctrl` + `Shift` + `E`: Voer as teks uit
- `Ctrl` + `Alt` + `Shift` + `E`: Voer as prent uit
- `Ctrl` + `Shift` + `P`: Voer as PDF uit
- `Ctrl` + `Alt` + `E`: Voer as SVG uit
- `Ctrl` + `Alt` + `P`: Maak pakkette oop
- `Ctrl` + `Alt` + `S`: Maak instellings oop
- `Escape`: Ontsnap

### Projek

- `Ctrl` + `K`: Maak soektog oop
- `Ctrl` + `Z`: Ontdoen
- `Ctrl` + `Y`: Herdoen
- `Ctrl` + `Shift` + `B`: Maak die agtergronddialoog oop
- `Ctrl` + `S`: Stoor
- `Alt` + `S`: Verander pad
- `Ctrl` + `+`: Zoem in
- `Ctrl` + `-`: Zoem uit
- `Ctrl` + `Shift` + `Left`: Draai links
- `Ctrl` + `Shift` + `Right`: Draai regs
- Hou `Shift` + `Space` in en sleep met die muis of skryfpen om rondom die middel van die doek te draai (verstelbaar onder Instellings → Invoere → Sleutelbord → Projek)
- `F11`: Volskerm
- `F12`: Versteek koppelvlak
- `Arrow Right`: Volgende skyfie
- `Arrow Left`: Vorige skyfie
- `Page Down`: Volgende bladsy
- `Page Up`: Vorige bladsy
- `Ctrl` + `Space`: Onderbreek aanbieding
- `Ctrl` + `A`: Kies alles
- `Ctrl` + `V`: Plak
- `Ctrl` + (`1` - `0`): Skakel oor na hulpmiddel

### Wysig ’n etiket

Dié kortpaaie werk terwyl jy ’n etiket redigeer. Op macOS en iOS kan jy ook
`Command` in plaas van `Ctrl` vir die versteketiketkortpaaie gebruik.

| Kortpad                | Rykteks       | Markdown   |
| ---------------------- | ------------- | ---------- |
| `Ctrl` + `B`           | Vetdruk       | Vetdruk    |
| `Ctrl` + `I`           | Kursief       | Kursief    |
| `Ctrl` + `U`           | Onderstreep   | —          |
| `Ctrl` + `Shift` + `X` | Deurstreep    | Deurstreep |
| `Ctrl` + Truaksent     | —             | Inlynkode  |
| `Ctrl` + `L`           | Belyn links   | —          |
| `Ctrl` + `E`           | Middel        | —          |
| `Ctrl` + `R`           | Belyn regs    | —          |
| `Ctrl` + `J`           | Blokparagraaf | —          |

Kies teks om dit te formateer of gebruik ’n kortpad voordat jy tik. In Markdown
plaas die kortpad merkers om die seleksie of die wyser tussen hulle.

## Skryfpen

### Stylusinstellings

|                               Eienskap |             Waardes             | Beskrywing                                                                                                                                    |
| -------------------------------------: | :-----------------------------: | :-------------------------------------------------------------------------------------------------------------------------------------------- |
|                   Slegs skryfpeninvoer | Outomaties, Altyd aan, Altyd af | Voorkom onbedoelde merke met jou hand of muis wanneer jy net met die skryfpen kan teken.                                      |
| Wys skakelaar vir slegs skryfpeninvoer |           true, false           | Wys ’n skakelaar vir slegs skryfpeninvoer in die redigeerder sodra Butterfly ’n skryfpen bespeur.                             |
|                          Ignoreer druk |       Nooit, Eerste, Altyd      | Bepaal of druk op die skryfpen die lyn beïnvloed en bied ’n oplossing vir onakkurate druklesings van sommige skryfpennetjies. |

### Styluskortpaaie

Die skryfpen is by verstek vir die volgende
**gereedskapaktiveerders** opgestel:

- `Stylus`: Wanneer jy die skryfpen normaal gebruik. Die verstek is `Active Tool`
- `Inverted Stylus`: Wanneer jy die skryfpen omgekeerd gebruik. Die verstek is die kernpak se paduitveërvoorafinstelling (bestaande gestoorde toewysings bly behoue)
- `First`: Terwyl jy die hoofknoppie inhou, indien ondersteun. Die verstek is `Toolbar Position 3` (dikwels
  die paduitveër)
- `Second`: Terwyl jy die tweede knoppie inhou, indien ondersteun. Die verstek is `Toolbar Position 2`

_Die skryfpen se **dokumentaksies** is by verstek almal op `None` gestel._

- `2× Skryfpen`: Tik twee keer met die skryfpen
- `3× Skryfpen`: Tik drie keer met die skryfpen
- `2× Omgekeerde skryfpen`: Tik twee keer met die omgekeerde skryfpen
- `3× Omgekeerde skryfpen`: Tik drie keer met die omgekeerde skryfpen
- `2× Eerste`: Tik twee keer met die skryfpen terwyl jy die eerste knoppie inhou
- `3× Eerste`: Tik drie keer met die skryfpen terwyl jy die eerste knoppie inhou
- `2× Tweede`: Tik twee keer met die skryfpen terwyl jy die tweede knoppie inhou
- `3× Tweede`: Tik drie keer met die skryfpen terwyl jy die tweede knoppie inhou

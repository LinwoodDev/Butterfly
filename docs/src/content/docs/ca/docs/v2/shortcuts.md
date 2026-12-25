---
title: Dreceres
---

Les dreceres permeten assignar entrades concretes a accions de l’editor.

## Configurar les dreceres {#configure}

Per començar, ves a `Settings` → `Inputs` i tria el mètode d’entrada que vulguis configurar,
com ara `Mouse`, `Touch`, `Keyboard` o `Stylus`. Veuràs una llista de les entrades configurables
i les accions que tenen assignades.

Aquestes accions es divideixen en [activadors d’eines](#tool-activators)
i [accions del document](#document-actions).

**Nota:** quan assignes una drecera de doble o triple toc, l’aplicació reté temporalment l’entrada normal del punter
per al botó del ratolí, l’entrada tàctil o el llapis digital corresponent. Un toc breu
i únic es processa 500 ms després de deixar anar el botó, aixecar el dit o separar el llapis. Si et desplaces més de 18 píxels
lògics des de la posició inicial, l’entrada retinguda es processa a l’instant perquè
puguis dibuixar sense haver d’esperar que s’acabi el termini del toc. Assigna el valor `None` a totes dues dreceres
d’aquesta entrada per evitar la retenció. Les dreceres de mantenir tecles premudes i les de
tocar amb dos o tres dits no activen aquesta retenció.

## Activadors d’eines {#tool-activators}

Pots personalitzar els controls canviant l’eina assignada a cada entrada.

**Nota:** els activadors d’eines s’ignoren quan tens seleccionades determinades eines, com ara Selecciona,
Etiqueta o Àrea.

- `None`: no passa res quan fas servir aquesta entrada.
- `Active Tool`: l’entrada actua com l’eina seleccionada a la barra d’eines.
- `Hand Tool`: l’entrada activa l’eina Mà com a [eina temporal](../tools#temporary-tools)
  perquè puguis desplaçar-te pel llenç.
- `Presets`: tria una eina predefinida d’un paquet bàsic o d’usuari per fer-la servir com a
  [eina temporal](../tools#temporary-tools) independentment de la barra d’eines. Les etiquetes de les dreceres mostren el nom de l’eina seguit del nom del paquet. La configuració
  només desa el paquet i el camí del valor predefinit, de manera que els canvis en aquest valor també s’apliquen a l’entrada.
- `Specific Tool on Toolbar`: l’entrada activa com a
  [eina temporal](../tools#temporary-tools) l’eina que ocupa la posició indicada a la barra. Les posicions
  es compten
  des de l’esquerra. Si indiques la posició `1`, se seleccionarà
  la primera eina de l’esquerra. La captura de pantalla següent mostra un exemple de com es numeren les posicions. Per
  saber com canviar l’ordre de les eines,
  consulta [Personalització de la barra d’eines](../intro/#customizing-the-toolbar).

![Barra d’eines numerada](toolbar_numbered.png)

## Accions del document {#document-actions}

- `None`: no fa res
- `Long press`: obre el [menú contextual](../context_menu)
- `Search`: cerca pàgines i eines al document
- `Undo`: activa l’[eina Desfés](../tools/undo)
- `Redo`: activa l’[eina Refés](../tools/redo)
- `Background`: obre el [diàleg Fons](../background)
- `Save`: desa l’estat del document
- `Change path`: canvia la ubicació del document respecte de la carpeta `Documents`
  del [directori de dades](../storage/#data-directory).
- `Zoom in`: amplia el llenç a la posició actual. Consulta [Càmera](../utilities/#camera).
- `Zoom out`: redueix el llenç a la posició actual. Consulta [Càmera](../utilities/#camera).
- `Rotate left`: gira el llenç en sentit antihorari. Consulta [Càmera](../utilities/#camera).
- `Rotate right`: gira el llenç en sentit horari. Consulta [Càmera](../utilities/#camera).
- `Full screen`: activa o desactiva la [pantalla completa](../tools/full_screen)
- `Hide UI`: amaga tot el que no sigui el llenç. Per sortir d’aquesta vista, prem el botó `Exit` de la
  cantonada inferior dreta.
- `Next page`: va a la [pàgina](../pages) següent
- `Previous page`: va a la [pàgina](../pages) anterior
- `Select all`: selecciona tots els elements del llenç
- `Paste`: enganxa el contingut del porta-retalls
- `Tool 1-10`: activa l’eina de la posició indicada de la barra d’eines

Pots canviar els increments de rotació i de zoom del llenç a `Settings` → `Behaviours`.

---

## Ratolí

### Configuració del ratolí

|                       Propietat | Per defecte | Descripció                                                                         |
| ------------------------------: | :---------: | :--------------------------------------------------------------------------------- |
| Amaga el cursor mentre dibuixes |     true    | Amaga el punter del ratolí mentre dibuixes perquè no tapi el traç. |

### Dreceres del ratolí

**Activadors d’eines**:

- `Left`: quan mantens premut el botó esquerre del ratolí. Per defecte, `Active Tool`
- `Middle`: quan mantens premuda la roda del ratolí. Per defecte, `Hand Tool`
- `Right`: quan mantens premut el botó dret del ratolí. Per defecte, `Toolbar Position 2`
- `Back`: quan prems el quart botó que alguns ratolins tenen al lateral.
- `Forward`: quan prems el cinquè botó que alguns ratolins tenen al lateral.

**Accions del document**:

_Per defecte, totes les accions del document amb el ratolí tenen el valor `None`._

- `2× Esquerra`: Feu clic dues vegades amb el botó esquerre del ratolí
- `3× Esquerra`: Feu clic tres vegades amb el botó esquerre del ratolí
- `2× Mig`: Feu clic dues vegades amb la roda del ratolí
- `3× Mig`: Feu clic tres vegades amb la roda del ratolí
- `2× Dreta`: Feu clic dues vegades amb el botó dret del ratolí
- `3× Dreta`: Feu clic tres vegades amb el botó dret del ratolí
- `2× Enrere`: Feu clic dues vegades amb el quart botó lateral del ratolí, si n’hi ha
- `3× Enrere`: Feu clic tres vegades amb el quart botó lateral del ratolí, si n’hi ha
- `2× Endavant`: Feu clic dues vegades amb el cinquè botó lateral del ratolí, si n’hi ha
- `3× Endavant`: Feu clic tres vegades amb el cinquè botó lateral del ratolí, si n’hi ha

## Tacte

### Configuració tàctil

|               Propietat | Per defecte | Descripció                                                                                                                               |
| ----------------------: | :---------: | :--------------------------------------------------------------------------------------------------------------------------------------- |
|        Gestos d'entrada |     true    | Et permet desplaçar el llenç i canviar-ne el zoom amb gestos tàctils encara que tinguis seleccionada una eina de dibuix. |
| Mou el llenç amb gestos |     true    | Utilitza els gestos amb diversos dits per moure el llenç en lloc d’interactuar amb el contingut de la nota.              |

### Dreceres tàctils

**Activadors d’eines**:

- `Touch`: quan toques la pantalla. Per defecte, `Active Tool`

**Accions del document**:

_Per defecte, totes les accions tàctils del document tenen el valor `None`._

- `Acció en prémer dues vegades`: Toqueu la pantalla dues vegades
- `Acció en prémer tres vegades`: Toqueu la pantalla tres vegades
- `Toc amb dos dits`: Toqueu la pantalla amb dos dits alhora
- `Toc amb tres dits`: Toqueu la pantalla amb tres dits alhora

## Teclat {#keyboard}

A **Configuració → Entrades → Teclat**, fes servir **Dreceres de pulsació mantinguda** per als activadors d’eines,
**General** i **Projecte** per a les accions del document i **Etiqueta** per
[donar format a les etiquetes](#editing-a-label).

Selecciona una acció i prem la combinació de tecles nova. Si una altra acció ja
la fa servir, canvia primer aquella assignació. Prem el botó de restabliment per recuperar el valor predeterminat.
Si després d’una actualització una drecera predeterminada nova entra en conflicte amb una de personalitzada,
la personalitzada continua funcionant. La configuració del teclat mostra les dues accions en conflicte.

### Dreceres en mantenir una tecla premuda

_No hi ha cap configuració predeterminada. Pots assignar les tecles que vulguis
als **activadors d’eines**._

### General

- `Ctrl` + `N`: Fitxer nou
- `Ctrl` + `Shift` + `N`: Crea a partir d’una plantilla
- `Ctrl` + `Shift` + `S`: Exporta
- `Ctrl` + `Shift` + `E`: Exporta com a text
- `Ctrl` + `Alt` + `Shift` + `E`: Exporta com a imatge
- `Ctrl` + `Shift` + `P`: Exporta com a PDF
- `Ctrl` + `Alt` + `E`: Exporta com a SVG
- `Ctrl` + `Alt` + `P`: Obre els paquets
- `Ctrl` + `Alt` + `S`: Obre la configuració
- `Escape`: tecla d’escapada

### Projecte

- `Ctrl` + `K`: Obre la cerca
- `Ctrl` + `Z`: Desfer
- `Ctrl` + `Y`: Tornar a fer
- `Ctrl` + `Shift` + `B`: Obre el diàleg del fons
- `Ctrl` + `S`: Desa
- `Alt` + `S`: Canvia el camí
- `Ctrl` + `+`: Amplia
- `Ctrl` + `-`: Redueix
- `Ctrl` + `Shift` + `Left`: Gira a l’esquerra
- `Ctrl` + `Shift` + `Right`: Gira a la dreta
- Mantén premudes `Shift` + `Space` i arrossega amb el ratolí o el llapis digital per girar al voltant del centre del llenç (configurable a Configuració → Entrades → Teclat → Projecte)
- `F11`: Pantalla completa
- `F12`: Amaga la interfície
- `Arrow Right`: Següent diapositiva
- `Arrow Left`: Diapositiva anterior
- `Page Down`: Pàgina següent
- `Page Up`: Pàgina anterior
- `Ctrl` + `Space`: Posa la presentació en pausa
- `Ctrl` + `A`: Selecciona-ho tot
- `Ctrl` + `V`: Enganxa
- `Ctrl` + (`1` - `0`): Canvia d’eina

### Editar una etiqueta

Aquestes dreceres funcionen mentre edites una etiqueta. Al macOS i a l’iOS també
pots fer servir `Command` en lloc de `Ctrl` per a les dreceres predeterminades de les etiquetes.

| Drecera                | Text enriquit       | Markdown      |
| ---------------------- | ------------------- | ------------- |
| `Ctrl` + `B`           | Negreta             | Negreta       |
| `Ctrl` + `I`           | Cursiva             | Cursiva       |
| `Ctrl` + `U`           | Subratllat          | —             |
| `Ctrl` + `Shift` + `X` | Ratllat             | Ratllat       |
| `Ctrl` + accent greu   | —                   | Codi en línia |
| `Ctrl` + `L`           | Alinea a l’esquerra | —             |
| `Ctrl` + `E`           | Centre              | —             |
| `Ctrl` + `R`           | Alinea a la dreta   | —             |
| `Ctrl` + `J`           | Justifica           | —             |

Selecciona el text per donar-li format o fes servir una drecera abans d’escriure. En Markdown, la
drecera envolta la selecció amb marques o col·loca el cursor entre les marques.

## Llapis digital

### Configuració del llapis digital

|                                     Propietat |                    Valors                    | Descripció                                                                                                                                 |
| --------------------------------------------: | :------------------------------------------: | :----------------------------------------------------------------------------------------------------------------------------------------- |
|              Entrada només amb llapis digital | Automàtic, Sempre activat, Sempre desactivat | Evita marques accidentals de la mà o del ratolí quan només es permet dibuixar amb el llapis digital.                       |
| Mostra l’interruptor del mode de només llapis |                  true, false                 | Quan Butterfly detecta un llapis digital, mostra a l’editor un interruptor per activar ràpidament el mode de només llapis. |
|                             Ignora la pressió |              Mai, Primer, Sempre             | Determina si la pressió del llapis modifica el traç i permet compensar les lectures de pressió imprecises d’alguns llapis. |

### Dreceres del llapis digital

Per defecte, el llapis digital està configurat amb els
**activadors d’eines** següents:

- `Stylus`: quan fas servir el llapis de la manera habitual. Per defecte, `Active Tool`
- `Inverted Stylus`: quan fas servir el llapis a l’inrevés. Per defecte es fa servir l’esborrador de traçats predefinit del paquet bàsic (es conserven les assignacions desades)
- `First`: mentre mantens premut el botó principal, si el llapis ho admet. Per defecte, `Toolbar Position 3` (sovint
  l’esborrador de traçats)
- `Second`: mentre mantens premut el botó secundari, si el llapis ho admet. Per defecte, `Toolbar Position 2`

_Per defecte, totes les **accions del document** del llapis digital tenen el valor `None`._

- `2× Llapis digital`: Toqueu la pantalla dues vegades amb el llapis digital
- `3× Llapis digital`: Toqueu la pantalla tres vegades amb el llapis digital
- `2× Llapis digital invertit`: Toqueu la pantalla dues vegades amb el llapis digital invertit
- `3× Llapis digital invertit`: Toqueu la pantalla tres vegades amb el llapis digital invertit
- `2× Primer`: Toqueu la pantalla dues vegades amb el llapis digital mentre manteniu premut el primer botó
- `3× Primer`: Toqueu la pantalla tres vegades amb el llapis digital mentre manteniu premut el primer botó
- `2× Segon`: Toqueu la pantalla dues vegades amb el llapis digital mentre manteniu premut el segon botó
- `3× Segon`: Toqueu la pantalla tres vegades amb el llapis digital mentre manteniu premut el segon botó

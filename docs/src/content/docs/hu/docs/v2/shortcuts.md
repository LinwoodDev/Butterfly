---
title: Billentyűparancsok
---

A gyorsparancsokkal adott beviteli eseményekhez rendelhet műveleteket a szerkesztőben.

## Gyorsparancsok beállítása {#configure}

Kezdésként nyissa meg a `Settings` → `Inputs` menüt, majd válassza ki a beállítandó beviteli módot,
például `Mouse`, `Touch`, `Keyboard` vagy `Stylus`. Megjelenik a beállítható beviteli események listája
a jelenleg hozzájuk rendelt műveletekkel együtt.

Ezek két csoportra oszthatók: [eszközaktiválók](#tool-activators)
és [dokumentumműveletek](#document-actions).

**Megjegyzés:** Dupla vagy tripla koppintáshoz rendelt gyorsparancs esetén a Butterfly átmenetileg tárolja
az adott egérgomb, érintés vagy érintőtoll szokásos beviteli eseményeit. Az egyszeri rövid
koppintást a felengedést követő 500 ms várakozás után továbbítja. Ha a mutató több mint 18 logikai
képponttal elmozdul a kezdeti helyétől, a tárolt bevitelt azonnal továbbítja, így
rajzoláskor nem kell megvárni a koppintási időkorlát lejártát. A késleltetés megszüntetéséhez állítsa az adott
bevitel mindkét gyorsparancsát `None` értékre. A nyomva tartott billentyűkhöz és a két- vagy
háromujjas koppintásokhoz rendelt gyorsparancsok nem kapcsolják be a késleltetést.

## Eszközök aktiválása {#tool-activators}

A vezérlés testreszabásához módosítsa, hogy az egyes beviteli módokhoz milyen eszközök tartoznak.

**Megjegyzés:** Bizonyos eszközök, például a Kijelölés,
a Címke és a Terület használatakor az eszközaktiválók nem működnek.

- `None` – Ennél a bevitelnél semmi sem történik.
- `Active Tool` – A bevitel az eszköztáron éppen kiválasztott eszközt használja.
- `Hand Tool` – A Kéz eszközt használja [ideiglenes eszközként](../tools#temporary-tools),
  így mozoghat a vásznon.
- `Presets` – Válasszon eszközbeállítást az alapcsomagból vagy egy felhasználói csomagból, és használja
  [ideiglenes eszközként](../tools#temporary-tools) az eszköztártól függetlenül. A gyorsparancsok felirata az eszköz nevét, majd a csomag nevét mutatja. A beállítások
  csak a csomag és a beállításkészlet útvonalát tárolják, így a készlet frissítései a bevitelre is érvényesek.
- `Specific Tool on Toolbar` – Az eszköztár megadott helyén lévő eszközt használja
  [ideiglenes eszközként](../tools#temporary-tools). A pozíciók
  számozása
  balról kezdődik, így az `1` érték megadásakor a bal szélső eszköz lesz
  kiválasztva. Az alábbi képernyőkép példát mutat a pozíciók számozására. Az eszközök
  átrendezéséről
  [Az eszköztár testreszabása](../intro/#customizing-the-toolbar) című részben olvashat.

![Számozott eszköztár](toolbar_numbered.png)

## Dokumentumműveletek {#document-actions}

- `None` – Semmi sem történik
- `Long press` – Megnyitja a [helyi menüt](../context_menu)
- `Search` – Oldalakat és eszközöket keres a dokumentumban
- `Undo` – Aktiválja a [Visszavonás eszközt](../tools/undo)
- `Redo` – Aktiválja az [Újra eszközt](../tools/redo)
- `Background` – Megnyitja a [Háttér párbeszédpanelt](../background)
- `Save` – Menti a dokumentum állapotát
- `Change path` – Módosítja a dokumentum helyét az [adatmappában](../storage/#data-directory) található
  `Documents` mappához képest.
- `Zoom in` – Nagyítja a vásznat az aktuális helyen. Lásd a [Kamera](../utilities/#camera) részt.
- `Zoom out` – Kicsinyíti a vásznat az aktuális helyen. Lásd a [Kamera](../utilities/#camera) részt.
- `Rotate left` – Az óramutató járásával ellentétes irányba forgatja a vásznat. Lásd a [Kamera](../utilities/#camera) részt.
- `Rotate right` – Az óramutató járásával megegyező irányba forgatja a vásznat. Lásd a [Kamera](../utilities/#camera) részt.
- `Full screen` – Be- vagy kikapcsolja a [teljes képernyős módot](../tools/full_screen)
- `Hide UI` – A vásznon kívül mindent elrejt. A nézetből a jobb alsó sarokban lévő
  `Exit` gombbal léphet ki.
- `Next page` – A következő [oldalra](../pages) lép
- `Previous page` – Az előző [oldalra](../pages) lép
- `Select all` – Kijelöli a vászon összes elemét
- `Paste` – Beilleszti a vágólap tartalmát
- `Tool 1-10` – Aktiválja az eszköztár megadott helyén lévő eszközt

A vászon elforgatásának és nagyításának lépésköze a `Settings` → `Behaviours` menüben módosítható.

---

## Egér

### Egérbeállítások

|                        Tulajdonság | Alapértelmezett | Leírás                                                                                |
| ---------------------------------: | :-------------: | :------------------------------------------------------------------------------------ |
| Rajzolás közben a kurzor elrejtése |       true      | Rajzolás közben elrejti az egérmutatót, hogy ne takarja el a vonalat. |

### Egérparancsok

**Eszközök aktiválása**:

- `Left` – A bal egérgomb nyomva tartásakor. Alapértelmezés: `Active Tool`
- `Middle` – Az egérgörgő nyomva tartásakor. Alapértelmezés: `Hand Tool`
- `Right` – A jobb egérgomb nyomva tartásakor. Alapértelmezés: `Toolbar Position 2`
- `Back` – Az egyes egerek oldalán található negyedik gomb megnyomásakor.
- `Forward` – Az egyes egerek oldalán található ötödik gomb megnyomásakor.

**Dokumentumműveletek**:

_Alapértelmezés szerint az egér összes dokumentumműveletének beállítása `None`._

- `2× Bal`: Kattintson kétszer a bal egérgombbal
- `3× Bal`: Kattintson háromszor a bal egérgombbal
- `2× Középső`: Kattintson kétszer az egérgörgővel
- `3× Középső`: Kattintson háromszor az egérgörgővel
- `2× Jobb`: Kattintson kétszer a jobb egérgombbal
- `3× Jobb`: Kattintson háromszor a jobb egérgombbal
- `2× Vissza`: Kattintson kétszer az egér oldalán lévő negyedik gombbal, ha van ilyen
- `3× Vissza`: Kattintson háromszor az egér oldalán lévő negyedik gombbal, ha van ilyen
- `2× Előre`: Kattintson kétszer az egér oldalán lévő ötödik gombbal, ha van ilyen
- `3× Előre`: Kattintson háromszor az egér oldalán lévő ötödik gombbal, ha van ilyen

## Érintés

### Érintési beállítások

|         Tulajdonság | Alapértelmezett | Leírás                                                                                                               |
| ------------------: | :-------------: | :------------------------------------------------------------------------------------------------------------------- |
|  Beviteli gesztusok |       true      | Érintéses gesztusokkal akkor is mozgathatja és nagyíthatja a vásznat, ha rajzeszköz van kiválasztva. |
| Mozgatás gesztussal |       true      | A többujjas gesztusok a jegyzet tartalma helyett a vásznat mozgatják.                                |

### Érintési gyorsparancsok

**Eszközök aktiválása**:

- `Touch` – A képernyő megérintésekor. Alapértelmezés: `Active Tool`

**Dokumentumműveletek**:

_Alapértelmezés szerint az összes érintéses dokumentumművelet beállítása `None`._

- `Művelet kétszeri megnyomáskor`: Koppintson kétszer
- `Művelet háromszori megnyomáskor`: Koppintson háromszor
- `Kétujjas koppintás`: Koppintson egyszerre két ujjal
- `Háromujjas koppintás`: Koppintson egyszerre három ujjal

## Billentyűzet {#keyboard}

A **Beállítások → Bemenetek → Billentyűzet** részen a **Nyomva tartás** az eszközaktiválók,
az **Általános** és a **Projekt** a dokumentumműveletek, a **Címke** pedig a
[címkeformázás](#editing-a-label) beállítására szolgál.

Válasszon ki egy műveletet, és nyomja meg az új billentyűkombinációt. Ha egy másik művelet már
használja, előbb módosítsa azt a hozzárendelést. Az alapértelmezést a visszaállítás gombbal állíthatja vissza.
Ha frissítés után egy új alapértelmezés ütközik egy mentett egyéni gyorsparanccsal,
az egyéni gyorsparancs továbbra is működik. A billentyűzet beállításaiban mindkét ütköző művelet megjelenik.

### Nyomva tartásos gyorsbillentyűk

_Nincs alapértelmezett beállítás. Tetszőleges billentyűket rendelhet
az **eszközaktiválókhoz**._

### Általános

- `Ctrl` + `N`: Új fájl
- `Ctrl` + `Shift` + `N`: Új sablonból
- `Ctrl` + `Shift` + `S`: Exportálás
- `Ctrl` + `Shift` + `E`: Exportálás szövegként
- `Ctrl` + `Alt` + `Shift` + `E`: Exportálás képként
- `Ctrl` + `Shift` + `P`: Exportálás PDF-ként
- `Ctrl` + `Alt` + `E`: Exportálás SVG-ként
- `Ctrl` + `Alt` + `P`: Csomagok megnyitása
- `Ctrl` + `Alt` + `S`: Beállítások megnyitása
- `Escape` – Kilépés

### Projekt

- `Ctrl` + `K`: Keresés megnyitása
- `Ctrl` + `Z`: Visszavonás
- `Ctrl` + `Y`: Újra
- `Ctrl` + `Shift` + `B`: A háttér párbeszédpaneljének megnyitása
- `Ctrl` + `S`: Mentés
- `Alt` + `S`: Elérési út módosítása
- `Ctrl` + `+`: Nagyítás
- `Ctrl` + `-`: Kicsinyítés
- `Ctrl` + `Shift` + `Left`: Forgatás balra
- `Ctrl` + `Shift` + `Right`: Forgatás jobbra
- Tartsa lenyomva a `Shift` + `Space` billentyűket, és húzza az egeret vagy az érintőtollat a vászon középpontja körüli forgatáshoz (beállítás: Beállítások → Bemenetek → Billentyűzet → Projekt)
- `F11`: Teljes képernyő
- `F12`: Felület elrejtése
- `Arrow Right`: Következő dia
- `Arrow Left`: Előző dia
- `Page Down`: Következő oldal
- `Page Up`: Előző oldal
- `Ctrl` + `Space`: Prezentáció szüneteltetése
- `Ctrl` + `A`: Mindet kijelöl
- `Ctrl` + `V`: Beillesztés
- `Ctrl` + (`1` - `0`): Váltás eszközre

### Címke szerkesztése

Ezeket a gyorsparancsokat címke szerkesztése közben használhatja. macOS-en és iOS-en a címkék alapértelmezett billentyűparancsainál
a `Command` billentyűt is használhatja a `Ctrl` helyett.

| Billentyűparancs          | Formázott szöveg | Markdown         |
| ------------------------- | ---------------- | ---------------- |
| `Ctrl` + `B`              | Félkövér         | Félkövér         |
| `Ctrl` + `I`              | Dőlt             | Dőlt             |
| `Ctrl` + `U`              | Aláhúzás         | —                |
| `Ctrl` + `Shift` + `X`    | Áthúzás          | Áthúzás          |
| `Ctrl` + fordított ékezet | —                | Soron belüli kód |
| `Ctrl` + `L`              | Balra igazítás   | —                |
| `Ctrl` + `E`              | Közép            | —                |
| `Ctrl` + `R`              | Jobbra igazítás  | —                |
| `Ctrl` + `J`              | Sorkizárt        | —                |

A formázáshoz jelölje ki a szöveget, vagy gépelés előtt használjon billentyűparancsot. Markdownban a
billentyűparancs jelölők közé foglalja a kijelölést, vagy közéjük helyezi a kurzort.

## Érintőtoll

### Érintőtoll beállításai

|                                Tulajdonság |              Értékek              | Leírás                                                                                                                                      |
| -----------------------------------------: | :-------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------ |
|                            Csak érintőtoll | Automatikus, Mindig be, Mindig ki | Ha csak az érintőtollal lehet rajzolni, elkerülhetők a kéz vagy az egér véletlen nyomai.                                    |
| A „Csak érintőtoll” kapcsoló megjelenítése |            true, false            | Érintőtoll észlelése után megjeleníti a „Csak érintőtoll” kapcsolót a szerkesztőben.                                        |
|             Nyomás figyelmen kívül hagyása |         Soha, Első, Mindig        | Meghatározza, hogy az érintőtoll nyomása módosítja-e a vonást, és segít kiküszöbölni egyes tollak pontatlan nyomásértékeit. |

### Érintőtoll gyorsparancsai

Az érintőtoll alapértelmezés szerint a
következő **eszközaktiválókkal** működik:

- `Stylus` – Az érintőtoll szokásos használatakor. Alapértelmezés: `Active Tool`
- `Inverted Stylus` – Az érintőtoll fordított használatakor. Alapértelmezés szerint az alapcsomag vonalradírját használja (a mentett hozzárendelések megmaradnak)
- `First` – Az elsődleges gomb nyomva tartásakor, ha támogatott. Alapértelmezés: `Toolbar Position 3` (gyakran
  a vonalradír)
- `Second` – A másodlagos gomb nyomva tartásakor, ha támogatott. Alapértelmezés: `Toolbar Position 2`

_Alapértelmezés szerint az érintőtoll összes **dokumentumműveletének** beállítása `None`._

- `2× Érintőtoll`: Koppintson kétszer az érintőtollal
- `3× Érintőtoll`: Koppintson háromszor az érintőtollal
- `2× Megfordított érintőtoll`: Koppintson kétszer a megfordított érintőtollal
- `3× Megfordított érintőtoll`: Koppintson háromszor a megfordított érintőtollal
- `2× Első`: Koppintson kétszer az érintőtollal az első gomb nyomva tartása közben
- `3× Első`: Koppintson háromszor az érintőtollal az első gomb nyomva tartása közben
- `2× Második`: Koppintson kétszer az érintőtollal a második gomb nyomva tartása közben
- `3× Második`: Koppintson háromszor az érintőtollal a második gomb nyomva tartása közben

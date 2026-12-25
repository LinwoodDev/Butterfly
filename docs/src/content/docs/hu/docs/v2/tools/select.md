---
title: Kiválasztás
---

A Kijelölés eszközzel jelöljön ki egy vagy több elemet a vásznon, majd mozgassa vagy méretezze át őket, illetve nyissa meg a [helyi menüjüket](../../context_menu). A **Téglalap** módban húzással jelölhet ki téglalap alakú területet, a **Lasszó** módban pedig körberajzolhatja a szabálytalan alakú tartalmat.

Egy elem kijelölése után nyissa meg a tulajdonságait a helyzet, az elforgatás és más értékek szerkesztéséhez. A helyi menü vágólap-, elrendezési, réteg-, gyűjtemény- és exportálási műveleteket kínál. Ha hosszan megérinti a vászon egy üres részét, oda illesztheti be a vágólap tartalmát.

## Beállítások

| Tulajdonság         | Alapértelmezett | Leírás                                                                                                           |
| ------------------- | :-------------: | ---------------------------------------------------------------------------------------------------------------- |
| Mód                 |     Téglalap    | A kijelölés módja. A Téglalap és a Lasszó közül választhat                                       |
| Találatérzékelés    |  Érintés bárhol | [Alakzatok kijelölési módja](#hit-mode)                                                                          |
| Arányos átméretezés |        —        | Nyissa le ezt a részt, és válassza ki, hogy a kijelölt elemek mely részei változzanak arányosan. |

Az **Arányos átméretezés** részben két független beállítás található:

| Beállítás                         | Alapértelmezett | Leírás                                                                                                                                                          |
| --------------------------------- | :-------------: | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Oldalarány megtartása             |        Ki       | Átméretezéskor megtartja a kijelölt elemek arányait. Kikapcsolt állapotban a Shift nyomva tartásával őrizheti meg az arányokat. |
| Vonalvastagság arányos módosítása |        Ki       | Átméretezéskor arányosan változtatja az elemek vonalvastagságát.                                                                                |

A kijelölés keretén lévő lakat csak a mozgatást korlátozza. Az oldalarány megőrzését nem befolyásolja.

### Találatérzékelés {#hit-mode}

Meghatározza, hogy az elem melyik részét kell megérinteni a kijelöléséhez.

Az Élek érintése és az Érintés bárhol beállítás csak [alakzatokra](../shape)
és [sokszögekre](../polygon) vonatkozik.

|                                Mód | Leírás                                                                                            |
| ---------------------------------: | :------------------------------------------------------------------------------------------------ |
|                   Teljes kijelölés | A kijelölt területnek teljesen körül kell zárnia az elemet.                       |
|     Kijelölés a szélek érintésekor | Az alakzat akkor lesz kijelölve, ha a kijelölt terület bármelyik élét metszi.     |
| Kijelölés bármely pont érintésekor | Az alakzat akkor lesz kijelölve, ha bármely része a kijelölt területen belül van. |

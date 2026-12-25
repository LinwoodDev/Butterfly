---
title: Radír
---

Ezzel az eszközzel törölheti az elemeket a papírról.

## Beállítások

|         Tulajdonság | Alapértelmezett | Leírás                                                                                                                                                                 |
| ------------------: | :-------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                 Mód |    Tollvonás    | A `Stroke` a vonások érintett részeit vágja ki, a többi részt megtartja. A `Path` a teljes érintett útvonalat vagy elemet eltávolítja. |
|           Vastagság |        5        | Vastagság                                                                                                                                                              |
|   Alakzatok törlése |  Érintés bárhol | [Alakzatok törlési módja](#erase-shapes-mode)                                                                                                                          |
| Minden elem törlése |      false      | Az Alakzatok törlése alatt tárgyalt elemek kivételével minden elem, például képek és vonalkódok törlését is engedélyezi.                               |

### Alakzatok törlési módja {#erase-shapes-mode}

Meghatározza, hogy az [alakzat](../shape) vagy [sokszög](../polygon) melyik részét kell megérinteni
a törléséhez.

|                             Mód | Leírás                                                                                |
| ------------------------------: | :------------------------------------------------------------------------------------ |
|            Alakzatok megtartása | A radír nem hat az alakzatokra.                                       |
|     Törlés a szélek érintésekor | Az alakzat törlődik, ha a radír bármelyik élét érinti.                |
| Törlés bármely pont érintésekor | Az alakzat törlődik, ha a radírt bárhol az alakzaton belül használja. |

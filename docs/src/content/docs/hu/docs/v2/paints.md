---
title: Festékek
---

A festés határozza meg a vonás vagy a kitöltés megjelenését. A [Toll](../tools/pen/), az [Alakzat](../tools/shape/) és a [Sokszög](../tools/polygon/) eszköznél a körvonal, illetve ahol értelmezhető, a kitöltés festését is beállíthatja. Nyissa meg az eszköz tulajdonságait, és válassza az Egyszínű, Színátmenet, Kép vagy SVG lehetőséget a festés vezérlőjén.

## Egyszínű {#solid-color}

Egyetlen színt használ a teljes vonáshoz vagy kitöltéshez. Válassza ki a [színválasztóval](../colors/). Azoknál az eszközöknél, amelyekkel zárt területet rajzolhat, a kezdeti kitöltés átlátszó, egyszínű festés.

| Tulajdonság | Alapértelmezett                           | Leírás                                                                                                                          |
| ----------- | ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| Szín        | Vonásoknál fekete, kitöltéseknél átlátszó | A festett terület színe.                                                                                        |
| Alfa        | Vonásoknál 255, kitöltéseknél 0           | Fedettség a teljesen átlátszótól (`0`) a teljesen átlátszatlanig (`255`). |
| Elmosás     | 0                                         | Lágyítja a festett terület szélét.                                                                              |

## Színátmenet

Egyenes vonal mentén vagy sugárirányban képez átmenetet a színpontok között. Ha egy meglévő festést színátmenetre vált, az első színpont átveszi az aktuális színt és alfaértéket. A közös **Alfa** csúszka az összes színpont alfaértékét módosítja, de a pontok külön is szerkeszthetők.

| Tulajdonság              | Alapértelmezett                                                  | Leírás                                                                                                                                  |
| ------------------------ | ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| Színátmenet csomópontjai | A `0` helyen fekete, az `1` helyen fehér                         | Minden színpontnak van eltolása, színe és alfaértéke. Az eltolás határozza meg, hol jelenik meg a szín. |
| Alfa                     | Új, átlátszatlan vonásnál 255, átlátszó kitöltésből átalakítva 0 | Az összes színpont fedettségét módosítja `0` és `255` között.                                                           |
| Elmosás                  | `0`                                                              | Lágyítja a festett szélt.                                                                                               |

### Lineáris színátmenet

A kezdő- és végpont határozza meg a színátmenet tengelyét. A koordináták a festett elemhez viszonyítandók. A `(0, 0)` a bal felső, az `(1, 1)` a jobb alsó sarok.

| Tulajdonság | Alapértelmezett | Leírás                                             |
| ----------- | --------------- | -------------------------------------------------- |
| Indítás     | `(0, 0)`        | A színátmenet tengelyének kezdete. |
| Vége        | `(1, 0)`        | A színátmenet tengelyének vége.    |

### Sugárirányú színátmenet

A sugárirányú színátmenet egy belső pontból egy külső kör felé terjed. A helyzetek a festett elemhez, a sugarak pedig a befoglaló téglalap átlójának feléhez viszonyítandók.

| Tulajdonság | Alapértelmezett                      | Leírás                                                                                     |
| ----------- | ------------------------------------ | ------------------------------------------------------------------------------------------ |
| Közép       | `(0.5, 0.5)`                         | A külső kör középpontja az elem határaihoz képest.                         |
| Sugár       | `0.5`                                | A külső kör sugara.                                                        |
| Fókuszpont  | Kikapcsolva, a középpontot használja | Kapcsolja be, ha a belső kezdőpontot el szeretné mozdítani a középpontból. |
| Fókuszsugár | `0`                                  | A belső kör sugara, ha a fókuszpont engedélyezve van.                      |

## Festés képpel vagy SVG-vel

A festés forrásaként importált raszterképet vagy SVG-t használhat. Válassza a **Kép** vagy az **SVG** lehetőséget, majd a festés vezérlőinél az **Importálás** gombbal válasszon fájlt. A forrást az alkalmazás a dokumentummal együtt tárolja.

| Tulajdonság | Alapértelmezett | Leírás                                                                                     |
| ----------- | --------------- | ------------------------------------------------------------------------------------------ |
| Forráskód   | Nincs           | A festett területen használandó kép vagy SVG.                              |
| Színezés    | Fehér           | Színszűrő. A teljesen fedő fehér megőrzi a forrás színeit. |
| Alfa        | 255             | A színezett forrás fedettsége `0` és `255` között.                         |
| Skálázás    | `0.25`          | A forrásminta mérete a festett területen.                                  |
| Elmosás     | `0`             | Lágyítja a festett szélt.                                                  |

Kép vagy SVG önálló vászonelemként való elhelyezéséhez lásd az [Importálás](../importing/) részt. Ha egy téglalap alakú területet vonalas vagy pontozott mintával fedne le, használja a [Textúra eszközt](../tools/texture/). Az egész oldalra kiterjedő mintákat a [Háttér](../background/) részen állíthatja be.

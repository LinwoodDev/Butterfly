---
title: Terület
---

A Terület eszközzel területeket hozhat létre, szerkeszthet és törölhet.

A területek működéséről a [Területek](../../areas) részben olvashat.

## Műveletek

| Egér                        | Érintés                         | Művelet                                       |
| :-------------------------- | :------------------------------ | :-------------------------------------------- |
| Húzás üres helyről          | Húzás üres helyről              | Új terület létrehozása                        |
| Húzás a területen belül     | Húzás a területen belül         | A terület mozgatása a tartalmával együtt      |
| Kattintás a területre       | Koppintás a területre           | Átméretező fogantyúk megjelenítése            |
| Fogantyú húzása             | Fogantyú húzása                 | A terület átméretezése                        |
| Húzás a középső egérgombbal | Két ujj                         | A vászon mozgatása                            |
| **Ctrl** + húzás            | Hosszú érintés, majd húzás      | Terület létrehozása egy másik területen belül |
| Jobb kattintás              | Hosszú érintés, majd felengedés | A terület szerkesztése                        |

## Beállítások {#configuration}

|        Tulajdonság | Alapértelmezett | Leírás                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| -----------------: | :-------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|       Név bekérése |      false      | Megjelenjen-e névbekérő ablak a létrehozás előtt.                                                                                                                                                                                                                                                                                                                                                                                                                             |
|               Szín | Nincs beállítva | A terület megjelenítéséhez választható szín.                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| Beállításkészletek |      nincs      | A terület méretbeállításainál elérhető előre megadott méretek és oldalarányok.                                                                                                                                                                                                                                                                                                                                                                                                |
|          Szélesség |       `0`       | Az új területek rögzített szélessége. A `0` értéknél az alkalmazás figyelmen kívül hagyja ezt a beállítást.                                                                                                                                                                                                                                                                                                                                                   |
|           Magasság |       `0`       | Az új területek rögzített magassága. A `0` értéknél az alkalmazás figyelmen kívül hagyja ezt a beállítást.                                                                                                                                                                                                                                                                                                                                                    |
|         Oldalarány |       `0`       | Az új területek rögzített oldalaránya. Válasszon egy előre beállított értéket az osztott vezérlőn, vagy adjon meg egyéni értéket a beviteli mezőben. Az oldalarány a szélesség és a magasság hányadosa. Ha az érték kisebb mint `1`, a terület magasabb, mint amilyen széles, ha pedig nagyobb mint `1`, szélesebb, mint amilyen magas. A `0` értéknél az alkalmazás figyelmen kívül hagyja ezt a beállítást. |

Három előre beállított oldalarány közül választhat:

- Négyzet (1:1)
- Álló oldal (1/sqrt(2)) – Az álló A4-es lap alapértelmezett oldalaránya.
- Fekvő oldal (sqrt(2)) – A fekvő A4-es lap alapértelmezett oldalaránya.

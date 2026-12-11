---
title: Narzędzie siatki
---

:::note[🔘 Narzędzie przełączalne]

To jest specjalne narzędzie.
It can't be selected and will run the action immediately when you click on it.

:::

Po włączeniu, na całej kanvie pojawi się siatka.
Wszystko, co będziesz robił na płótnie będzie przyciągane do tej siatki.

The grid is a canvas aid. To draw straight lines at a chosen angle, use the [Ruler tool](../ruler/). To make a grid part of the page itself, configure a [pattern background](../../background/#pattern-layers).

## Konfiguracja

|                Własność |           Domyślny          | Opis                                                                                                   |
| ----------------------: | :-------------------------: | :----------------------------------------------------------------------------------------------------- |
|                 Rozmiar | (20, 20) | The size of the grid cells on the x and y axis.                                        |
|                  Offset |  (0, 0)  | The offset of the grid on the x and y axis.                                            |
|                   Kolor |            Czarny           | The color of the grid.                                                                 |
|                    Alfa |             255             | The opacity of the grid lines.                                                         |
|        Szerokość obrysu |              1              | The width of the grid lines.                                                           |
| Zależny od powiększenia |           fałszywy          | Changes the grid cell spacing and snapping behavior relative to the zoom level.        |
|         Pozycja zależna |           fałszywy          | Makes the grid depend on the canvas position instead of staying fixed on the viewport. |

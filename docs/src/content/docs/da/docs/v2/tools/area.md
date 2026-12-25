---
title: Område
---

Med områdeværktøjet kan du oprette, redigere og slette områder.

Læs om områder under [Områder](../../areas).

## Handlinger

|               Mus               |   Berøring   |       Handling      |
| :-----------------------------: | :----------: | :-----------------: |
|       Venstreklik og træk       | Tryk og træk | Opret et nyt område |
| Klik med den midterste museknap |   To fingre  |     Flyt lærred     |
|            Højreklik            |  Langt tryk  |    Rediger område   |

## Indstillinger {#configuration}

|           Egenskab |   Standard   | Beskrivelse                                                                                                                                                                                                                                                                                                                                                                 |
| -----------------: | :----------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|        Bed om navn |     false    | Om du bliver bedt om et navn før oprettelse.                                                                                                                                                                                                                                                                                                                |
|              Farve | Ikke angivet | Valgfri farve til visning af området.                                                                                                                                                                                                                                                                                                                       |
| Forudindstillinger |     ingen    | Forudindstillede størrelser og sideforhold i områdets størrelsesindstillinger.                                                                                                                                                                                                                                                                              |
|             Bredde |      `0`     | Fast bredde på nye områder. Ved værdien `0` ignoreres indstillingen.                                                                                                                                                                                                                                                                        |
|              Højde |      `0`     | Fast højde på nye områder. Ved værdien `0` ignoreres indstillingen.                                                                                                                                                                                                                                                                         |
|       Billedformat |      `0`     | Fast højde-bredde-forhold for nye områder. Vælg en forudindstilling blandt knapperne, eller indtast en værdi i feltet. Forholdet beregnes som bredde divideret med højde. Under `1` er området højere end bredt, over `1` er det bredere end højt. Ved værdien `0` ignoreres indstillingen. |

Der er tre forudindstillede billedformater:

- Kvadrat (1:1)
- Stående side (1/sqrt(2)) – standardformatet for en stående A4-side.
- Liggende side (sqrt(2)) – standardformatet for en liggende A4-side.

---
title: Område
---

Med områdeværktøjet kan du oprette, redigere og slette områder.

Læs om områder under [Områder](../../areas).

## Handlinger

| Mus                                       | Berøring                 | Handling                          |
| :---------------------------------------- | :----------------------- | :-------------------------------- |
| Træk fra et tomt sted                     | Træk fra et tomt sted    | Opret et nyt område               |
| Træk inde i et område                     | Træk inde i et område    | Flyt området og dets indhold      |
| Klik på et område                         | Tryk på et område        | Vis størrelseshåndtag             |
| Træk i et håndtag                         | Træk i et håndtag        | Tilpas områdets størrelse         |
| Hold den midterste museknap nede, og træk | To fingre                | Flyt lærredet                     |
| **Ctrl** + træk                           | Tryk, hold nede, og træk | Opret et område i et andet område |
| Højreklik                                 | Tryk, hold nede, og slip | Rediger området                   |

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

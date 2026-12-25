---
title: Färgläggning
---

Färgläggningen styr hur ett streck eller en fyllning ser ut. Verktygen [Penna](../tools/pen/), [Form](../tools/shape/) och [Polygon](../tools/polygon/) har inställningar för färgläggning av streck och, i tillämpliga fall, fyllning. Öppna verktygets egenskaper och välj Enfärgad, Övertoning, Bild eller SVG under färgläggning.

## Enfärgad {#solid-color}

Använd en enda färg för hela strecket eller fyllningen. Välj färgen med [färgväljaren](../colors/). En genomskinlig enfärgad fyllning är standard för verktyg som kan omsluta ett område.

| Egenskap | Standard                                      | Beskrivning                                                                                                        |
| -------- | --------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Färg     | Svart för streck, genomskinlig för fyllningar | Det färglagda områdets färg.                                                                       |
| Alfa     | 255 för streck, 0 för fyllningar              | Opacitet från genomskinlig (`0`) till helt täckande (`255`). |
| Oskärpa  | 0                                             | Mjukar upp kanten på det färglagda området.                                                        |

## Övertoning

Blanda färgerna mellan färgstoppen i en linjär eller radiell övertoning. När du byter från en befintlig färgläggning till en övertoning får det första stoppet aktuell färg och aktuellt alfavärde. Det gemensamma reglaget **Alfa** ändrar alfavärdet för alla stopp. Du kan även redigera stoppen var för sig.

| Egenskap  | Standard                                                                           | Beskrivning                                                                                                                        |
| --------- | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Färgstopp | Svart vid `0`, vitt vid `1`                                                        | Varje stopp har en förskjutning, en färg och ett alfavärde. Förskjutningen avgör var färgen visas. |
| Alfa      | 255 för ett nytt heltäckande streck, 0 vid konvertering från genomskinlig fyllning | Ändrar opaciteten för alla stopp, från `0` till `255`.                                                             |
| Oskärpa   | `0`                                                                                | Mjukar upp den färglagda kanten.                                                                                   |

### Linjär övertoning

Start- och slutpositionerna definierar övertoningens axel. Koordinaterna är relativa till det färglagda elementet. `(0, 0)` är dess övre vänstra hörn och `(1, 1)` dess nedre högra hörn.

| Egenskap | Standard | Beskrivning                                   |
| -------- | -------- | --------------------------------------------- |
| Starta   | `(0, 0)` | Övertoningsaxelns startpunkt. |
| Slut     | `(1, 0)` | Övertoningsaxelns slutpunkt.  |

### Radiell övertoning

En radiell övertoning sprider sig från en inre punkt mot en yttre cirkel. Positionerna är relativa till det färglagda elementet och radierna till halva diagonalen i dess avgränsningsruta.

| Egenskap         | Standard                 | Beskrivning                                                                         |
| ---------------- | ------------------------ | ----------------------------------------------------------------------------------- |
| Centrera         | `(0.5, 0.5)`             | Den yttre cirkelns mittpunkt i förhållande till elementets gränser. |
| Radie            | `0.5`                    | Den yttre cirkelns radie.                                           |
| Fokuspunkt       | Av, använder mittpunkten | Aktivera för att flytta den inre startpunkten från mitten.          |
| Brännpunktsradie | `0`                      | Den inre cirkelns radie när fokuspunkten är aktiverad.              |

## Färgläggning med bild och SVG

Använd en importerad rasterbild eller SVG som källa för färgläggningen. Välj **Bild** eller **SVG** och använd sedan **Importera** i färgläggningsinställningarna för att välja en fil. Källan sparas tillsammans med dokumentet.

| Egenskap | Standard | Beskrivning                                                                                   |
| -------- | -------- | --------------------------------------------------------------------------------------------- |
| Källa    | Ingen    | Bild eller SVG som ska användas i det färglagda området.                      |
| Färgton  | Vit      | Färgfilter. Vitt med högsta alfavärde bevarar källans färger. |
| Alfa     | 255      | Opacitet för den tonade källan, från `0` till `255`.                          |
| Skala    | `0.25`   | Källmönstrets storlek i det färglagda området.                                |
| Oskärpa  | `0`      | Mjukar upp den färglagda kanten.                                              |

Se [Import](../importing/) för att placera en bild eller SVG som ett separat element på ritytan. Använd [texturverktyget](../tools/texture/) för att täcka ett rektangulärt område med ett linjerat eller prickigt mönster. Mönster för hela sidan ställs in under [Bakgrund](../background/).

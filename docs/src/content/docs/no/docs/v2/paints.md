---
title: Streker og fyll
---

Farge- og mønsterinnstillingene styrer hvordan en strek eller et fyll ser ut. Verktøyene [Penn](../tools/pen/), [Form](../tools/shape/) og [Polygon](../tools/polygon/) har farge- og mønsterinnstillinger for streken og eventuelt fyllet. Åpne verktøyets egenskaper og velg Ensfarget, Fargeovergang, Bilde eller SVG i fargeinnstillingene.

## Ensfarget {#solid-color}

Bruk én farge på hele streken eller fyllet. Velg den med [fargevelgeren](../colors/). For verktøy som kan omslutte et område, er standardfyllet en gjennomsiktig enkeltfarge.

| Egenskap  | Standard                                  | Beskrivelse                                                                                                                 |
| --------- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Farge     | Svart for streker, gjennomsiktig for fyll | Fargen på det fargelagte området.                                                                           |
| Alfa      | 255 for streker, 0 for fyll               | Ugjennomsiktighet fra gjennomsiktig (`0`) til ugjennomsiktig (`255`). |
| Uskarphet | 0                                         | Mykner kanten på det fargelagte området.                                                                    |

## Fargeovergang

Bland farger mellom fargestopp langs en linje eller ut fra et sentrum. Når du bytter til en fargeovergang, bruker det første stoppet gjeldende farge og alfaverdi. Den felles glidebryteren **Alfa** endrer alfaverdien for alle stopp. Du kan også redigere stoppene enkeltvis.

| Egenskap   | Standard                                                                         | Beskrivelse                                                                                                                          |
| ---------- | -------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Fargestopp | Svart ved `0`, hvitt ved `1`                                                     | Hvert stopp har en forskyvning, en farge og en alfaverdi. Forskyvningen bestemmer hvor fargen vises. |
| Alfa       | 255 for en ny ugjennomsiktig strek, 0 ved konvertering fra et gjennomsiktig fyll | Endrer ugjennomsiktigheten for alle stopp fra `0` til `255`.                                                         |
| Uskarphet  | `0`                                                                              | Mykner den fargelagte kanten.                                                                                        |

### Lineær fargeovergang

Start- og sluttposisjonen definerer aksen for fargeovergangen. Koordinatene er relative til det fargelagte elementet. `(0, 0)` er øverst til venstre og `(1, 1)` nederst til høyre.

| Egenskap | Standard | Beskrivelse                                           |
| -------- | -------- | ----------------------------------------------------- |
| Begynn   | `(0, 0)` | Starten på aksen for fargeovergangen. |
| Slutt    | `(1, 0)` | Slutten på aksen for fargeovergangen. |

### Radiell fargeovergang

En radiell fargeovergang brer seg fra et indre punkt mot en ytre sirkel. Posisjonene er relative til det fargelagte elementet. Radiene er relative til halve diagonalen i elementets avgrensningsramme.

| Egenskap          | Standard           | Beskrivelse                                                                              |
| ----------------- | ------------------ | ---------------------------------------------------------------------------------------- |
| Midtstilt         | `(0.5, 0.5)`       | Sentrum av den ytre sirkelen, relativt til elementets avgrensningsramme. |
| Radius            | `0.5`              | Radiusen til den ytre sirkelen.                                          |
| Fokuspunkt        | Av, bruker sentrum | Slå på for å flytte det indre startpunktet bort fra sentrum.             |
| Brennpunktsradius | `0`                | Radiusen til den indre sirkelen når fokuspunktet er aktivert.            |

## Bilde og SVG som fargekilde

Bruk et importert rasterbilde eller en SVG som fargekilde. Velg **Bilde** eller **SVG**, og bruk deretter **Importer** i fargeinnstillingene for å velge en fil. Kilden lagres sammen med dokumentet.

| Egenskap  | Standard | Beskrivelse                                                                                     |
| --------- | -------- | ----------------------------------------------------------------------------------------------- |
| Kilde     | Ingen    | Bilde eller SVG som skal brukes i det fargelagte området.                       |
| Fargetone | Hvit     | Fargefilter. Hvitt med maksimal alfaverdi bevarer kildefargene. |
| Alfa      | 255      | Ugjennomsiktigheten til den tonede kilden, fra `0` til `255`.                   |
| Skala     | `0.25`   | Størrelsen på kildemønsteret i det fargelagte området.                          |
| Uskarphet | `0`      | Mykner den fargelagte kanten.                                                   |

Se [Import](../importing/) for å plassere et bilde eller en SVG som et eget element på lerretet. Bruk [teksturverktøyet](../tools/texture/) for å dekke et rektangulært område med linjer eller prikker. Mønstre for hele siden konfigureres under [Bakgrunn](../background/).

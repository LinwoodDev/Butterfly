---
title: Lijnen en vullingen
---

De opmaak bepaalt hoe een lijn of vulling eruitziet. Met de gereedschappen [Pen](../tools/pen/), [Vorm](../tools/shape/) en [Veelhoek](../tools/polygon/) stelt u de opmaak van de lijn en, indien van toepassing, de vulling in. Open de eigenschappen van het gereedschap en kies bij de opmaak Effen kleur, Kleurverloop, Afbeelding of SVG.

## Effen kleur {#solid-color}

Gebruik één kleur voor de volledige lijn of vulling. Kies de kleur met de [kleurkiezer](../colors/). Voor gereedschappen waarmee u een vlak kunt omsluiten is de vulling aanvankelijk een transparante effen kleur.

| Eigenschap | Standaard                                     | Beschrijving                                                                                                      |
| ---------- | --------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Kleur      | Zwart voor lijnen, transparant voor vullingen | Kleur van het ingekleurde gebied.                                                                 |
| Alfa       | 255 voor lijnen, 0 voor vullingen             | Dekking van transparant (`0`) tot volledig dekkend (`255`). |
| Vervaging  | 0                                             | Verzacht de rand van het ingekleurde gebied.                                                      |

## Kleurovergang

Laat kleuren tussen kleurstops lineair of radiaal in elkaar overlopen. Als u een bestaande opmaak in een kleurverloop verandert, neemt de eerste stop de huidige kleur en alfawaarde over. Met de algemene schuifregelaar **Alfa** wijzigt u de alfawaarde van alle stops. U kunt de stops ook afzonderlijk bewerken.

| Eigenschap  | Standaard                                                                      | Beschrijving                                                                                                                           |
| ----------- | ------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------- |
| Kleur stops | Zwart bij `0`, wit bij `1`                                                     | Elke stop heeft een positie, een kleur en een alfawaarde. De positie bepaalt waar de kleur verschijnt. |
| Alfa        | 255 voor een nieuwe dekkende lijn, 0 na omzetting van een transparante vulling | Wijzigt de dekking van alle stops van `0` tot `255`.                                                                   |
| Vervaging   | `0`                                                                            | Verzacht de ingekleurde rand.                                                                                          |

### Lineair kleurverloop

Het begin- en eindpunt bepalen de as van het kleurverloop. De coördinaten zijn relatief aan het ingekleurde element. `(0, 0)` is de linkerbovenhoek en `(1, 1)` de rechteronderhoek.

| Eigenschap | Standaard | Beschrijving                            |
| ---------- | --------- | --------------------------------------- |
| Beginnen   | `(0, 0)`  | Begin van de verloopas. |
| Beëindigen | `(1, 0)`  | Einde van de verloopas. |

### Radiaal kleurverloop

Een radiaal kleurverloop loopt van een punt binnenin naar een buitenste cirkel. Posities zijn relatief aan het ingekleurde element en stralen aan de helft van de diagonaal van het omsluitende kader.

| Eigenschap      | Standaard                          | Beschrijving                                                                                    |
| --------------- | ---------------------------------- | ----------------------------------------------------------------------------------------------- |
| Gecentreerd     | `(0.5, 0.5)`                       | Middelpunt van de buitenste cirkel ten opzichte van de grenzen van het element. |
| Radius          | `0.5`                              | Straal van de buitenste cirkel.                                                 |
| Brandpunt       | Uit, het middelpunt wordt gebruikt | Schakel deze optie in om het binnenste beginpunt uit het midden te verschuiven. |
| Brandpuntstraal | `0`                                | Straal van de binnenste cirkel wanneer het brandpunt is ingeschakeld.           |

## Afbeeldingen en SVG als opmaak

Gebruik een geïmporteerde rasterafbeelding of SVG als bron voor de opmaak. Kies **Afbeelding** of **SVG** en gebruik **Importeren** in de opmaakinstellingen om een bestand te kiezen. De bron wordt samen met het document opgeslagen.

| Eigenschap | Standaard | Beschrijving                                                                                                    |
| ---------- | --------- | --------------------------------------------------------------------------------------------------------------- |
| Bron       | geen      | Afbeelding of SVG voor het ingekleurde gebied.                                                  |
| Tint       | Wit       | Kleurfilter. Wit met de maximale alfawaarde behoudt de oorspronkelijke kleuren. |
| Alfa       | 255       | Dekking van de ingekleurde bron, van `0` tot `255`.                                             |
| Schaal     | `0.25`    | Grootte van het bronpatroon in het ingekleurde gebied.                                          |
| Vervaging  | `0`       | Verzacht de ingekleurde rand.                                                                   |

Zie [Importeren](../importing/) om een afbeelding of SVG als zelfstandig element op het canvas te plaatsen. Gebruik het [textuurgereedschap](../tools/texture/) om een rechthoekig gebied met lijnen of stippen te vullen. Patronen voor de hele pagina stelt u in onder [Achtergrond](../background/).

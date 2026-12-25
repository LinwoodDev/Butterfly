---
title: Streger og fyld
---

Farveindstillingerne bestemmer, hvordan en streg eller et fyld ser ud. Værktøjerne [Pen](../tools/pen/), [Figur](../tools/shape/) og [Polygon](../tools/polygon/) har farveindstillinger for stregen og eventuelt også for fyldet. Åbn værktøjets egenskaber, og vælg Ensfarvet, Farveovergang, Billede eller SVG under farveindstillingerne.

## Ensfarvet {#solid-color}

Brug samme farve i hele stregen eller fyldet. Vælg farven med [farvevælgeren](../colors/). Værktøjer, der kan omslutte et område, har som udgangspunkt gennemsigtigt, ensfarvet fyld.

| Egenskab | Standard                                | Varebeskrivelse                                                                                                   |
| -------- | --------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Farve    | Sort til streger, gennemsigtig til fyld | Farven på det farvelagte område.                                                                  |
| Alfa     | 255 for streger, 0 for fyld             | Opacitet fra gennemsigtig (`0`) til uigennemsigtig (`255`). |
| Sløring  | 0                                       | Blødgør kanten af det farvelagte område.                                                          |

## Farveforløb

Skab en lineær eller radial overgang mellem farvestop. Når du skifter til en farveovergang, bruger det første stop den aktuelle farve og alfaværdi. Den fælles **Alfa**-skyder ændrer alfaværdien for alle stop. Du kan også redigere hvert stop for sig.

| Egenskab      | Standard                                                                      | Varebeskrivelse                                                                                                                      |
| ------------- | ----------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Farve stopper | Sort ved `0`, hvid ved `1`                                                    | Hvert stop har en forskydning, en farve og en alfaværdi. Forskydningen bestemmer, hvor farven vises. |
| Alfa          | 255 for en ny uigennemsigtig streg, 0 ved konvertering fra gennemsigtigt fyld | Ændrer opaciteten for alle stop fra `0` til `255`.                                                                   |
| Sløring       | `0`                                                                           | Blødgør den farvelagte kant.                                                                                         |

### Lineært farveforløb

Start- og slutpositionen bestemmer farveovergangens akse. Koordinaterne er relative til det farvelagte element. `(0, 0)` er øverste venstre hjørne, og `(1, 1)` er nederste højre hjørne.

| Egenskab | Standard | Varebeskrivelse                                      |
| -------- | -------- | ---------------------------------------------------- |
| Start    | `(0, 0)` | Starten på farveovergangens akse.    |
| Slut     | `(1, 0)` | Slutningen på farveovergangens akse. |

### Radialt farveforløb

En radial farveovergang breder sig fra et indre punkt mod en ydre cirkel. Positionerne er relative til det farvelagte element, mens radierne er relative til halvdelen af diagonalen i elementets afgrænsningsramme.

| Egenskab          | Standard                  | Varebeskrivelse                                                                        |
| ----------------- | ------------------------- | -------------------------------------------------------------------------------------- |
| Centreret         | `(0.5, 0.5)`              | Den ydre cirkels centrum i forhold til elementets grænser.             |
| Radius            | `0.5`                     | Den ydre cirkels radius.                                               |
| Fokuseret punkt   | Slået fra, bruger centrum | Slå funktionen til for at flytte det indre startpunkt væk fra centrum. |
| Brændpunktsradius | `0`                       | Den indre cirkels radius, når fokuspunktet er aktiveret.               |

## Billeder og SVG som streg eller fyld

Brug et importeret rasterbillede eller en SVG som kilde til stregen eller fyldet. Vælg **Billede** eller **SVG**, og vælg derefter en fil med **Importér** i farveindstillingerne. Kilden gemmes sammen med dokumentet.

| Egenskab  | Standard | Varebeskrivelse                                                                                          |
| --------- | -------- | -------------------------------------------------------------------------------------------------------- |
| Kilde     | Ingen    | Billede eller SVG til det farvelagte område.                                             |
| Farvetone | Hvid     | Farvefilter. Hvid med fuld alfaværdi bevarer kildens oprindelige farver. |
| Alfa      | 255      | Den tonede kildes opacitet fra `0` til `255`.                                            |
| Skaler    | `0.25`   | Kildemønstrets størrelse i det farvelagte område.                                        |
| Sløring   | `0`      | Blødgør den farvelagte kant.                                                             |

Se [Import](../importing/), hvis du vil placere et billede eller en SVG som et selvstændigt element på lærredet. Brug [teksturværktøjet](../tools/texture/) til at dække et rektangulært område med linjer eller prikker. Mønstre for hele siden indstilles under [Baggrund](../background/).

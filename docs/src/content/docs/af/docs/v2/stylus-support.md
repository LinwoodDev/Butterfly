---
title: Ondersteuning vir skryfpennetjies
---

Hierdie blad beskryf hoe skryfpeninvoer tans in Butterfly werk.

## Ondersteunde platforms

- **Android / mobiel:** Skryfpeninvoer werk hier die beste en word tans hoofsaaklik op hierdie platform ondersteun.
- **Werkskerm (Linux):** Flutter se invoerondersteuning beperk tans die gebruik van skryfpennetjies.
- **Web:** Dikwels ’n goeie alternatief wanneer die skryfpen nie konsekwent op die werkskerm werk nie.

## Skryfpeninstellings

Onder **Instellings → Invoer → Skryfpen** kry jy die volgende skryfpenopsies:

Sien [Instellings](../settings/#inputs-and-view) vir die ander invoer- en aansigkontroles.

- **Slegs skryfpeninvoer** (verander in 2.5): help keer dat jy per ongeluk met jou vingers teken terwyl jy ’n skryfpen gebruik.
- **Skakelaar vir slegs skryfpeninvoer by skryfpenbespeuring:** wanneer ’n skryfpen bespeur word, word ’n vinnige skakelaar vir slegs skryfpeninvoer geaktiveer. Jy kan dit steeds onder **Instellings → Invoer → Skryfpen** afskakel.
- **Ignoreer druk:** nuttig wanneer drukdata onbetroubaar is. Dit help onder meer wanneer Firefox by die eerste invoer die verkeerde druk rapporteer.
- **Invoertoets:** laat jou kyk watter wyser- en skryfpengebeure jou toestel tans rapporteer.

## Skryfpenkortpaaie en wysertoets

Butterfly ondersteun skryfpenkortpaaie. Die knoppietoewysings kan volgens toestel en bedryfstelsel verskil. As die kortpaaie nie soos verwag werk nie, maak eers **Invoertoets** oop en gaan die knoppiewaardes na:

Jy kan die knoppies aan [gereedskapaktiveerders en dokumentaksies](../shortcuts/#tool-activators) toewys.

- Die **hoofknoppie** verskyn gewoonlik as `10` (`2`)
- Die **tweede knoppie** verskyn gewoonlik as `100` (`4`) of `100000` (`32`)

Dié waardes stem ooreen met die bisse in die wyserknoppievlae.

## Bekende beperkings van die raamwerk

Sommige probleme met skryfpennetjies ontstaan weens die manier waarop Flutter invoer hanteer en nie in Butterfly self nie.

- Probleem met die nasporing van die S Pen op Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Probleem met skryfpennetjies op Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

As jy hierdeur geraak word, meld dit asseblief steeds in Butterfly se foutlys aan en noem jou platform, toestelmodel en toepassingweergawe.

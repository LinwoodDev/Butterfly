---
title: Verwe
---

Verf bepaal hoe ’n lyn of vulling lyk. Die [pen](../tools/pen/), [vorm](../tools/shape/) en [poligoon](../tools/polygon/) bied verfinstellings vir hul lyne en, waar van toepassing, hul vullings. Maak die gereedskap se eienskappe oop en kies Enkelkleur, Kleurverloop, Prent of SVG by die verfkontrole.

## Enkelkleur {#solid-color}

Gebruik een kleur vir die hele lyn of vulling. Kies dit met die [kleurkieser](../colors/). Gereedskap waarmee jy ’n gebied kan omsluit, het aanvanklik ’n deursigtige enkelkleur as vulling.

| Eienskap  | Verstek                                   | Beskrywing                                                                                                            |
| --------- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| Kleur     | Swart vir lyne en deursigtig vir vullings | Die kleur van die geverfde gebied.                                                                    |
| Alfa      | 255 vir lyne en 0 vir vullings            | Ondeursigtigheid van deursigtig (`0`) tot ondeursigtig (`255`). |
| Vervaging | 0                                         | Versag die rand van die geverfde gebied.                                                              |

## Kleurverloop

Meng kleure tussen kleurpunte volgens ’n lineêre of radiale uitleg. Wanneer jy ’n bestaande verf na ’n kleurverloop verander, gebruik die eerste kleurpunt die huidige kleur en alfa. Die algemene **Alfa**-skuifknoppie verander elke kleurpunt se alfa. Jy kan kleurpunte ook afsonderlik redigeer.

| Eienskap   | Verstek                                                                                       | Beskrywing                                                                                                                             |
| ---------- | --------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| Kleurpunte | Swart by `0` en wit by `1`                                                                    | Elke kleurpunt het ’n verskuiwing, kleur en alfawaarde. Die verskuiwing bepaal waar die kleur verskyn. |
| Alfa       | 255 vir ’n nuwe ondeursigtige lyn en 0 wanneer dit van ’n deursigtige vulling omgeskakel word | Verander die ondeursigtigheid van alle kleurpunte van `0` tot `255`.                                                   |
| Vervaging  | `0`                                                                                           | Versag die geverfde rand.                                                                                              |

### Lineêre kleurverloop

Die begin- en eindposisie bepaal die as van die kleurverloop. Koördinate is relatief tot die geverfde element. `(0, 0)` is die boonste linkerhoek en `(1, 1)` die onderste regterhoek.

| Eienskap | Verstek  | Beskrywing                                        |
| -------- | -------- | ------------------------------------------------- |
| Begin    | `(0, 0)` | Begin van die kleurverloop se as. |
| Einde    | `(1, 0)` | Einde van die kleurverloop se as. |

### Radiale kleurverloop

’n Radiale kleurverloop versprei van ’n binnepunt na ’n buitenste sirkel. Posisies is relatief tot die geverfde element en radiusse tot die helfte van die hoeklyn van sy begrensingsreghoek.

| Eienskap      | Verstek                    | Beskrywing                                                                               |
| ------------- | -------------------------- | ---------------------------------------------------------------------------------------- |
| Middel        | `(0.5, 0.5)`               | Middelpunt van die buitenste sirkel relatief tot die element se grense.  |
| Radius        | `0.5`                      | Radius van die buitenste sirkel.                                         |
| Brandpunt     | Af, gebruik die middelpunt | Skakel aan om die binneste beginpunt van die middelpunt af weg te skuif. |
| Fokale radius | `0`                        | Radius van die binneste sirkel wanneer die brandpunt geaktiveer is.      |

## Verf met prente en SVG’s

Gebruik ’n ingevoerde rasterprent of SVG as verfbron. Kies **Prent** of **SVG** en gebruik dan **Voer in** by die verfkontroles om ’n lêer te kies. Die bron word saam met die dokument gestoor.

| Eienskap  | Verstek | Beskrywing                                                                                                   |
| --------- | ------- | ------------------------------------------------------------------------------------------------------------ |
| Bron      | Geen    | Prent of SVG vir die geverfde gebied.                                                        |
| Kleurtint | Wit     | Kleurfilter. Wit met die maksimum alfawaarde behou die oorspronklike kleure. |
| Alfa      | 255     | Ondeursigtigheid van die getinte bron, van `0` tot `255`.                                    |
| Skaal     | `0.25`  | Grootte van die bronpatroon in die geverfde gebied.                                          |
| Vervaging | `0`     | Versag die geverfde rand.                                                                    |

Sien [Invoer](../importing/) om ’n prent of SVG as ’n aparte element op die doek te plaas. Gebruik die [tekstuurgereedskap](../tools/texture/) om ’n reghoekige gebied met ’n gelinieerde of gestippelde patroon te bedek. Patrone vir die hele bladsy word onder [Agtergrond](../background/) opgestel.

---
title: Vælg
---

Brug Vælg til at markere et eller flere elementer på lærredet. Flyt dem, tilpas størrelsen, eller åbn [genvejsmenuen](../../context_menu). Vælg **Rektangel** for at trække en rektangulær markering eller **Lasso** for at tegne rundt om uregelmæssigt indhold.

Åbn egenskaberne for et markeret element for at ændre f.eks. position og rotation. Genvejsmenuen indeholder handlinger til udklipsholder, placering, lag, samlinger og eksport. Tryk længe på et tomt sted på lærredet for at indsætte udklipsholderens indhold dér.

## Konfiguration

| Egenskab                 |       Standard       | Beskrivelse                                                                                                      |
| ------------------------ | :------------------: | ---------------------------------------------------------------------------------------------------------------- |
| Tilstand                 |       Rektangel      | Markeringstilstand. Vælg mellem Rektangel og Lasso.                              |
| Registrering af berøring | Berør hvor som helst | [Tilstand for markering af former](#hit-mode)                                                                    |
| Proportionel skalering   |           —          | Udvid afsnittet, og vælg, hvilke dele af de markerede elementer der skal skaleres proportionalt. |

**Proportional skalering** indeholder to uafhængige valg:

| Valgmulighed         | Standard | Varebeskrivelse                                                                                                                                                      |
| -------------------- | :------: | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Behold aspektforhold |    Fra   | Bevar de markerede elementers proportioner ved skalering. Hold Shift nede for at bevare proportionerne, når funktionen er slået fra. |
| Skalér stregbredder  |    Fra   | Skalér stregbredden proportionalt med elementernes størrelse.                                                                                        |

Låsen på markeringens kant begrænser kun bevægelse. Den påvirker ikke bevarelsen af sideforholdet.

### Registrering af berøring {#hit-mode}

Bestemmer, hvilken del af et element du skal røre for at markere det.

Berør kanter og Berør hvor som helst gælder kun [former](../shape) og [polygoner](../polygon).

|                         Tilstand | Varebeskrivelse                                                              |
| -------------------------------: | :--------------------------------------------------------------------------- |
|                  Fuld udvælgelse | Markeringen skal omslutte hele elementet.                    |
|      Vælg ved berøring af kanter | Formen markeres, når markeringen skærer en kant.             |
| Vælg ved berøring hvor som helst | Formen markeres, når en del af den er inden for markeringen. |

---
title: Velg
---

Bruk utvalgsverktøyet for å velge ett eller flere elementer på lerretet. Deretter kan du flytte dem, endre størrelsen eller åpne [hurtigmenyen](../../context_menu). Velg **Rektangel** for å dra ut et rektangulært utvalg eller **Lasso** for å tegne rundt uregelmessig innhold.

Når du har valgt et element, kan du åpne egenskapene for å endre verdier som posisjon og rotasjon. Hurtigmenyen har handlinger for utklippstavle, rekkefølge, lag, samling og eksport. Trykk og hold på en tom del av lerretet for å lime inn innhold fra utklippstavlen der.

## Konfigurasjon

| Egenskap               |       Standard       | Beskrivelse                                                                                                         |
| ---------------------- | :------------------: | ------------------------------------------------------------------------------------------------------------------- |
| Modus                  |       Rektangel      | Utvalgsmodus. Du kan velge Rektangel eller Lasso                                                    |
| Treffmodus             | Berør hvor som helst | [Treffmodus for former](#hit-mode)                                                                                  |
| Proporsjonal skalering |           —          | Utvid denne delen for å velge hvilke deler av de valgte elementene som skal skaleres proporsjonalt. |

Delen **Proporsjonal skalering** har to uavhengige valg:

| Alternativ          | Standard | Beskrivelse                                                                                                                                                           |
| ------------------- | :------: | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Behold sideforhold  |    Av    | Behold proporsjonene til de valgte elementene når du endrer størrelsen. Hold inne Shift for å beholde proporsjonene når valget er av. |
| Skaler strekbredder |    Av    | Skaler elementenes strekbredde proporsjonalt når du endrer størrelsen.                                                                                |

Låsen i utvalgsrammen begrenser bare bevegelse. Den påvirker ikke om størrelsesforholdet bevares.

### Treffmodus {#hit-mode}

Angir hvilken del av et element du må berøre for å velge det.

Merk at Berør kanter og Berør hvor som helst bare gjelder [former](../shape)
og [polygoner](../polygon).

|                            Modus | Beskrivelse                                                                                     |
| -------------------------------: | :---------------------------------------------------------------------------------------------- |
|                       Fullt valg | Det merkede området må omslutte hele elementet.                                 |
|      Velg ved berøring av kanter | Formen velges når det merkede området krysser en av kantene.                    |
| Velg ved berøring hvor som helst | Formen velges når en hvilken som helst del av den ligger i det merkede området. |

---
title: Tabell
---

Bruk tabellverktøyet for å legge til et rutenett av celler på lerretet. Legg det til via **Legg til → Flater**, velg det og trykk eller klikk på et tomt sted for å opprette en tabell. Standardtabellen har tre rader og tre kolonner. Startstørrelsen følger antall rader og kolonner med mindre du angir fast bredde eller høyde i verktøyets egenskaper.

## Konfigurer verktøyet

Velg tabellverktøyet på nytt for å åpne egenskapene. Du kan angi antall rader og kolonner, bredde og høyde, kantfarge, strekbredde og -stil, fyllfarge og om utseendet skal avhenge av zoomnivået. Bruk [fargevelgeren](../../colors/) for kant- og fyllfarger. Disse innstillingene gjelder tabeller du oppretter med verktøyet.

## Rediger en eksisterende tabell

- Velg en celle med tabellverktøyet. Dra over flere celler for å velge et område.
- Åpne hurtigmenyen for en celle for å sette inn en rad over eller under den, sette inn en kolonne før eller etter den eller slette raden eller kolonnen cellen ligger i. En tabell må ha minst én rad og én kolonne.
- Åpne **Egenskaper** fra hurtigmenyen for å endre fyll, kantlinjer, radhøyde eller kolonnebredde for den valgte cellen. Endringer i radhøyde og kolonnebredde gjelder hele raden eller kolonnen.
- Velg en kantlinje for å redigere hele linjen. Velg samme linje igjen for å redigere ett segment. Åpne **Egenskaper** for å endre farge, bredde eller strekstil.
- Dra i en indre kantlinje for å endre størrelsen på tilstøtende rader eller kolonner.

Hvis du vil endre hele tabellen, velger du tabellelementet og bruker egenskapene til å endre antall rader og kolonner, kantlinjer og fyll. Bruk [utvalgsverktøyet](../select/) for å flytte eller ordne tabellen sammen med andre elementer på lerretet.

Tabellverktøyet lager et visuelt rutenett. Det støtter verken regnearkformler eller tekstredigering i cellene. Legg til [etiketter](../label/) separat hvis du trenger tekst over en tabell.

## Konfigurasjon

Disse innstillingene gjelder nye tabeller. Velg en eksisterende tabell for å redigere egenskapene til den.

| Egenskap             | Standard                    | Beskrivelse                                                                                                                                                |
| -------------------- | --------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Rader                | 3                           | Antall rader ved oppretting.                                                                                                               |
| Kolonner             | 3                           | Antall kolonner ved oppretting.                                                                                                            |
| Bredde               | 0                           | Fast tabellbredde. `0` bruker standardbredden basert på kolonnene.                                                         |
| Høyde                | 0                           | Fast tabellhøyde. `0` bruker standardhøyden basert på radene.                                                              |
| Kant                 | Svart, heltrukken, bredde 1 | Farge, bredde og strekstil for tabellens kantlinjer. For stiplede linjer kan du også angi lengden på streker og mellomrom. |
| Fyll                 | Gjennomsiktig               | Bakgrunnsfarge og alfa for tabellen.                                                                                                       |
| Avhengig av zoomnivå | Av                          | Tilpasser størrelsen på nye tabeller til zoomnivået.                                                                                       |

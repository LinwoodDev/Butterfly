---
title: Välj
---

Markera ett eller flera element på ritytan med markeringsverktyget. Sedan kan du flytta dem, ändra storlek eller öppna deras [kontextmeny](../../context_menu). Välj **Rektangel** för att dra ett rektangulärt markeringsområde eller **Lasso** för att rita runt oregelbundet innehåll.

När du har markerat ett element öppnar du dess egenskaper för att ändra värden som position och rotation. Kontextmenyn innehåller åtgärder för urklipp, ordning, lager, samlingar och export. Om du håller fingret på en tom del av ritytan kan du klistra in innehållet i urklipp där.

## Konfiguration

| Egenskap                      |       Standard       | Beskrivning                                                                                                          |
| ----------------------------- | :------------------: | -------------------------------------------------------------------------------------------------------------------- |
| Läge                          |       Rektangel      | Markeringsläge. Tillgängliga lägen är Rektangel och Lasso                                            |
| Träffläge                     | Vidrör var som helst | [Träffläge för former](#hit-mode)                                                                                    |
| Proportionell storleksändring |           —          | Fäll ut avsnittet för att välja vilka delar av de markerade elementen som ska skalas proportionellt. |

Avsnittet **Proportionell storleksändring** har två oberoende alternativ:

| Alternativ             | Standard | Beskrivning                                                                                                                                                                    |
| ---------------------- | :------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Behåll bildförhållande |    Av    | Behåll de markerade elementens proportioner när du ändrar storlek. Håll ned Skift för att behålla proportionerna när alternativet är avstängt. |
| Skala streckbredder    |    Av    | Skala elementens streckbredder proportionellt när du ändrar storlek.                                                                                           |

Låset i markeringsramen begränsar bara förflyttningar. Det påverkar inte om bildförhållandet bevaras.

### Träffläge {#hit-mode}

Anger vilken del av ett element du behöver vidröra för att markera det.

Observera att beröring av kanter och beröring var som helst bara gäller [former](../shape)
och [polygoner](../polygon).

|                            Läge | Beskrivning                                                                         |
| ------------------------------: | :---------------------------------------------------------------------------------- |
|                     Fullt urval | Markeringsområdet måste omsluta hela elementet.                     |
|     Välj vid beröring av kanten | Formen markeras när markeringsområdet skär någon av kanterna.       |
| Välj vid beröring var som helst | Formen markeras när någon del av den ligger inom markeringsområdet. |

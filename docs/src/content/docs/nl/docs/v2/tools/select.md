---
title: Selecteren
---

Kies met Selecteren een of meer elementen. Verplaats ze, pas hun grootte aan of open het [contextmenu](../../context_menu). Sleep in de modus **Rechthoek** om een rechthoekig gebied te selecteren of teken met **Lasso** om onregelmatige vormen heen.

Open de eigenschappen van een geselecteerd element om bijvoorbeeld de positie of draaihoek te wijzigen. Het contextmenu biedt acties voor het klembord, de volgorde, lagen, verzamelingen en export. Houd een lege plek op het canvas ingedrukt om de inhoud van het klembord daar te plakken.

## Configuratie

| Eigenschap            |    Standaard    | Beschrijving                                                                                                       |
| --------------------- | :-------------: | ------------------------------------------------------------------------------------------------------------------ |
| Modus                 |    Rechthoek    | Selectiemodus. Kies Rechthoek of Lasso                                                             |
| Aanraakdetectie       | Ergens aanraken | [Selectiestand voor vormen](#hit-mode)                                                                             |
| Proportioneel formaat |        —        | Klap dit gedeelte uit om te kiezen welke onderdelen van geselecteerde elementen evenredig schalen. |

**Evenredig schalen** bevat twee onafhankelijke opties:

| Optie                             | Standaard | Beschrijving                                                                                                                                                                      |
| --------------------------------- | :-------: | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Hoogte-breedteverhouding behouden |    Uit    | Behoud de verhoudingen van geselecteerde elementen tijdens het schalen. Als dit uitstaat, houd je Shift ingedrukt om de verhoudingen te behouden. |
| Lijndiktes meeschalen             |    Uit    | Schaal de lijndikte evenredig met de elementen.                                                                                                                   |

Het slot op het selectiekader beperkt alleen de verplaatsing. Het heeft geen invloed op het behouden van verhoudingen.

### Aanraakdetectie {#hit-mode}

Bepaalt welk deel van een element je moet aanraken om het te selecteren.

Randen aanraken en Ergens aanraken gelden alleen voor [vormen](../shape) en [veelhoeken](../polygon).

|                                 Modus | Beschrijving                                                                                    |
| ------------------------------------: | :---------------------------------------------------------------------------------------------- |
|                    Volledige selectie | Het element moet volledig binnen de selectie vallen.                            |
| Selecteer bij het aanraken van randen | De vorm wordt geselecteerd zodra het selectiegebied een rand raakt.             |
|         Selecteer bij aanraken overal | De vorm wordt geselecteerd zodra een deel ervan binnen het selectiegebied valt. |

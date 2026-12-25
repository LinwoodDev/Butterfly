---
title: Område
---

Med områdesverktyget kan du skapa, redigera och ta bort områden.

En översikt över hur områden fungerar finns under [Områden](../../areas).

## Åtgärder

|           Mus          |    Pekskärm   |         Åtgärd        |
| :--------------------: | :-----------: | :-------------------: |
|  Vänsterklicka och dra | Tryck och dra | Skapa ett nytt område |
| Klicka med mittknappen |  Två fingrar  |     Flytta ritytan    |
|       Högerklicka      |   Långtryck   |    Redigera område    |

## Inställningar {#configuration}

|         Egenskap |   Standard  | Beskrivning                                                                                                                                                                                                                                                                                                                                                                                                     |
| ---------------: | :---------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Fråga efter namn |    false    | Om du ska få ange ett namn innan området skapas.                                                                                                                                                                                                                                                                                                                                                |
|             Färg | Ej inställd | Valfri färg för att visa området.                                                                                                                                                                                                                                                                                                                                                               |
|           Förval |    inget    | Förval för storlek och bildförhållande bland områdets storleksinställningar.                                                                                                                                                                                                                                                                                                                    |
|            Bredd |     `0`     | Fast bredd för nya områden. Inställningen ignoreras om värdet är `0`.                                                                                                                                                                                                                                                                                                           |
|             Höjd |     `0`     | Fast höjd för nya områden. Inställningen ignoreras om värdet är `0`.                                                                                                                                                                                                                                                                                                            |
|  Bildförhållande |     `0`     | Fast bildförhållande för nya områden. Välj ett förval i knappraden eller ange ett eget värde i inmatningsfältet. Bildförhållandet är bredden delad med höjden. Värden under `1` ger områden som är högre än de är breda och värden över `1` ger områden som är bredare än de är höga. Inställningen ignoreras om värdet är `0`. |

Det finns tre förinställningar för bildförhållande:

- Kvadrat (1:1)
- Stående sida (1/sqrt(2)) – Standardförhållandet för en stående A4-sida.
- Liggande sida (sqrt(2)) – Standardförhållandet för en liggande A4-sida.

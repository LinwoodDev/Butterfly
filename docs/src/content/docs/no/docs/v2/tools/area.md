---
title: Område
---

Med områdeverktøyet kan du opprette, redigere og slette områder.

Se [Områder](../../areas) for å lære hvordan områder fungerer.

## Handlinger

|             Mus            |   Berøring   |        Handling        |
| :------------------------: | :----------: | :--------------------: |
|     Venstreklikk og dra    | Trykk og dra | Opprett et nytt område |
| Klikk med midtre museknapp |   To fingre  |     Flytt lerretet     |
|         Høyreklikk         |  Langt trykk |     Rediger område     |

## Innstillinger {#configuration}

|              Egenskap |   Standard  | Beskrivelse                                                                                                                                                                                                                                                                                                                                                                                 |
| --------------------: | :---------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|          Spør om navn |    false    | Om du blir bedt om et navn før området opprettes.                                                                                                                                                                                                                                                                                                                           |
|                 Farge | Ikke angitt | Valgfri farge som området vises med.                                                                                                                                                                                                                                                                                                                                        |
| Forhåndsinnstillinger |    ingen    | Forhåndsvalg for størrelse og størrelsesforhold i innstillingene for områdestørrelse.                                                                                                                                                                                                                                                                                       |
|                Bredde |     `0`     | Fast bredde for nye områder. Hvis verdien er `0`, ignoreres innstillingen.                                                                                                                                                                                                                                                                                  |
|                 Høyde |     `0`     | Fast høyde for nye områder. Hvis verdien er `0`, ignoreres innstillingen.                                                                                                                                                                                                                                                                                   |
|     Størrelsesforhold |     `0`     | Fast størrelsesforhold for nye områder. Velg en forhåndsinnstilling blant alternativene eller skriv inn en egen verdi i feltet. Størrelsesforholdet er bredden delt på høyden. Verdier under `1` gir stående format, og verdier over `1` gir liggende format. Hvis verdien er `0`, ignoreres innstillingen. |

Det finnes tre forhåndsinnstillinger for størrelsesforhold:

- Kvadrat (1:1)
- Stående side (1/sqrt(2)) – standardforholdet for et stående A4-ark.
- Liggende side (sqrt(2)) – standardforholdet for et liggende A4-ark.

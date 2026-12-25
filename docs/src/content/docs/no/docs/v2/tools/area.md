---
title: Område
---

Med områdeverktøyet kan du opprette, redigere og slette områder.

Se [Områder](../../areas) for å lære hvordan områder fungerer.

## Handlinger

| Mus                                        | Berøring             | Handling                                 |
| :----------------------------------------- | :------------------- | :--------------------------------------- |
| Dra fra et tomt sted                       | Dra fra et tomt sted | Opprett et nytt område                   |
| Dra inne i et område                       | Dra inne i et område | Flytt området og innholdet               |
| Klikk på et område                         | Trykk på et område   | Vis størrelseshåndtak                    |
| Dra i et håndtak                           | Dra i et håndtak     | Endre størrelsen på området              |
| Hold den midterste museknappen nede og dra | To fingre            | Flytt lerretet                           |
| **Ctrl** + dra                             | Trykk, hold og dra   | Opprett et område inne i et annet område |
| Høyreklikk                                 | Trykk, hold og slipp | Rediger området                          |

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

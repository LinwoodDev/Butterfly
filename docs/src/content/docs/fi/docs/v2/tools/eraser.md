---
title: Pyyhekumi
---

Tällä työkalulla voit pyyhkiä paperilla olevia elementtejä.

## Asetukset

|              Ominaisuus |            Oletus           | Kuvaus                                                                                                                                                                          |
| ----------------------: | :-------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|                    Tila |            Viiva            | `Viiva` poistaa viivoista kosketetut osat ja säilyttää muut osat. `Polku` poistaa kosketetun polun tai elementin kokonaan.                      |
|           Viivan leveys |              5              | Viivan leveys                                                                                                                                                                   |
|            Pyyhi muodot | Kosketa mitä tahansa kohtaa | [Muotojen pyyhkimistila](#erase-shapes-mode)                                                                                                                                    |
| Poista kaikki elementit |            false            | Sallii kaikkien elementtien (esimerkiksi kuvien ja viivakoodien) pyyhkimisen lukuun ottamatta kohdassa Pyyhi muodot käsiteltyjä elementtejä. |

### Muotojen pyyhintätila {#erase-shapes-mode}

Määrittää, mitä [muodon](../shape) tai [monikulmion](../polygon) osaa on kosketettava, jotta se
pyyhkiytyy.

|                                    Tila | Kuvaus                                                                                |
| --------------------------------------: | :------------------------------------------------------------------------------------ |
|                      Älä poista muotoja | Pyyhekumi ei vaikuta muotoihin.                                       |
|              Pyyhi, kun kosketat reunaa | Muoto pyyhkiytyy, kun pyyhekumi koskettaa mitä tahansa reunaa.        |
| Pyyhi, kun kosketat mitä tahansa kohtaa | Muoto pyyhkiytyy, kun pyyhekumia käytetään missä tahansa sen sisällä. |

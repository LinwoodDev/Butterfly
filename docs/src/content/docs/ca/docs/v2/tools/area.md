---
title: Eina «Àrea»
---

L’eina Àrea et permet crear, editar i suprimir àrees.

Per saber com funcionen les àrees, consulta [Àrees](../../areas).

## Accions

|             Ratolí            |       Tacte      |     Acció     |
| :---------------------------: | :--------------: | :-----------: |
| Clic esquerre i arrossegament | Toca i arrossega | Crea una àrea |
|          Clic central         |     Dos dits     |  Mou el llenç |
|           Clic dret           |     Toc llarg    |  Edita l’àrea |

## Configuració {#configuration}

|          Propietat |  Per defecte | Descripció                                                                                                                                                                                                                                                                                                                                                                                                                          |
| -----------------: | :----------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|         Demana nom |     false    | Indica si es demana un nom abans de crear l’àrea.                                                                                                                                                                                                                                                                                                                                                                   |
|              Color | No establert | Color opcional amb què es mostra l’àrea.                                                                                                                                                                                                                                                                                                                                                                            |
| Valors predefinits |      cap     | Mides i proporcions predefinides als controls de mida de l’àrea.                                                                                                                                                                                                                                                                                                                                                    |
|            Amplada |      `0`     | L’amplada fixa de les àrees noves. Si el valor és `0`, s’ignora aquest ajust.                                                                                                                                                                                                                                                                                                                       |
|             Alçada |      `0`     | L’alçada fixa de les àrees noves. Si el valor és `0`, s’ignora aquest ajust.                                                                                                                                                                                                                                                                                                                        |
|  Relació d'aspecte |      `0`     | La proporció fixa de les àrees noves. Tria un valor predefinit al control segmentat o introdueix un valor personalitzat al camp. La proporció es calcula dividint l’amplada per l’alçada. Amb valors inferiors a `1`, l’àrea és més alta que ampla i, amb valors superiors a `1`, és més ampla que alta. Si el valor és `0`, s’ignora aquest ajust. |

Hi ha tres proporcions predefinides:

- Quadrat (1:1)
- Pàgina vertical (1/sqrt(2)) - Proporció predeterminada d’una pàgina A4 en vertical.
- Pàgina horitzontal (sqrt(2)) - Proporció predeterminada d’una pàgina A4 en horitzontal.

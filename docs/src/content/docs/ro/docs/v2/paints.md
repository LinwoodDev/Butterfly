---
title: Contururi și umpleri
---

Stilul de colorare stabilește aspectul unui contur sau al unei umpluturi. Uneltele [Stilou](../tools/pen/), [Formă](../tools/shape/) și [Poligon](../tools/polygon/) oferă setări de colorare pentru contur și, după caz, pentru umplutură. Deschide proprietățile uneltei și alege Culoare uniformă, Gradient, Imagine sau SVG din selectorul stilului de colorare.

## Culoare solidă {#solid-color}

Folosește o singură culoare pentru întregul contur sau pentru întreaga umplutură. Alege-o cu [selectorul de culori](../colors/). Uneltele care pot închide o zonă folosesc inițial o umplutură de culoare uniformă transparentă.

| Proprietate | Implicit                                             | Descriere                                                                                                  |
| ----------- | ---------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| Culoare     | Negru pentru contururi, transparent pentru umpluturi | Culoarea regiunii colorate.                                                                |
| Alfa        | 255 pentru contururi, 0 pentru umpluturi             | Opacitatea, de la transparent (`0`) la opac (`255`). |
| Estompare   | 0                                                    | Estompează marginea regiunii colorate.                                                     |

## Gradient

Creează o tranziție între punctele de culoare pe o axă liniară sau radială. Când treci de la un stil existent la un gradient, primul punct preia culoarea și valoarea alfa curente. Glisorul general **Alfa** schimbă valoarea alfa a tuturor punctelor. Poți edita și fiecare punct separat.

| Proprietate       | Implicit                                                                  | Descriere                                                                                                                            |
| ----------------- | ------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Puncte de culoare | Negru la `0`, alb la `1`                                                  | Fiecare punct are un decalaj, o culoare și o valoare alfa. Decalajul stabilește unde apare culoarea. |
| Alfa              | 255 pentru un contur opac nou, 0 la conversia unei umpluturi transparente | Modifică opacitatea tuturor punctelor, de la `0` la `255`.                                                           |
| Estompare         | `0`                                                                       | Estompează marginea colorată.                                                                                        |

### Gradient liniar

Pozițiile inițială și finală definesc axa gradientului. Coordonatele sunt relative la elementul colorat. `(0, 0)` este colțul din stânga sus, iar `(1, 1)` cel din dreapta jos.

| Proprietate | Implicit | Descriere                                    |
| ----------- | -------- | -------------------------------------------- |
| Pornire     | `(0, 0)` | Începutul axei gradientului. |
| Sfârșit     | `(1, 0)` | Sfârșitul axei gradientului. |

### Gradient radial

Un gradient radial se extinde de la un punct interior spre un cerc exterior. Pozițiile sunt relative la elementul colorat, iar razele la jumătate din diagonala dreptunghiului care îl delimitează.

| Proprietate | Implicit                         | Descriere                                                                                    |
| ----------- | -------------------------------- | -------------------------------------------------------------------------------------------- |
| Centru      | `(0.5, 0.5)`                     | Centrul cercului exterior, în raport cu limitele elementului.                |
| Rază        | `0.5`                            | Raza cercului exterior.                                                      |
| Punct focal | Dezactivat, se folosește centrul | Activează opțiunea pentru a îndepărta punctul interior de pornire de centru. |
| Rază focală | `0`                              | Raza cercului interior când punctul focal este activat.                      |

## Colorare cu o imagine sau un SVG

Folosește ca sursă de colorare o imagine raster sau un fișier SVG importat. Selectează **Imagine** sau **SVG**, apoi folosește **Importă** din comenzile de colorare pentru a alege un fișier. Sursa se stochează împreună cu documentul.

| Proprietate | Implicit | Descriere                                                                                               |
| ----------- | -------- | ------------------------------------------------------------------------------------------------------- |
| Sursa       | Niciunul | Imaginea sau fișierul SVG de folosit în regiunea colorată.                              |
| Nuanță      | Alb      | Filtru de culoare. Albul la opacitate maximă păstrează culorile sursei. |
| Alfa        | 255      | Opacitatea sursei nuanțate, de la `0` la `255`.                                         |
| Scară       | `0.25`   | Dimensiunea modelului sursă în regiunea colorată.                                       |
| Estompare   | `0`      | Estompează marginea colorată.                                                           |

Pentru a plasa o imagine sau un SVG ca element separat pe pânză, consultă [Importul](../importing/). Pentru a acoperi o zonă dreptunghiulară cu un model de linii sau puncte, folosește [unealta Textură](../tools/texture/). Modelele pentru întreaga pagină se configurează în [Fundal](../background/).

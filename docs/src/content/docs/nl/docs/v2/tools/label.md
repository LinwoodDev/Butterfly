---
title: Label
---

Voeg tekst, Markdown of wiskundige formules toe aan het oneindige canvas.

## Modi

Het labelgereedschap heeft verschillende modi:

|    Modus | Beschrijving                                           |
| -------: | :----------------------------------------------------- |
|    Tekst | Voegt labels met opgemaakte tekst toe. |
| Markdown | Voegt opgemaakte Markdown-labels toe.  |

## Snelkoppelingen

Gebruik `Ctrl+B` voor vet, `Ctrl+I` voor cursief en `Ctrl+Shift+X` voor doorhalen.
Gebruik in de tekstmodus `Ctrl+U` om te onderstrepen. Zie [Sneltoetsen voor labels](../../shortcuts/#editing-a-label) voor uitlijning, Markdown en het wijzigen van sneltoetsen.

## Wiskunde

Met het tekstlabelgereedschap kun je wiskundige formules typen in plaats van tekenen.

Het tekstlabelgereedschap ondersteunt **LaTeX** voor wiskundige formules.

## Wat is LaTeX?

LaTeX is een veelzijdige opmaaktaal. Hiermee kun je in Butterfly wiskundige formules **schrijven**.

### Waarom vergelijkingen typen als ik ze kan tekenen?

Je kiest zelf, maar soms is een netjes opgemaakte formule duidelijker dan een handgeschreven formule.

## Hoe pas ik LaTeX toe?

Selecteer je tekst en klik op het wiskundesymbool op de werkbalk om LaTeX toe te passen.

Dit werkt alleen met geldige LaTeX-syntaxis.

## LaTeX-syntaxis

Leer eerst de syntaxis van LaTeX kennen.

Elke LaTeX-opdracht begint met een backslash (`\`) die de opdracht aangeeft.

De opdracht `\int_{7}^{6}` toont bijvoorbeeld het integraalteken:

$$
\int_{7}^{6}
$$

### Handige opdrachten

| Opdracht                                    | Beschrijving                                                                                              | Voorbeeld                                                           | Voorbeeldopdracht                         |
| ------------------------------------------- | --------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Vierkantswortel of n-de wortel                                                                            | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Breuk met teller en noemer                                                                                | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Plaatst `a` boven `b`                                                                                     | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` en `\right<delimiter>` | Schaalbare scheidingstekens. Gebruik `\left` altijd samen met `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Somteken met grenzen                                                                                      | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Verticale streep als relatie, zoals ‘deelt’ of een voorwaarde                                             | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Productteken met grenzen                                                                                  | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integraal met grenzen                                                                                     | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` en `\rangle`                    | Punthaken voor inproducten of tupels                                                                      | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` en `\notin`                         | Wel of geen element van een verzameling                                                                   | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` en `\exists`                    | Universele of existentiële kwantoren                                                                      | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Pijl naar rechts voor functies of limieten                                                                | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configuratie

|                 Eigenschap | Standaard | Beschrijving                                                           |
| -------------------------: | :-------: | :--------------------------------------------------------------------- |
|                      Modus |   Tekst   | De labelmodus. Kies Tekst of Markdown. |
|                  Voorgrond |   Zwart   | De tekstkleur.                                         |
|                       Alfa |    255    | Dekking van de voorgrondkleur.                         |
|                     Schaal |     2     | De schaal van het label.                               |
| Afhankelijk van zoomniveau |   false   | Past de labelgrootte aan het zoomniveau aan.           |
|                  Stijlblad |    geen   | Het stijlblad van het label.                           |

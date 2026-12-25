---
title: Etikett
---

Legg til tekst, Markdown eller matematiske formler på det uendelige lerretet.

## Moduser

Etikettverktøyet har flere moduser.

|    Modus | Beskrivelse                                               |
| -------: | :-------------------------------------------------------- |
|    Tekst | Legger til etiketter med rik tekst.       |
| Markdown | Legger til formaterte Markdown-etiketter. |

## Snarveier

Bruk `Ctrl+B` for fet skrift, `Ctrl+I` for kursiv og `Ctrl+Shift+X` for gjennomstreking.
I tekstmodus kan du understreke med `Ctrl+U`. Se [hurtigtaster for etiketter](../../shortcuts/#editing-a-label) for justering, Markdown og endring av tastetilordninger.

## Matematikk

Med tekstetikettverktøyet kan du skrive matematiske formler i stedet for å tegne dem.

Verktøyet støtter **LaTeX** for matematiske formler.

## Hva er LaTeX?

LaTeX er et markeringsspråk med mange funksjoner. Du kan bruke det til å **skrive** matematiske formler i Butterfly.

### Hvorfor skrive ligninger når jeg kan tegne dem?

Du velger selv, men noen ganger er et pent formatert matematisk uttrykk lettere å lese enn håndskrift.

## Hvordan bruker jeg LaTeX?

Merk teksten du har skrevet, og trykk på matematikksymbolet på verktøylinjen for å bruke LaTeX.

Teksten må følge LaTeX-syntaksen for at dette skal fungere.

## LaTeX-syntaks

Før du begynner å bruke LaTeX, må du kjenne syntaksen.

Alle LaTeX-kommandoer starter med en omvendt skråstrek (`\`).

Kommandoen `\int_{7}^{6}` viser for eksempel et integraltegn.

$$
\int_{7}^{6}
$$

### Nyttige kommandoer

| Kommando                                    | Beskrivelse                                                                                                          | Eksempel                                                            | Eksempel på kommando                      |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Kvadratrot eller n-te rot                                                                                            | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Brøk med teller og nevner                                                                                            | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Plasserer `a` over `b`                                                                                               | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` og `\right<delimiter>` | Skilletegn som tilpasser seg innholdet. Hver `\left` må ha en tilhørende `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Summasjonstegn med grenser                                                                                           | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Loddrett strek for relasjoner som «deler» eller for vilkår                                                           | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Produkttegn med grenser                                                                                              | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integral med grenser                                                                                                 | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` og `\rangle`                    | Vinkelparenteser for indreprodukter eller tupler                                                                     | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` og `\notin`                         | Tilhørighet eller manglende tilhørighet til en mengde                                                                | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` og `\exists`                    | Allkvantor eller eksistenskvantor                                                                                    | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Pil mot høyre for funksjoner eller grenseverdier                                                                     | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Konfigurasjon

|             Egenskap | Standard | Beskrivelse                                                                           |
| -------------------: | :------: | :------------------------------------------------------------------------------------ |
|                Modus |   Tekst  | Modusen til etiketten. Velg mellom Tekst og Markdown. |
|             Forgrunn |   Svart  | Fargen på teksten.                                                    |
|                 Alfa |    255   | Hvor ugjennomsiktig forgrunnsfargen er.                               |
|                Skala |     2    | Målestokken til etiketten.                                            |
| Avhengig av zoomnivå |   false  | Endrer etikettstørrelsen etter zoomnivået.                            |
|              Stilark |   Ingen  | Stilarket som brukes på etiketten.                                    |

---
title: Etiket
---

Føj tekst, Markdown eller matematiske formler til det uendelige lærred med dette værktøj.

## Tilstande

Etiketværktøjet har flere tilstande:

| Tilstand | Beskrivelse                                              |
| -------: | :------------------------------------------------------- |
|    Tekst | Tilføjer etiketter med formateret tekst. |
| Markdown | Tilføjer formaterede Markdown-etiketter. |

## Genveje

Brug `Ctrl+B` til fed, `Ctrl+I` til kursiv og `Ctrl+Shift+X` til gennemstregning.
I teksttilstand bruges `Ctrl+U` til understregning. Se [etiketgenveje](../../shortcuts/#editing-a-label) for justering, Markdown og ændring af tastetildelinger.

## Matematik

Med tekstetiketter kan du skrive matematiske formler i stedet for at tegne dem.

Tekstetiketter understøtter **LaTeX** til matematiske formler.

## Hvad er LaTeX?

LaTeX er et opmærkningssprog med mange funktioner. Du kan bruge det til at **skrive** matematiske formler i Butterfly.

### Hvorfor skrive formler, når jeg kan tegne dem?

Du bestemmer selv, men et velopsat matematisk udtryk kan være lettere at læse end håndskrift.

## Hvordan bruger jeg LaTeX?

Markér teksten, og tryk på matematiksymbolet på værktøjslinjen for at anvende LaTeX.

Teksten skal følge LaTeX-syntaksen.

## LaTeX-syntaks

Lær først syntaksen for LaTeX.

En omvendt skråstreg (`\`) foran hver LaTeX-kommando markerer, at det er en kommando.

Kommandoen `\int_{7}^{6}` viser f.eks. integraltegnet:

$$
\int_{7}^{6}
$$

### Nyttige kommandoer

| Kommando                                    | Varebeskrivelse                                                                                         | Eksempel                                                            | Eksempel på kommando                      |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Kvadratrod eller n-te rod                                                                               | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Brøk med tæller og nævner                                                                               | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Placerer `a` over `b`                                                                                   | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` og `\right<delimiter>` | Skalerbare afgrænsningstegn. `\left` skal bruges sammen med `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Sumtegn med grænser                                                                                     | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Lodret streg for delelighed eller betingelser                                                           | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Produkttegn med grænser                                                                                 | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integral med grænser                                                                                    | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` og `\rangle`                    | Vinkelparenteser til indre produkter eller tupler                                                       | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` og `\notin`                         | Tilhører eller tilhører ikke en mængde                                                                  | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` og `\exists`                    | Al- eller eksistenskvantorer                                                                            | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Højrepil til funktioner eller grænseværdier                                                             | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Konfiguration

|      Egenskab | Standard | Varebeskrivelse                                                                     |
| ------------: | :------: | :---------------------------------------------------------------------------------- |
|      Tilstand |   Tekst  | Etikettens tilstand. Vælg mellem Tekst og Markdown. |
|      Forgrund |   Sort   | Tekstens farve.                                                     |
|          Alfa |    255   | Forgrundsfarvens opacitet.                                          |
|        Skaler |     2    | Etikettens skala.                                                   |
| Zoom afhængig |   false  | Tilpasser etikettens størrelse til zoomniveauet.                    |
|  Typografiark |   Ingen  | Det typografiark, etiketten bruger.                                 |

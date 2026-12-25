---
title: Etikett
---

Med det här verktyget kan du lägga till text, Markdown eller matematiska formler på den oändliga ritytan.

## Lägen

Etikettverktyget har flera lägen:

|     Läge | Beskrivning                                                 |
| -------: | :---------------------------------------------------------- |
|     Text | Lägger till etiketter med formaterad text.  |
| Markdown | Lägger till formaterade Markdown-etiketter. |

## Genvägar

Använd `Ctrl+B` för fetstil, `Ctrl+I` för kursiv stil och `Ctrl+Shift+X` för genomstrykning.
I textläge använder du `Ctrl+U` för understrykning. Se [kortkommandon för etiketter](../../shortcuts/#editing-a-label)
för justering, Markdown och hur du ändrar tangentkopplingarna.

## Matematik

Med textetikettverktyget kan du skriva matematiska formler i stället för att rita dem.

Textetikettverktyget stöder **LaTeX** för matematiska formler.

## Vad är LaTeX?

LaTeX är ett märkspråk med många funktioner. Du kan använda det för att **skriva** matematiska formler i Butterfly.

### Varför skriva ekvationer när jag kan rita dem?

Du väljer själv, men ibland passar ett tydligt formaterat matematiskt uttryck bättre än ett handskrivet.

## Hur använder jag LaTeX?

Om du vill använda LaTeX på texten du har skrivit markerar du den och trycker på matematiksymbolen i verktygsfältet.

Texten måste följa LaTeX-syntaxen för att det ska fungera.

## LaTeX-syntax

För att komma igång med LaTeX behöver du känna till syntaxen.

Varje LaTeX-kommando måste börja med ett omvänt snedstreck (`\`) som visar att det är ett kommando.

Ett exempel är kommandot `\int_{7}^{6}` som visar integraltecknet:

$$
\int_{7}^{6}
$$

### Användbara kommandon

| Kommando                                     | Beskrivning                                                                                                    | Exempel                                                             | Exempelkommando                           |
| -------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                             | Kvadratrotstecken eller n:te roten                                                             | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                           | Bråk med täljare och nämnare                                                                                   | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                           | Placerar något (`a`) ovanför något annat (`b`)                           | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` och `\right<delimiter>` | Avgränsare som anpassar sig efter innehållets storlek. `\left` måste kombineras med `\right` | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                      | Summatecken med gränser                                                                                        | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                      | Lodrätt streck som relation, till exempel för ”delar” eller ett villkor                                        | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                     | Produkttecken med gränser                                                                                      | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                              | Integral med gränser                                                                                           | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` och `\rangle`                    | Vinkelparenteser för skalärprodukter eller tupler                                                              | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` och `\notin`                         | Tillhör eller tillhör inte en mängd                                                                            | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` och `\exists`                    | All- eller existenskvantifikatorer                                                                             | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                       | Högerpil för funktioner eller gränsvärden                                                                      | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Konfiguration

|     Egenskap | Standard | Beskrivning                                                                               |
| -----------: | :------: | :---------------------------------------------------------------------------------------- |
|         Läge |   Text   | Etikettens läge. Tillgängliga lägen är Text och Markdown. |
|     Förgrund |   Svart  | Textens färg.                                                             |
|         Alfa |    255   | Förgrundsfärgens opacitet.                                                |
|        Skala |     2    | Etikettens skala.                                                         |
| Zoomberoende |   false  | Ändrar etikettens storlek efter zoomnivån.                                |
|     Stilmall |   Ingen  | Stilmallen som används för etiketten.                                     |

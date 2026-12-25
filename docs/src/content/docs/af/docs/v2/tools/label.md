---
title: Etiket
---

Met hierdie gereedskap kan jy teks, Markdown of wiskundige formules by die oneindige doek voeg.

## Modusse

Daar is verskillende modusse vir die etiketgereedskap:

|    Modus | Beskrywing                                               |
| -------: | :------------------------------------------------------- |
|     Teks | Voeg rykteksetikette by.                 |
| Markdown | Voeg geformateerde Markdown-etikette by. |

## Kortpaaie

Gebruik `Ctrl+B` vir vetdruk, `Ctrl+I` vir kursief en `Ctrl+Shift+X` om teks deur te streep.
Gebruik `Ctrl+U` in teksmodus om teks te onderstreep. Sien die [etiketkortpaaie](../../shortcuts/#editing-a-label)
vir belyning, Markdown en hoe om die toewysings te verander.

## Wiskunde

Met die teksetiketgereedskap kan jy wiskundige formules tik in plaas daarvan om dit te teken.

Die teksetiketgereedskap ondersteun **LaTeX** vir wiskundige formules.

## Wat is LaTeX?

LaTeX is ’n opmaaktaal met baie funksies. Jy kan dit gebruik om wiskundige formules in Butterfly te **skryf**.

### Waarom formules tik as ek dit kan teken?

Jy kan self kies, maar soms is ’n netjies geformateerde wiskundige uitdrukking verkieslik bo handskrif.

## Hoe pas ek LaTeX toe?

Om LaTeX op jou teks toe te pas, kies die teks en druk dan die wiskundesimbool op die nutsbalk.

Dit werk slegs as jy die LaTeX-sintaksis volg.

## LaTeX-sintaksis

Om met LaTeX te begin, moet jy die sintaksis ken.

’n Terugskuinsstreep (`\`) moet voor elke LaTeX-opdrag staan om dit as ’n opdrag te merk.

Die opdrag `\int_{7}^{6}` wys byvoorbeeld die integraalteken:

$$
\int_{7}^{6}
$$

### Nuttige opdragte

| Opdrag                                      | Beskrywing                                                                                               | Voorbeeld                                                           | Voorbeeldopdrag                           |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Vierkantswortelteken of n-de wortel                                                                      | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Breuk met ’n teller en noemer                                                                            | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Plaas iets (`a`) bo iets anders (`b`)                              | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` en `\right<delimiter>` | Skeidingstekens wat by die grootte aanpas. `\left` moet saam met `\right` gebruik word | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Somteken met grense                                                                                      | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Vertikale streep as verwantskapsteken, byvoorbeeld “deel” of ’n voorwaarde                               | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Produkteken met grense                                                                                   | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integraal met grense                                                                                     | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` en `\rangle`                    | Hoekhakies vir inprodukte of tupels                                                                      | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` en `\notin`                         | Element of nie ’n element van ’n versameling nie                                                         | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` en `\exists`                    | Universele of eksistensiële kwantore                                                                     | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Regspyl vir funksies of limiete                                                                          | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Instellings

|       Eienskap | Verstek | Beskrywing                                                                                   |
| -------------: | :-----: | :------------------------------------------------------------------------------------------- |
|          Modus |   Teks  | Die etiketmodus. Die beskikbare modusse is Teks en Markdown. |
|      Voorgrond |  Swart  | Die tekskleur.                                                               |
|           Alfa |   255   | Ondeursigtigheid van die voorgrondkleur.                                     |
|          Skaal |    2    | Die skaal van die etiket.                                                    |
| Zoem-afhanklik |  false  | Pas die etiket se grootte by die zoemvlak aan.                               |
|       Stylblad |   Geen  | Die stylblad wat vir die etiket gebruik word.                                |

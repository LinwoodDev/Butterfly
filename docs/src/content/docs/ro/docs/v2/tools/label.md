---
title: Etichetă
---

Adăugați text, Markdown sau formule matematice pe planșa infinită.

## Moduri

Instrumentul Etichetă are mai multe moduri de lucru.

|      Mod | Descriere                                              |
| -------: | :----------------------------------------------------- |
|     Text | Adaugă etichete cu text îmbogățit.     |
| Markdown | Adaugă etichete formatate în Markdown. |

## Scurtături

Folosiți `Ctrl+B` pentru aldine, `Ctrl+I` pentru cursive și `Ctrl+Shift+X` pentru text tăiat.
În modul Text, folosiți `Ctrl+U` pentru subliniere. Consultați [scurtăturile pentru etichete](../../shortcuts/#editing-a-label) pentru aliniere, Markdown și modificarea combinațiilor de taste.

## Matematică

Instrumentul pentru etichete text vă permite să scrieți formule matematice în loc să le desenați.

Instrumentul pentru etichete text acceptă **LaTeX** pentru formule matematice.

## Ce este LaTeX?

LaTeX este un limbaj de marcare cu numeroase funcții. Îl puteți folosi pentru a **scrie** formule matematice în Butterfly.

### De ce să tastez ecuații dacă le pot desena?

Alegerea vă aparține, dar uneori o expresie matematică bine formatată este mai ușor de citit decât una scrisă de mână.

## Cum aplic LaTeX?

Pentru a aplica LaTeX, selectați textul scris și apăsați simbolul matematic din bara de instrumente.

Pentru ca acest lucru să funcționeze, textul trebuie să respecte sintaxa LaTeX.

## Sintaxa LaTeX

Pentru a începe să folosiți LaTeX, trebuie să îi cunoașteți sintaxa.

Fiecare comandă LaTeX începe cu o bară oblică inversă (`\`).

De exemplu, comanda `\int_{7}^{6}` afișează semnul integralei.

$$
\int_{7}^{6}
$$

### Comenzi utile

| Comandă                                     | Descriere                                                                                                                                     | Exemplu                                                             | Exemplu de comandă                        |
| ------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Rădăcină pătrată sau de ordinul n                                                                                                             | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Fracție cu numărător și numitor                                                                                                               | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Așază `a` deasupra lui `b`                                                                                                                    | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` și `\right<delimiter>` | Delimitatori care se adaptează la dimensiunea conținutului. Fiecare `\left` trebuie asociat cu un `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Semnul sumei cu limite                                                                                                                        | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Bară verticală pentru relații precum „divide” sau pentru condiții                                                                             | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Semnul produsului cu limite                                                                                                                   | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integrală cu limite                                                                                                                           | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` și `\rangle`                    | Paranteze unghiulare pentru produse scalare sau tupluri                                                                                       | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` și `\notin`                         | Apartenență sau neapartenență la o mulțime                                                                                                    | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` și `\exists`                    | Cuantificator universal sau existențial                                                                                                       | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Săgeată spre dreapta pentru funcții sau limite                                                                                                | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configurare

|     Proprietate | Implicit | Descriere                                                                             |
| --------------: | :------: | :------------------------------------------------------------------------------------ |
|             Mod |   Text   | Modul etichetei. Puteți alege între Text și Markdown. |
|       prim-plan |   Negru  | Culoarea textului.                                                    |
|            Alfa |    255   | Opacitatea culorii de prim-plan.                                      |
|           Scară |     2    | Scara etichetei.                                                      |
| Depinde de zoom |   false  | Modifică dimensiunea etichetei în funcție de nivelul de zoom.         |
|   Foaie de stil | Niciunul | Foaia de stil aplicată etichetei.                                     |

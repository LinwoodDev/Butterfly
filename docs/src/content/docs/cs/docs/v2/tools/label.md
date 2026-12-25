---
title: Nástroj «Štítek»
---

Nástroj vloží na nekonečné plátno text, Markdown nebo matematické vzorce.

## Režimy

Nástroj Štítek nabízí několik režimů:

|    Režim | Popis                                                   |
| -------: | :------------------------------------------------------ |
|     Text | Přidává štítky s formátovaným textem.   |
| Markdown | Přidává formátované štítky v Markdownu. |

## Zkratky

Použijte `Ctrl+B` pro tučné písmo, `Ctrl+I` pro kurzívu a `Ctrl+Shift+X` pro přeškrtnutí.
V režimu Text podtrhnete text zkratkou `Ctrl+U`. Zarovnání, Markdown a změnu přiřazení popisují [zkratky štítků](../../shortcuts/#editing-a-label).

## Matematika

Nástrojem pro textové štítky můžete vzorce místo kreslení psát.

Textové štítky podporují zápis vzorců v **LaTeXu**.

## Co je LaTeX?

LaTeX je značkovací jazyk s mnoha funkcemi. V Butterfly s ním můžete **psát** matematické vzorce.

### Proč rovnice psát, když je můžu nakreslit?

Volba je na vás, ale správně vysázený výraz bývá někdy čitelnější než ruční zápis.

## Jak použít LaTeX?

Chcete-li použít LaTeX, označte napsaný text a stiskněte matematický symbol na liště.

Zápis musí dodržovat syntaxi LaTeXu.

## Syntaxe LaTeXu

Nejdřív se seznamte se syntaxí LaTeXu.

Každý příkaz LaTeXu začíná zpětným lomítkem (`\`), které ho označuje jako příkaz.

Například příkaz `\int_{7}^{6}` zobrazí symbol integrálu:

$$
\int_{7}^{6}
$$

### Užitečné příkazy

| Příkaz                                     | Popis                                                                                                  | Příklad                                                             | Příklad příkazu                           |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Druhá nebo n-tá odmocnina                                                                              | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Zlomek s čitatelem a jmenovatelem                                                                      | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Umístí `a` nad `b`                                                                                     | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` a `\right<delimiter>` | Oddělovače s proměnnou velikostí. Ke každému `\left` patří `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Znak sumy s mezemi                                                                                     | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Svislá čára jako znak dělitelnosti nebo podmínky                                                       | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Znak součinu s mezemi                                                                                  | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Integrál s mezemi                                                                                      | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` a `\rangle`                    | Lomené závorky pro skalární součiny nebo n-tice                                                        | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` a `\notin`                         | Příslušnost či nepříslušnost k množině                                                                 | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` a `\exists`                    | Obecný nebo existenční kvantifikátor                                                                   | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Šipka doprava pro funkce nebo limity                                                                   | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Konfigurace

|            Majetek | Výchozí | Popis                                                                               |
| -----------------: | :-----: | :---------------------------------------------------------------------------------- |
|              Režim |   Text  | Režim štítku. Dostupné režimy jsou Text a Markdown. |
|            Popředí |  Černý  | Barva textu.                                                        |
|               Alfa |   255   | Krytí barvy popředí.                                                |
|            Měřítko |    2    | Měřítko štítku.                                                     |
| Přiblížení závislé |  false  | Přizpůsobí velikost štítku přiblížení.                              |
|      Šablona stylů |   Nic   | Šablona stylů použitá pro štítek.                                   |

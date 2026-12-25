---
title: Alat «Oznaka»
---

Ovim alatom možete dodati tekst, Markdown ili matematičke formule na beskonačno platno.

## Režimi

Alat Oznaka možete koristiti u različitim režimima:

|    Režim | Opis                                                 |
| -------: | :--------------------------------------------------- |
|    Tekst | Dodaje oznake sa obogaćenim tekstom. |
| Markdown | Dodaje oblikovane Markdown oznake.   |

## Prečice

Koristite `Ctrl+B` za podebljavanje, `Ctrl+I` za kurziv i `Ctrl+Shift+X` za precrtavanje.
U režimu Tekst koristite `Ctrl+U` za podvlačenje. Pogledajte [prečice za oznake](../../shortcuts/#editing-a-label)
za poravnanje, Markdown i promenu dodeljenih prečica.

## Matematika

Pomoću alata za tekstualne oznake možete pisati matematičke formule umesto da ih crtate.

Alat za tekstualne oznake podržava **LaTeX** za definisanje matematičkih formula.

## Šta je LaTeX?

LaTeX je jezik za označavanje sa brojnim mogućnostima. Pomoću njega možete **pisati** matematičke formule u aplikaciji Butterfly.

### Zašto kucati jednačine ako ih mogu nacrtati?

Izbor je vaš, ali ponekad je pravilno oblikovan matematički izraz pregledniji od rukopisa.

## Kako se primenjuje LaTeX?

Da biste primenili LaTeX na napisani tekst, izaberite tekst i pritisnite matematički simbol na traci sa alatima.

Da bi ovo radilo, morate poštovati sintaksu jezika LaTeX.

## Sintaksa LaTeX-a

Za početak rada u jeziku LaTeX treba da poznajete njegovu sintaksu.

Svakoj LaTeX komandi mora prethoditi obrnuta kosa crta (`\`) koja označava da je reč o komandi.

Primer komande je `\int_{7}^{6}`, koja služi za prikaz simbola integrala:

$$
\int_{7}^{6}
$$

### Korisne naredbe

| Naredba                                    | Opis                                                                                     | Primer                                                              | Primer komande                            |
| ------------------------------------------ | ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Znak kvadratnog korena ili korena n-tog stepena                                          | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Razlomak sa brojiocem i imeniocem                                                        | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Postavlja jedan izraz (`a`) iznad drugog (`b`)     | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` i `\right<delimiter>` | Graničnici prilagodljive veličine. Uz `\left` mora da stoji i `\right` | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Simbol sume sa granicama                                                                 | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Uspravna crta za relaciju poput „deli” ili za uslov                                      | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Simbol proizvoda sa granicama                                                            | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Integral sa granicama                                                                    | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` i `\rangle`                    | Ugaone zagrade za skalarne proizvode ili uređene n-torke                                 | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` i `\notin`                         | Pripadanje ili nepripadanje skupu                                                        | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` i `\exists`                    | Univerzalni ili egzistencijalni kvantifikatori                                           | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Strelica udesno za funkcije ili granične vrednosti                                       | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Podešavanja

|        Svojstvo | Podrazumevano | Opis                                                                               |
| --------------: | :-----------: | :--------------------------------------------------------------------------------- |
|           Režim |     Tekst     | Režim oznake. Dostupni režimi su Tekst i Markdown. |
|    Prednji plan |      Crna     | Boja teksta.                                                       |
|    Neprozirnost |      255      | Neprozirnost boje prednjeg plana.                                  |
|         Razmera |       2       | Razmera oznake.                                                    |
| Zavisno od zuma |     false     | Menja veličinu oznake u zavisnosti od uvećanja.                    |
|   Lista stilova |     Ništa     | Lista stilova koja se koristi za oznaku.                           |

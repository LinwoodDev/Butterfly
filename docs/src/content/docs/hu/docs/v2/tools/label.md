---
title: Címke
---

Ezzel az eszközzel szöveget, Markdownt vagy matematikai képleteket adhat a végtelen vászonhoz.

## Módok

A Címke eszközt különféle módokban használhatja:

|      Mód | Leírás                                                |
| -------: | :---------------------------------------------------- |
|   Szöveg | Formázott szöveges címkéket ad hozzá. |
| Markdown | Formázott Markdown-címkéket ad hozzá. |

## Billentyűparancsok

Félkövér szöveghez a `Ctrl+B`, dőlthöz a `Ctrl+I`, áthúzáshoz a `Ctrl+Shift+X` billentyűparancsot használja.
Szöveg módban aláhúzáshoz használja a `Ctrl+U` billentyűparancsot. Az igazításról, a Markdownról és a billentyűk módosításáról a [címkék billentyűparancsait](../../shortcuts/#editing-a-label)
ismertető részben olvashat.

## Matematika

A szöveges címkékkel a matematikai képleteket rajzolás helyett be is gépelheti.

A szöveges címkék támogatják a **LaTeX** használatát matematikai képletek megadásához.

## Mi a LaTeX?

A LaTeX sokoldalú jelölőnyelv. A Butterflyban matematikai képleteket **írhat** vele.

### Miért gépeljek egyenleteket, ha le is rajzolhatom őket?

A választás az Öné, de néha érdemes kézírás helyett szépen formázott matematikai kifejezést használni.

## Hogyan használhatom a LaTeX-et?

A LaTeX alkalmazásához jelölje ki a beírt szöveget, majd nyomja meg a matematikai jelet az eszköztáron.

Ehhez követnie kell a LaTeX szintaxisát.

## A LaTeX szintaxisa

A LaTeX használatához először ismerje meg a szintaxisát.

Minden LaTeX-parancs elé fordított perjelet (`\`) kell írni, ez jelzi, hogy parancsról van szó.

Például az `\int_{7}^{6}` parancs az integráljelet jeleníti meg:

$$
\int_{7}^{6}
$$

### Hasznos parancsok

| Parancs                                     | Leírás                                                                                                    | Példa                                                               | Példaparancs                              |
| ------------------------------------------- | --------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Négyzetgyökjel vagy n-edik gyök                                                                           | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Tört számlálóval és nevezővel                                                                             | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Egy elemet (`a`) egy másik (`b`) fölé helyez                        | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` és `\right<delimiter>` | Méretezhető határolójelek. Minden `\left` parancshoz tartoznia kell egy `\right` párnak | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Összegzésjel határokkal                                                                                   | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Függőleges vonal relációjelként, például oszthatóság vagy feltétel jelölésére                             | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Szorzatjel határokkal                                                                                     | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Integrál határokkal                                                                                       | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` és `\rangle`                    | Csúcsos zárójelek skalárszorzatokhoz vagy rendezett n-esekhez                                             | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` és `\notin`                         | Halmazhoz tartozás vagy annak tagadása                                                                    | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` és `\exists`                    | Univerzális vagy egzisztenciális kvantorok                                                                | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Jobbra mutató nyíl függvényekhez vagy határértékekhez                                                     | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Beállítások

|   Tulajdonság | Alapértelmezett | Leírás                                                                                     |
| ------------: | :-------------: | :----------------------------------------------------------------------------------------- |
|           Mód |      Szöveg     | A címke módja. A választható módok a Szöveg és a Markdown. |
|        Előtér |      Fekete     | A szöveg színe.                                                            |
|          Alfa |       255       | Az előtérszín fedettsége.                                                  |
|      Skálázás |        2        | A címke méretaránya.                                                       |
| Nagyításfüggő |      false      | A nagyítás mértékétől függően módosítja a címke méretét.                   |
|     Stíluslap |      Nincs      | A címkéhez használt stíluslap.                                             |

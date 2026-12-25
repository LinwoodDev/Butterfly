---
title: Eina «Etiqueta»
---

Amb aquesta eina pots afegir text, Markdown o fórmules matemàtiques al llenç infinit.

## Modes

Pots fer servir l’eina Etiqueta en diferents modes:

|     Mode | Descripció                                             |
| -------: | :----------------------------------------------------- |
|     Text | Afegeix etiquetes de text enriquit.    |
| Markdown | Afegeix etiquetes amb format Markdown. |

## Dreceres

Fes servir `Ctrl+B` per a la negreta, `Ctrl+I` per a la cursiva i `Ctrl+Shift+X` per al text ratllat.
En mode Text, fes servir `Ctrl+U` per subratllar. Consulta les [dreceres de les etiquetes](../../shortcuts/#editing-a-label)
per saber com alinear el text, treballar amb Markdown i canviar les assignacions.

## Matemàtiques

Amb l’eina d’etiquetes de text pots escriure fórmules matemàtiques en lloc de dibuixar-les.

L’eina d’etiquetes de text admet **LaTeX** per definir fórmules matemàtiques.

## Què és LaTeX?

LaTeX és un llenguatge de marques amb moltes funcions. El pots fer servir per **escriure** fórmules matemàtiques a Butterfly.

### Per què hauria d’escriure equacions si puc dibuixar-les?

Tu tries, però de vegades és preferible una expressió matemàtica ben formatada a una d’escrita a mà.

## Com aplico LaTeX?

Per aplicar LaTeX al text que has escrit, selecciona’l i prem el símbol matemàtic de la barra d’eines.

Perquè funcioni, cal seguir la sintaxi de LaTeX.

## Sintaxi de LaTeX

Per començar a fer servir LaTeX, n’has de conèixer la sintaxi.

Totes les ordres de LaTeX han de començar amb una barra inversa (`\`) que les identifiqui com a ordres.

Una ordre d’exemple és `\int_{7}^{6}`, que mostra el símbol d’integral:

$$
\int_{7}^{6}
$$

### Ordres útils

| Ordre                                      | Descripció                                                                                        | Exemple                                                             | Ordre d’exemple                           |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Símbol de l’arrel quadrada o de l’arrel enèsima                                                   | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Fracció amb numerador i denominador                                                               | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Col·loca un element (`a`) sobre un altre (`b`)              | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` i `\right<delimiter>` | Delimitadors de mida ajustable. Cada `\left` ha d’anar acompanyat d’un `\right` | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Símbol de sumatori amb límits                                                                     | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Barra vertical com a signe de relació, per exemple «divideix» o una condició                      | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Símbol de productori amb límits                                                                   | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Integral amb límits                                                                               | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` i `\rangle`                    | Claudàtors angulars per a productes escalars o tuples                                             | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` i `\notin`                         | Pertinença o no pertinença a un conjunt                                                           | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` i `\exists`                    | Quantificadors universals o existencials                                                          | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Fletxa cap a la dreta per a funcions o límits                                                     | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configuració

|         Propietat | Per defecte | Descripció                                                                                        |
| ----------------: | :---------: | :------------------------------------------------------------------------------------------------ |
|              Mode |     Text    | El mode de l’etiqueta. Els modes disponibles són Text i Markdown. |
|        Primer pla |    Negre    | El color del text.                                                                |
|              Alfa |     255     | Opacitat del color de primer pla.                                                 |
|            Escala |      2      | L’escala de l’etiqueta.                                                           |
| Depenent del zoom |    false    | Canvia la mida de l’etiqueta en funció del zoom.                                  |
|      Full d’estil |     Cap     | El full d’estil de l’etiqueta.                                                    |

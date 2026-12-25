---
title: Outil de texte
---

Ajoutez du texte, du Markdown ou des formules mathématiques au canevas infini.

## Modes

L’outil Étiquette propose plusieurs modes.

|     Mode | Description                                                         |
| -------: | :------------------------------------------------------------------ |
|    Texte | Ajoute des étiquettes de texte enrichi.             |
| Markdown | Ajoute des étiquettes mises en forme avec Markdown. |

## Raccourcis

Utilisez `Ctrl+B` pour le gras, `Ctrl+I` pour l’italique et `Ctrl+Maj+X` pour le texte barré.
En mode Texte, utilisez `Ctrl+U` pour souligner. Consultez les [raccourcis des étiquettes](../../shortcuts/#editing-a-label) pour l’alignement, le Markdown et la modification des raccourcis.

## Mathématiques

L’outil Étiquette permet de saisir des formules mathématiques au lieu de les dessiner.

L’outil Étiquette prend en charge **LaTeX** pour écrire les formules mathématiques.

## Qu’est-ce que LaTeX ?

LaTeX est un langage de balisage très complet. Il permet d’**écrire** des formules mathématiques dans Butterfly.

### Pourquoi saisir des équations si je peux les dessiner ?

À vous de choisir. Une expression mathématique bien mise en forme est parfois plus lisible qu’une formule manuscrite.

## Comment appliquer LaTeX ?

Sélectionnez le texte saisi et appuyez sur le symbole mathématique de la barre d’outils pour appliquer LaTeX.

Le texte doit respecter la syntaxe LaTeX.

## Syntaxe LaTeX

Commencez par vous familiariser avec la syntaxe de LaTeX.

Chaque commande LaTeX commence par une barre oblique inversée (`\`).

La commande `\int_{7}^{6}` permet par exemple d’afficher le symbole d’une intégrale.

$$
\int_{7}^{6}
$$

### Commandes utiles

| Commande                                    | Description                                                                                                       | Exemple                                                             | Exemple de commande                       |
| ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Racine carrée ou racine n-ième                                                                                    | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Fraction avec numérateur et dénominateur                                                                          | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Place `a` au-dessus de `b`                                                                                        | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` et `\right<delimiter>` | Délimiteurs de taille variable. Chaque `\left` doit être associé à un `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Symbole de somme avec bornes                                                                                      | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Barre verticale de relation, pour la divisibilité ou une condition                                                | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Symbole de produit avec bornes                                                                                    | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Intégrale avec bornes                                                                                             | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` et `\rangle`                    | Chevrons pour les produits scalaires ou les n-uplets                                                              | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` et `\notin`                         | Appartenance ou non à un ensemble                                                                                 | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` et `\exists`                    | Quantificateurs universels ou existentiels                                                                        | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Flèche vers la droite pour les fonctions ou les limites                                                           | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configuration

|         Propriété | Par défaut | Description                                                                                        |
| ----------------: | :--------: | :------------------------------------------------------------------------------------------------- |
|              Mode |    Texte   | Mode de l’étiquette. Les modes disponibles sont Texte et Markdown. |
|      Premier plan |    Noir    | Couleur du texte.                                                                  |
|             Alpha |     255    | Opacité de la couleur de premier plan.                                             |
|           Échelle |      2     | Échelle de l’étiquette.                                                            |
| Dépendant du zoom |    false   | Adapte la taille de l’étiquette au niveau de zoom.                                 |
|  Feuille de style |    Aucun   | Feuille de style de l’étiquette.                                                   |

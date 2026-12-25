---
title: Outil Tableau
---

L’outil Tableau ajoute une grille de cellules à la toile. Ajoutez-le via **Ajouter → Surface**, sélectionnez-le, puis touchez un emplacement vide ou cliquez dessus pour créer un tableau. Un tableau comporte par défaut trois lignes et trois colonnes. Ses dimensions initiales dépendent du nombre de lignes et de colonnes, sauf si vous fixez une largeur ou une hauteur dans les propriétés de l’outil.

## Configurer l’outil

Sélectionnez de nouveau l’outil Tableau pour ouvrir ses propriétés. Réglez le nombre de lignes et de colonnes, les dimensions, la couleur des bordures, l’épaisseur et le style des traits, la couleur de remplissage et l’effet du zoom sur l’apparence. Utilisez le [sélecteur de couleurs](../../colors/) pour les bordures et le remplissage. Ces réglages s’appliquent aux tableaux créés avec cet outil.

## Modifier un tableau existant

- Sélectionnez une cellule avec l’outil Tableau. Faites glisser le pointeur sur plusieurs cellules pour sélectionner une plage.
- Le menu contextuel d’une cellule permet d’insérer une ligne au-dessus ou au-dessous, une colonne avant ou après, ou de supprimer la ligne ou la colonne de la cellule. Le tableau doit garder au moins une ligne et une colonne.
- Ouvrez **Propriétés** dans le menu contextuel pour régler le remplissage et les bordures de la cellule, la hauteur de sa ligne ou la largeur de sa colonne. Les modifications de hauteur et de largeur s’appliquent à toute la ligne ou colonne concernée.
- Sélectionnez une ligne de bordure pour la modifier sur toute sa longueur. Sélectionnez-la une seconde fois pour cibler un seul segment. Ouvrez **Propriétés** pour modifier sa couleur, son épaisseur ou son style de trait.
- Faites glisser une bordure intérieure pour redimensionner les lignes ou colonnes adjacentes.

Pour modifier l’ensemble du tableau, sélectionnez-le et utilisez ses propriétés pour régler le nombre de lignes et de colonnes, la bordure et le remplissage. L’[outil de sélection](../select/) permet de déplacer le tableau ou de l’ordonner par rapport aux autres éléments de la toile.

L’outil Tableau crée une grille visuelle. Il ne gère ni les formules de tableur ni la saisie de texte dans les cellules. Ajoutez des [étiquettes](../label/) pour placer du texte sur le tableau.

## Configuration

Ces réglages s’appliquent aux nouveaux tableaux. Sélectionnez un tableau existant pour modifier ses propriétés.

| Propriété         | Par défaut                       | Description                                                                                                                                                                                |
| ----------------- | -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Lignes            | 3                                | Nombre initial de lignes.                                                                                                                                                  |
| Colonnes          | 3                                | Nombre initial de colonnes.                                                                                                                                                |
| Largeur           | 0                                | Largeur fixe du tableau. La valeur `0` calcule la largeur par défaut d’après les colonnes.                                                                 |
| Hauteur           | 0                                | Hauteur fixe du tableau. La valeur `0` calcule la hauteur par défaut d’après les lignes.                                                                   |
| Bordure           | Noir, trait continu, épaisseur 1 | Couleur, épaisseur et style de trait des bordures du tableau. Pour les traits discontinus, vous pouvez aussi régler la longueur des tirets et des espaces. |
| Remplissage       | Transparence                     | Couleur de fond et valeur alpha du tableau.                                                                                                                                |
| Dépendant du zoom | Désactivé                        | Adapte les dimensions du tableau au niveau de zoom lors de sa création.                                                                                                    |

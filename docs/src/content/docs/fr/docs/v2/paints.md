---
title: Traits et remplissages
---

Les réglages de peinture déterminent l’aspect d’un trait ou d’un remplissage. Les outils [Stylo](../tools/pen/), [Forme](../tools/shape/) et [Polygone](../tools/polygon/) permettent de régler la peinture du trait et, le cas échéant, du remplissage. Ouvrez les propriétés de l’outil et choisissez Couleur unie, Dégradé, Image ou SVG dans les réglages de peinture.

## Couleur unie {#solid-color}

Utilisez une seule couleur pour tout le trait ou tout le remplissage. Choisissez-la avec le [sélecteur de couleurs](../colors/). Les outils permettant de fermer une surface utilisent au départ une couleur de remplissage unie et transparente.

| Propriété | Par défaut                                              | Description                                                                                            |
| --------- | ------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| Couleur   | Noir pour les traits, transparent pour les remplissages | Couleur de la zone peinte.                                                             |
| Alpha     | 255 pour les traits, 0 pour les remplissages            | Opacité du transparent (`0`) à l’opaque (`255`). |
| Flou      | 0                                                       | Adoucit le bord de la zone peinte.                                                     |

## Dégradé

Faites varier les couleurs entre les points d’arrêt selon un dégradé linéaire ou radial. Quand vous passez au dégradé, le premier point d’arrêt reprend la couleur et la valeur alpha actuelles. Le curseur **Alpha** modifie la valeur alpha de tous les points d’arrêt. Vous pouvez aussi régler chacun séparément.

| Propriété         | Par défaut                                                                        | Description                                                                                                                                               |
| ----------------- | --------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Arrêts de couleur | Noir à `0`, blanc à `1`                                                           | Chaque point d’arrêt possède une position, une couleur et une valeur alpha. La position détermine où apparaît la couleur. |
| Alpha             | 255 pour un nouveau trait opaque, 0 après conversion d’un remplissage transparent | Modifie l’opacité de tous les points d’arrêt de `0` à `255`.                                                                              |
| Flou              | `0`                                                                               | Adoucit le bord peint.                                                                                                                    |

### Dégradé linéaire

Les positions de départ et d’arrivée définissent l’axe du dégradé. Les coordonnées sont relatives à l’élément peint. `(0, 0)` est son coin supérieur gauche et `(1, 1)` son coin inférieur droit.

| Propriété | Par défaut | Description                                |
| --------- | ---------- | ------------------------------------------ |
| Début     | `(0, 0)`   | Début de l’axe du dégradé. |
| Fin       | `(1, 0)`   | Fin de l’axe du dégradé.   |

### Dégradé radial

Un dégradé radial s’étend depuis un point intérieur vers un cercle extérieur. Les positions sont relatives à l’élément peint et les rayons à la moitié de la diagonale de son cadre englobant.

| Propriété   | Par défaut                  | Description                                                                       |
| ----------- | --------------------------- | --------------------------------------------------------------------------------- |
| Centrer     | `(0.5, 0.5)`                | Centre du cercle extérieur par rapport aux limites de l’élément.  |
| Rayon       | `0.5`                       | Rayon du cercle extérieur.                                        |
| Point focal | Désactivé, départ au centre | Activez cette option pour décentrer le point de départ intérieur. |
| Rayon focal | `0`                         | Rayon du cercle intérieur lorsque le point focal est activé.      |

## Peinture à partir d’une image ou d’un SVG

Utilisez une image matricielle ou un SVG importé comme source de peinture. Sélectionnez **Image** ou **SVG**, puis **Importer** dans les réglages de peinture pour choisir un fichier. La source est enregistrée avec le document.

| Propriété | Par défaut | Description                                                                                                                 |
| --------- | ---------- | --------------------------------------------------------------------------------------------------------------------------- |
| Source    | Aucun      | Image ou SVG à utiliser dans la zone peinte.                                                                |
| Teinte    | Blanc      | Filtre de couleur. Le blanc avec une valeur alpha maximale préserve les couleurs d’origine. |
| Alpha     | 255        | Opacité de la source teintée, de `0` à `255`.                                                               |
| Échelle   | `0.25`     | Taille du motif source dans la zone peinte.                                                                 |
| Flou      | `0`        | Adoucit le bord peint.                                                                                      |

Pour placer une image ou un SVG comme élément indépendant de la toile, consultez [Importation](../importing/). Pour couvrir une zone rectangulaire de lignes ou de points, utilisez l’[outil Texture](../tools/texture/). Les motifs couvrant toute la page se règlent dans [Arrière-plan](../background/).

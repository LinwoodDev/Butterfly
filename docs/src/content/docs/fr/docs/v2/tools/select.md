---
title: Outil sélection
---

Sélectionnez un ou plusieurs éléments du canevas avec l’outil Sélection, puis déplacez-les, redimensionnez-les ou ouvrez leur [menu contextuel](../../context_menu). Choisissez **Rectangle** pour délimiter une sélection rectangulaire ou **Lasso** pour entourer des éléments irréguliers.

Ouvrez les propriétés de l’élément sélectionné pour modifier sa position, sa rotation et d’autres valeurs. Le menu contextuel propose des actions pour le presse-papiers, la disposition, les calques, les collections et l’exportation. Appuyez longuement sur une partie vide du canevas pour y coller le contenu du presse-papiers.

## Configuration

| Propriété                       |      Par défaut      | Description                                                                                                                       |
| ------------------------------- | :------------------: | --------------------------------------------------------------------------------------------------------------------------------- |
| Mode                            |       Rectangle      | Mode de sélection. Les éléments valides sont le rectangle et le lasso.                            |
| Mode de détection               | Toucher n’importe où | [Détection des formes](#hit-mode)                                                                                                 |
| Redimensionnement proportionnel |           —          | Développez cette section pour choisir les parties des éléments sélectionnés à redimensionner proportionnellement. |

La section **Redimensionnement proportionnel** propose deux options indépendantes :

| Option                                     | Par défaut | Description                                                                                                                                                                             |
| ------------------------------------------ | :--------: | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Conserver le ratio d'aspect                |  Désactivé | Conserve les proportions des éléments sélectionnés lors du redimensionnement. Si l’option est désactivée, maintenez Maj pour conserver les proportions. |
| Adapter l’épaisseur des traits à l’échelle |  Désactivé | Adapte proportionnellement l’épaisseur des traits des éléments lors du redimensionnement.                                                                               |

Le cadenas sur le contour de la sélection limite uniquement les déplacements. Il n’a aucun effet sur la conservation des proportions.

### Mode de détection {#hit-mode}

Définit quelle partie d’un élément il faut toucher pour le sélectionner.

Les options Toucher les bords et Toucher n’importe où concernent uniquement les [formes](../shape) et les [polygones](../polygon).

|                                           Mode | Description                                                                              |
| ---------------------------------------------: | :--------------------------------------------------------------------------------------- |
|                             Sélection complète | La sélection doit englober tout l’élément.                               |
|    Sélectionner lorsque vous touchez les bords | La forme est sélectionnée si la sélection coupe l’un de ses bords.       |
| Sélectionner lorsque vous touchez n'importe où | La forme est sélectionnée dès qu’une partie se trouve dans la sélection. |

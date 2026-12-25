---
title: Outil pointeur laser
---

Avec cet outil vous pouvez dessiner sur le document temporairement. Après un certain temps, le dessin s'estompe.
Tracez un nouveau dessin sur la feuille pour effacer le trait laser précédent.

Pour laisser des traces permanentes dans le document, utilisez l’[outil Stylo](../pen/).

## Configuration

|        Propriété | Par défaut | Description                                                                                                                         |
| ---------------: | :--------: | :---------------------------------------------------------------------------------------------------------------------------------- |
|          Couleur |    Rouge   | Couleur du trait.                                                                                                   |
| Largeur du trait |      5     | Largeur du trait.                                                                                                   |
|    Amincissement |     0,4    | Effet de la pression sur l’épaisseur du trait. Utilisez `0` pour conserver une épaisseur constante. |
|            Durée |      5     | Durée de visibilité du dessin en secondes.                                                                          |
|  Cacher la durée |     0,5    | Temps nécessaire à la disparition du trait laser.                                                                   |
|        Animation |    Fondu   | Animation utilisée lors de la disparition du trait laser.                                                           |

## Modes d’animation

|           Mode | Description                                                   |
| -------------: | :------------------------------------------------------------ |
|          Fondu | Le trait s’estompe une fois la durée écoulée. |
| Chemin d'accès | Le trait disparaît en suivant le tracé.       |

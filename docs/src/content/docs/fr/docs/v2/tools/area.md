---
title: Zone
---

Les outils de zone permettent de créer, d'éditer et de supprimer des zones.

Pour comprendre le fonctionnement des zones, consultez [Zones](../../areas).

## Actions

| Souris                                 | Toucher                                | Action                                     |
| :------------------------------------- | :------------------------------------- | :----------------------------------------- |
| Faire glisser depuis un espace vide    | Faire glisser depuis un espace vide    | Créer une nouvelle zone                    |
| Faire glisser à l’intérieur d’une zone | Faire glisser à l’intérieur d’une zone | Déplacer la zone et son contenu            |
| Cliquer sur une zone                   | Toucher une zone                       | Afficher les poignées de redimensionnement |
| Faire glisser une poignée              | Faire glisser une poignée              | Redimensionner la zone                     |
| Faire glisser avec le bouton du milieu | Deux doigts                            | Déplacer le canevas                        |
| **Ctrl** + glisser                     | Appuyer longuement puis faire glisser  | Créer une zone à l’intérieur d’une autre   |
| Clic droit                             | Appuyer longuement puis relâcher       | Modifier la zone                           |

## Réglages {#configuration}

|       Propriété | Par défaut | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| --------------: | :--------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Demander le nom |    false   | Indique si un nom est demandé avant la création.                                                                                                                                                                                                                                                                                                                                                                                                             |
|         Couleur | Non défini | Couleur facultative de la zone.                                                                                                                                                                                                                                                                                                                                                                                                                              |
|     Préréglages |    Aucun   | Préréglages de taille et de proportions dans les réglages de la zone.                                                                                                                                                                                                                                                                                                                                                                                        |
|         Largeur |     `0`    | La largeur fixe d'une nouvelle zone. Si définie à '0', cette option sera ignorée.                                                                                                                                                                                                                                                                                                                                                            |
|         Hauteur |     `0`    | La hauteur fixe d'une nouvelle zone. Si définie à '0', cette option sera ignorée.                                                                                                                                                                                                                                                                                                                                                            |
|  Ratio d'aspect |     `0`    | Le ratio fixe pour la nouvelle zone. Choisissez un préréglage dans le sélecteur ou saisissez une valeur personnalisée. Un ratio d'aspect est défini comme la largeur divisée par la hauteur. Donc les valeurs de ratio inférieures à '1' seront plus hautes que larges, et les valeurs de ratio supérieures à '1' seront plus large que hautes. Si définie à '0', cette option sera ignorée. |

Il y a trois préréglages de ratio :

- Carré (1:1)
- Portrait (1/sqrt(2)) correspond aux proportions d’une page A4 verticale.
- Paysage (sqrt(2)) correspond aux proportions d’une page A4 horizontale.

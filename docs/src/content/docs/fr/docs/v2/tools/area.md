---
title: Zone
---

Les outils de zone permettent de créer, d'éditer et de supprimer des zones.

Pour comprendre le fonctionnement des zones, consultez [Zones](../../areas).

## Actions

|         Souris         |          Toucher          |          Action         |
| :--------------------: | :-----------------------: | :---------------------: |
| Clic gauche et glissez | Tapotez et faites glisser | Créer une nouvelle zone |
|      Clic central      |        Deux doigts        |    Déplacer la toile    |
|       Clic droit       |         Appui long        |     Modifier la zone    |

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

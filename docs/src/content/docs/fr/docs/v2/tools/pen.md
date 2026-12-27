---
title: Outil stylo
---

Cet outil permet de tracer des traits sur le canevas infini.

Les traits sont les lignes que vous tracez avec le stylo.

Dans les propriétés de l’outil, choisissez une couleur unie, un dégradé, une image ou un SVG pour le contour et le remplissage. Consultez [Peintures](../../paints/) pour connaître les réglages de chaque type.

Les nombreux réglages du stylo permettent même de le transformer en surligneur.

## Comment utiliser le ~~stylo~~ surligneur

Vous pouvez utiliser le stylo comme surligneur.

### Suivez ces étapes ou regardez la vidéo ci-dessous

Ajoutez d’abord un nouveau stylo à la barre d’outils.

1. Appuyez sur le bouton + de la barre d’outils.
2. Ajoutez un stylo.
3. Maintenez l’icône du nouveau stylo enfoncée pour le déplacer.
   - Après avoir déplacé un outil, vérifiez les réglages de comportement pour que chaque entrée active toujours l’outil voulu.

Modifiez ensuite le nouveau stylo.

1. Appuyez à nouveau sur le stylo pour ouvrir ses propriétés.
2. Appuyez deux fois sur le nom du stylo pour le renommer.
3. Après avoir renommé le stylo « Surligneur », appuyez sur son icône pour choisir celle d’un surligneur.

Vous avez terminé de modifier l’apparence de l’outil. Passons aux propriétés.

1. Choisissez une épaisseur de trait élevée, par exemple 50.
   Les surligneurs tracent des traits larges.
2. Réglez l’amincissement sur 0.  
   L’épaisseur du trait d’un surligneur reste constante.
3. Réglez également le lissage sur 0.  
   Les surligneurs ne lissent pas les traits.
4. Réglez la stabilisation au maximum (1) pour obtenir des traits de surligneur plus droits.
5. Réglez la [valeur alpha de la peinture](../../paints/#solid-color) sur 50 environ.
   Ainsi, les traits sous le surlignage restent visibles.

### Cette vidéo illustre les étapes ci-dessus

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Votre navigateur ne prend pas en charge la balise vidéo.
</video>

**Bravo, votre surligneur est prêt !**

## Configuration

|              Propriété |                          Par défaut                          | Description                                                                                                                                         |
| ---------------------: | :----------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------- |
|      Dépendant du zoom |                             false                            | Cela changera la largeur du trait en fonction du niveau de zoom.                                                                    |
|   Combiner les chemins |                             false                            | Fusionne tous les traits touchés en un seul tracé.                                                                                  |
|     Détection de forme | Désactivé (Délai : 0,5 s) | Cela va essayer de détecter les formes pendant le dessin. Si une forme est détectée, il sera remplacé par la forme. |
|       Largeur du trait |                               5                              | La largeur du trait                                                                                                                                 |
|          Amincissement |                              0,4                             | Effet de la pression sur l’épaisseur du trait                                                                                                       |
|                Lissage |                              0,5                             | Cela permettra d'adoucir les contours du trait.                                                                                     |
| Stabilisation du trait |                      0.3                     | Dans quelle mesure le stylo suivra le mouvement de la souris.                                                                       |
|                  Trait |            Couleur unie (noir)            | [Peinture](../../paints/) appliquée au tracé du stylo.                                                                              |
|            Remplissage |         Couleur unie (transparent)        | [Peinture](../../paints/) appliquée à l’intérieur d’un tracé fermé.                                                                 |

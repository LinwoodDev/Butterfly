---
title: Outil gomme
---

Avec cet outil vous pouvez effacer des éléments du document.

## Configuration

|                 Propriété |      Par défaut      | Description                                                                                                                                                          |
| ------------------------: | :------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                      Mode |         Trait        | `Trait` efface les parties touchées des traits et conserve les autres fragments. `Tracé` supprime tout le tracé ou l’élément touché. |
|          Largeur du trait |           5          | La largeur du trait                                                                                                                                                  |
|        Effacer les formes | Toucher n’importe où | [Mode d’effacement des formes](#erase-shapes-mode)                                                                                                                   |
| Effacer tous les éléments |         false        | Permet d’effacer tous les éléments, notamment les images et les codes-barres, sauf ceux gérés par l’option Effacer les formes.                       |

### Mode d’effacement des formes {#erase-shapes-mode}

Définit quelle partie d’une [forme](../shape) ou d’un [polygone](../polygon) il faut toucher pour l’effacer.

|                                      Mode | Description                                                                         |
| ----------------------------------------: | :---------------------------------------------------------------------------------- |
|                 Ne pas effacer les formes | La gomme laisse les formes intactes.                                |
|    Effacer lorsque vous touchez les bords | La gomme efface la forme dès qu’elle touche un bord.                |
| Effacer lorsque vous touchez n'importe où | La gomme efface la forme dès qu’elle touche un point à l’intérieur. |

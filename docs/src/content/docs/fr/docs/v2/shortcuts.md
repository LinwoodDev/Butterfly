---
title: Raccourcis
---

Les raccourcis associent une entrée à une action dans l’éditeur.

## Configurer les raccourcis {#configure}

Ouvrez `Paramètres` → `Entrées`, puis choisissez la méthode à configurer, par exemple `Souris`, `Écran tactile`, `Clavier` ou `Stylet`. La liste présente les entrées configurables et les actions qui leur sont associées.

Les actions se répartissent entre [activation des outils](#tool-activators) et [actions sur le document](#document-actions).

**Remarque :** Si vous attribuez un raccourci à un double ou triple appui, Butterfly met temporairement en attente les actions ordinaires du bouton de souris, de l’écran tactile ou du stylet concerné. Un appui bref et simple est pris en compte 500 ms après le relâchement. Dès que le pointeur s’éloigne de plus de 18 pixels logiques du point de départ, l’action est prise en compte immédiatement. Vous pouvez donc dessiner sans attendre. Pour supprimer ce délai, réglez les deux raccourcis de cette entrée sur `Aucun`. Les raccourcis par maintien d’une touche ou par appui à deux ou trois doigts n’entraînent aucun délai.

## Activation des outils {#tool-activators}

Personnalisez les commandes en changeant les outils associés à vos entrées.

**Remarque :** Butterfly ignore les raccourcis d’activation lorsque certains outils sont sélectionnés, notamment Sélection, Étiquette et Zone.

- `Aucun` ne déclenche aucune action.
- `Outil actif` utilise l’outil sélectionné dans la barre d’outils.
- `Main` active la main comme [outil temporaire](../tools#temporary-tools) pour déplacer le canevas.
- `Préréglages` : choisissez un préréglage d’outil dans un pack intégré ou personnalisé pour l’utiliser comme [outil temporaire](../tools#temporary-tools), indépendamment de la barre d’outils. Les libellés des raccourcis affichent le nom de l’outil suivi de celui du pack. Les paramètres ne conservent que le chemin du pack et du préréglage. Les modifications du préréglage s’appliquent donc aussi à l’entrée.
- `Outil de la barre d’outils` active l’outil à la position indiquée comme [outil temporaire](../tools#temporary-tools). Les positions se comptent depuis la gauche. La position `1` correspond au premier outil à gauche. La capture d’écran ci-dessous illustre la numérotation des positions. Pour réorganiser vos outils, consultez [Personnaliser la barre d’outils](../intro/#customizing-the-toolbar).

![Barre d’outils numérotée](toolbar_numbered.png)

## Actions sur le document {#document-actions}

- `Aucun` ne déclenche aucune action.
- `Appui long` ouvre le [menu contextuel](../context_menu).
- `Rechercher` recherche des pages et des outils dans le document.
- `Annuler` active l’[outil Annuler](../tools/undo).
- `Rétablir` active l’[outil Rétablir](../tools/redo).
- `Arrière-plan` ouvre les [paramètres d’arrière-plan](../background).
- `Enregistrer` sauvegarde l’état du document.
- `Changer le chemin` modifie l’emplacement du document par rapport au dossier `Documents` du [répertoire de données](../storage/#data-directory).
- `Zoom avant` agrandit le canevas à la position actuelle. Consultez [Caméra](../utilities/#camera).
- `Zoom arrière` réduit le canevas à la position actuelle. Consultez [Caméra](../utilities/#camera).
- `Tourner à gauche` fait pivoter le canevas dans le sens inverse des aiguilles d’une montre. Consultez [Caméra](../utilities/#camera).
- `Tourner à droite` fait pivoter le canevas dans le sens des aiguilles d’une montre. Consultez [Caméra](../utilities/#camera).
- `Plein écran` active ou désactive le [mode plein écran](../tools/full_screen).
- `Masquer l’interface` laisse uniquement le canevas visible. Pour quitter cette vue, cliquez sur `Quitter` en bas à droite.
- `Page suivante` passe à la [page](../pages) suivante.
- `Page précédente` revient à la [page](../pages) précédente.
- `Tout sélectionner` sélectionne tous les éléments du canevas.
- `Coller` insère le contenu du presse-papiers.
- `Outil 1–10` active l’outil à la position indiquée dans la barre.

Réglez les pas de rotation et de zoom du canevas dans `Paramètres` → `Comportement`.

---

## Souris

### Paramètres de la souris

|                            Propriété | Par défaut | Description                                                                                                       |
| -----------------------------------: | :--------: | :---------------------------------------------------------------------------------------------------------------- |
| Masquer le curseur pendant le dessin |    true    | Masque le pointeur de la souris pendant que vous dessinez pour qu’il ne recouvre pas votre trait. |

### Raccourcis de la souris

**Activation des outils**:

- `Gauche` : bouton gauche maintenu enfoncé. Par défaut, `Outil actif`.
- `Milieu` : molette maintenue enfoncée. Par défaut, `Main`.
- `Droite` : bouton droit maintenu enfoncé. Par défaut, `Position 2 de la barre d’outils`.
- `Retour` : clic sur le quatrième bouton, situé sur le côté de certaines souris.
- `Suivant` : clic sur le cinquième bouton, situé sur le côté de certaines souris.

**Actions sur le document**:

_Par défaut, toutes les actions de la souris sur le document sont réglées sur `Aucune`._

- `Double clic gauche` : double clic sur le bouton gauche.
- `Triple clic gauche` : triple clic sur le bouton gauche.
- `Double clic du milieu` : double clic sur la molette.
- `Triple clic du milieu` : triple clic sur la molette.
- `Double clic droit` : double clic sur le bouton droit.
- `Triple clic droit` : triple clic sur le bouton droit.
- `Double clic de retour` : double clic sur le quatrième bouton latéral.
- `Triple clic de retour` : triple clic sur le quatrième bouton latéral.
- `Double clic d’avance` : double clic sur le cinquième bouton latéral.
- `Triple clic d’avance` : triple clic sur le cinquième bouton latéral.

## Toucher

### Paramètres tactiles

|            Propriété | Par défaut | Description                                                                                                         |
| -------------------: | :--------: | :------------------------------------------------------------------------------------------------------------------ |
|     Gestes de saisie |    true    | Déplacez le canevas et zoomez avec des gestes tactiles, même si un outil de dessin est sélectionné. |
| Geste de déplacement |    true    | Permet aux gestes tactiles de déplacer la toile au lieu d'interagir avec le contenu de la note.     |

### Raccourcis tactiles

**Activation des outils**:

- `Toucher` : contact avec l’écran. Par défaut, `Outil actif`.

**Actions sur le document**:

_Par défaut, toutes les actions tactiles sur le document sont réglées sur `Aucune`._

- `Double appui` : appuyer deux fois.
- `Triple appui` : appuyer trois fois.
- `Appui à deux doigts` : toucher l’écran avec deux doigts simultanément.
- `Appui à trois doigts` : toucher l’écran avec trois doigts simultanément.

## Clavier {#keyboard}

Dans **Paramètres → Entrées → Clavier**, utilisez **Raccourcis par maintien** pour activer les outils, **Général** et **Projet** pour les actions sur le document et **Étiquette** pour la [mise en forme des étiquettes](#editing-a-label).

Sélectionnez une action et appuyez sur la nouvelle combinaison de touches. Si une autre action utilise déjà cette combinaison, modifiez d’abord son raccourci. Utilisez le bouton de réinitialisation pour restaurer le raccourci par défaut.
Si, après une mise à jour, un nouveau raccourci par défaut entre en conflit avec un raccourci personnalisé enregistré, ce dernier reste actif. Les paramètres du clavier affichent les deux actions en conflit.

### Raccourcis par appui prolongé

_Il n’y a pas de configuration par défaut. Vous pouvez associer les touches de votre choix à l’**activation des outils**._

### Général

- `Ctrl` + `N` : Nouveau fichier
- `Ctrl` + `Shift` + `N` : Nouveau fichier du modèle
- `Ctrl` + `Shift` + `S`: Exportation
- `Ctrl` + `Shift` + `E`: Exporter en tant que texte
- `Ctrl` + `Alt` + `Shift` + `E`: Exporter en tant qu'image
- `Ctrl` + `Shift` + `P`: Exporter en PDF
- `Ctrl` + `Alt` + `E`: Exporter en SVG
- `Ctrl` + `Alt` + `P` : Ouvrir les packs
- `Ctrl` + `Alt` + `S` : Ouvrir les paramètres
- `Escape` : Échap

### Projet

- `Ctrl` + `K` : ouvrir la recherche
- `Ctrl` + `Z` : Annuler
- `Ctrl` + `Y` : Refaire
- `Ctrl` + `Maj` + `B` : ouvrir la boîte de dialogue de l’arrière-plan
- `Ctrl` + `S` : Enregistrer
- `Alt` + `S` : Changer le chemin d'accès
- `Ctrl` + `+`: Zoom avant
- `Ctrl` + `-`: Zoom arrière
- `Ctrl` + `Shift` + `Left`: Rotation vers la gauche
- `Ctrl` + `Shift` + `Right`: Faire pivoter à droite
- Maintenez `Maj` + `Espace` et faites glisser la souris ou le stylet pour pivoter autour du centre du canevas (configurable dans Paramètres → Entrées → Clavier → Projet).
- `F11`: Plein écran
- `F12`: Cacher l'interface utilisateur
- `Arrow Right`: Diapositive suivante
- `Arrow Left`: Diapositive précédente
- `Page Down`: Page suivante
- `Page Up`: Page précédente
- `Ctrl` + `Space`: Mettre en pause la présentation
- `Ctrl` + `A`: Tout sélectionner
- `Ctrl` + `V`: Coller
- `Ctrl` + (`1` - `0`) : Basculer vers l'outil

### Modifier une étiquette

Ces raccourcis fonctionnent pendant la modification d’une étiquette. Sous macOS et iOS, vous pouvez aussi utiliser `Commande` à la place de `Ctrl` pour les raccourcis par défaut des étiquettes.

| Raccourci             | Texte enrichi    | Markdown      |
| --------------------- | ---------------- | ------------- |
| `Ctrl` + `B`          | Gras             | Gras          |
| `Ctrl` + `I`          | Italique         | Italique      |
| `Ctrl` + `U`          | Souligné         | —             |
| `Ctrl` + `Maj` + `X`  | Barré            | Barré         |
| `Ctrl` + accent grave | —                | Code en ligne |
| `Ctrl` + `L`          | Aligner à gauche | —             |
| `Ctrl` + `E`          | Centrer          | —             |
| `Ctrl` + `R`          | Aligner à droite | —             |
| `Ctrl` + `J`          | Justifier        | —             |

Sélectionnez du texte pour le mettre en forme ou utilisez un raccourci avant de commencer à écrire. En Markdown, le raccourci entoure la sélection de marqueurs ou place le curseur entre eux.

## Stylet

### Paramètres du stylet

|                                Propriété |                    Valeurs                    | Description                                                                                                                 |
| ---------------------------------------: | :-------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------- |
|              Saisie au stylet uniquement | Automatique, Toujours allumé, Toujours éteint | Le dessin réservé au stylet évite les marques accidentelles de la main ou de la souris.                     |
| Afficher le bouton « Stylet uniquement » |                  true, false                  | Affiche un commutateur « Stylet uniquement » dans l’éditeur dès que Butterfly détecte un stylet.            |
|                      Ignorer la pression |           Jamais, Premier, Toujours           | Détermine si la pression du stylet modifie le trait et compense les mesures imprécises de certains stylets. |

### Raccourcis du stylet

Par défaut, le stylet utilise les raccourcis d’**activation des outils** suivants.

- `Stylet` : utilisation normale du stylet. Par défaut, `Outil actif`.
- `Stylet inversé` : utilisation de l’autre extrémité du stylet. Utilise par défaut le préréglage intégré de la gomme de tracés (les affectations déjà enregistrées sont conservées).
- `Premier` : maintenez le bouton principal enfoncé, si le stylet en possède un. Par défaut, `Position 3 de la barre d’outils` (souvent la gomme de tracé).
- `Second` : maintenez le bouton secondaire enfoncé, si le stylet en possède un. Par défaut, `Position 2 de la barre d’outils`.

_Par défaut, toutes les **actions sur le document** du stylet sont réglées sur `Aucune`._

- `Double appui au stylet` : appuyer deux fois avec le stylet.
- `Triple appui au stylet` : appuyer trois fois avec le stylet.
- `Double appui au stylet inversé` : appuyer deux fois avec le stylet retourné.
- `Triple appui au stylet inversé` : appuyer trois fois avec le stylet retourné.
- `Double appui, premier bouton` : appuyer deux fois avec le stylet en maintenant le bouton principal enfoncé.
- `Triple appui, premier bouton` : appuyer trois fois avec le stylet en maintenant le bouton principal enfoncé.
- `Double appui, second bouton` : appuyer deux fois avec le stylet en maintenant le bouton secondaire enfoncé.
- `Triple appui, second bouton` : appuyer trois fois avec le stylet en maintenant le bouton secondaire enfoncé.

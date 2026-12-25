---
title: Réglages
---

Ouvrez les **Réglages** avec la roue dentée de l’accueil ou depuis le menu Butterfly d’un document. Recherchez un réglage par son nom dans le champ de recherche. De nombreuses pages de réglages permettent de rétablir les valeurs par défaut de la rubrique.

## Général et personnalisation

**Général** affiche la version actuelle et des liens vers les notes de version, l’assistance, le code source et les informations sur le projet. **Personnalisation** permet de régler le thème, le style, la langue, la densité de l’interface, le contraste élevé et, si possible, la barre de titre native.

Utilisez **Copier les informations du système** pour copier la version de Butterfly, les renseignements disponibles sur l’appareil et le système d’exploitation, ainsi que la mémoire vive détectée. L’option **Signaler un bug** permet de vérifier ces renseignements et de décider de les inclure ou non dans le formulaire GitHub. Le champ **Relevant log output** contient les informations système, l’erreur actuelle et la trace d’appels si disponibles, ainsi que trois avertissements ou erreurs au maximum parmi ceux des cinq dernières minutes. Les entrées longues sont abrégées. Retirez les informations privées de l’aperçu avant d’ouvrir GitHub. Le lien transmet les renseignements inclus à Linwood et à GitHub.

## Comportements

Choisissez entre l’enregistrement automatique immédiat ou différé, le maintien d’un bouton d’enregistrement visible et l’enregistrement manuel. Si vous optez pour l’enregistrement automatique différé, réglez aussi le délai ici. Choisissez également ce qui s’ouvre au démarrage et si l’application démarre en plein écran.

La page **États du document** de la rubrique Comportements détermine les réglages de l’éditeur conservés entre les sessions. Butterfly peut mémoriser la page actuelle, la position de la caméra, les verrouillages, l’outil sélectionné et l’état du navigateur, des calques et des zones. Ces préférences d’affichage et de modification sont indépendantes du contenu du document.

Le **cadrage automatique des miniatures** détermine quelle partie de la dernière page active capture l’option **Mettre à jour la vignette à la fermeture**. L’option par défaut, **Contenu de la page entière**, fait tenir tout le contenu visible dans la miniature. Choisissez **Dernière vue** pour capturer la partie visible au moment de la fermeture. Les mises à jour automatiques sont activées pour les nouveaux documents. Capturer manuellement une miniature les désactive pour ce document.

Les **options de collaboration** règlent le comportement initial de la barre d’outils, de la page, de la zone, des curseurs et des aperçus en direct pour les nouvelles [sessions de collaboration](../collaboration/#collaboration-options).

D’autres réglages de comportement concernent la navigation sur la toile, le rendu et le placement des éléments importés. Par exemple, **Répartir sur plusieurs pages** s’applique aux imports paginés et **Échelle de l’image** détermine la taille des images importées.

### Taille du cache des images

Sous **Réglages → Comportements → Taille du cache des images**, limitez la mémoire que Butterfly consacre au cache des images **par document ouvert**. Un cache plus grand peut fluidifier le défilement dans les notes riches en images.

Par défaut, le mode **Automatique** détermine la limite d’après la mémoire vive indiquée par l’appareil. Cette valeur peut être légèrement inférieure à la capacité annoncée.

| Mémoire vive habituelle de l’appareil | Mémoire vive détectée   | Limite automatique par document |
| ------------------------------------- | ----------------------- | ------------------------------: |
| 4 Go ou moins                         | Moins de 5 Gio          |                         128 Mio |
| 6 Go                                  | De 5 à moins de 7 Gio   |                         192 Mio |
| 8 Go                                  | De 7 à moins de 10 Gio  |                         256 Mio |
| 12 Go                                 | De 10 à moins de 14 Gio |                         384 Mio |
| 16 Go ou plus                         | 14 Gio ou plus          |                         512 Mio |

Si Butterfly ne détecte pas la mémoire vive de l’appareil, la limite est de 128 Mio.

Pour définir votre propre limite, déplacez le curseur ou saisissez une valeur précise en Mio. L’option **Plage étendue** permet d’atteindre des valeurs plus élevées avec le curseur sans modifier la sélection actuelle. Choisissez **Automatique** pour rétablir la limite recommandée, puis **Enregistrer**.

## Saisie et affichage {#inputs-and-view}

La rubrique **Périphériques de saisie** comporte des pages pour la souris, le tactile, le clavier et le stylet. Configurez l’activation des outils et les actions du document, ajustez la sensibilité et vérifiez les événements de saisie avec le test du pointeur. Pour plus de détails, consultez [Raccourcis](../shortcuts/) et [Prise en charge du stylet](../stylus-support/).

La rubrique **Vue** régit les commandes de zoom, le panneau des propriétés, la position et la taille de la barre d’outils, la barre de navigation et les aperçus du navigateur. Sa section Accueil détermine l’affichage des miniatures et des extensions de fichiers. Ces réglages s’appliquent à tous les documents. L’[onglet Caméra des utilitaires](../utilities/#camera) modifie la vue du document actuel.

Les **commandes de caméra** peuvent être **temporaires sur mobile** (par défaut), **masquées**, **temporaires** ou **toujours visibles**. Les commandes temporaires apparaissent lors d’un zoom ou d’une rotation et disparaissent après cinq secondes d’inactivité. Elles restent visibles tant que vous les utilisez ou modifiez une valeur. Le mode temporaire sur mobile laisse les commandes toujours visibles sur les grands écrans. Réglez séparément leur position, leur disposition et l’affichage de la rotation dans la rubrique Vue.

## Données et connexions {#data-and-connections}

La rubrique **Données** regroupe les sauvegardes, le dossier de données, la gestion des modèles et packs, l’exportation de fichiers et les commandes d’importation, d’exportation ou de réinitialisation des réglages. Avant de changer le dossier de données, consultez [Stockage](../storage/#data-directory) pour savoir où Butterfly conserve les documents et les ressources réutilisables.

La rubrique **Connexions** gère le stockage externe sur les plateformes natives compatibles. Ajoutez une connexion, choisissez la connexion par défaut ou ouvrez une connexion pour la gérer. Consultez [Stockage distant](../storage/#remote) pour configurer WebDAV et comprendre la synchronisation hors ligne. Les connexions sont indisponibles dans l’application web.

## Expériences et journaux

La rubrique **Expériences** propose des fonctionnalités facultatives qui peuvent évoluer, comme la [collaboration](../collaboration/). Les **journaux** fournissent des données de diagnostic pour analyser un problème ou signaler un bogue.

---
title: Stockage
sidebar_position: 2
---

Butterfly propose plusieurs façons de stocker vos notes.
Vous pouvez les enregistrer sur votre appareil ou dans le cloud (WebDAV).

## Répertoire des données {#data-directory}

Le répertoire de données contient les documents, les modèles et les packs.
Sur ordinateur, il se trouve dans `
/Documents/Linwood/Butterfly`.
Sur mobile, c'est dans `getExternalFilesDir(null)/Linwood/Butterfly`.
Vous pouvez aussi le modifier sous [Paramètres → Données](../settings/#data-and-connections).

Dans ce répertoire, vous trouverez un dossier `Documents`, `Templates` et `Packs`.

Si vous modifiez **Paramètres → Données → Dossier de données**, les données existantes de l’application sont déplacées vers le nouveau dossier. Pour parcourir d’autres dossiers tout en conservant ce dossier, ajoutez des connexions locales.

## Connexions locales {#local}

Dans l’application native, ouvrez **Paramètres → Connexions → Ajouter une connexion → Locale**.
Choisissez un nom et un dossier de base, puis sélectionnez **Créer**. Ajoutez une connexion pour chaque emplacement de stockage à parcourir. Dans la vue des fichiers, utilisez **Sources** pour passer du stockage par défaut à vos connexions et inversement. Vous pouvez aussi choisir une connexion par défaut dans les paramètres.

Par défaut, une connexion dont le dossier de base est `/mnt/data/notes` enregistre les notes dans `/mnt/data/notes/Documents`, les modèles dans `/mnt/data/notes/Templates` et les packs dans `/mnt/data/notes/Packs`. Ouvrez **Avancé** pour modifier ces dossiers :

| Répertoire des documents                              | Emplacement des notes                            |
| ----------------------------------------------------- | ------------------------------------------------ |
| Vide                                                  | Dossier Documents désactivé pour cette connexion |
| `Documents` (Par défaut)           | `/mnt/data/notes/Documents`                      |
| `myfolder`                                            | `/mnt/data/notes/myfolder`                       |
| `.`                                                   | Directement dans `/mnt/data/notes`               |
| `/mnt/other/notes` (chemin absolu) | `/mnt/other/notes`                               |

Les mêmes règles s’appliquent aux champs des dossiers de modèles et de packs. Un champ vide désactive ce type de dossier pour la connexion sans créer de dossier de remplacement. Utilisez `.` pour enregistrer les fichiers directement dans le dossier de base.
Si vous laissez le dossier de base vide, indiquez un chemin absolu pour chaque dossier activé.
Choisir un dossier en autorise l’accès. Les fichiers qu’il contient déjà ne sont ni importés ni déplacés. Les connexions existantes conservent leur arborescence de dossiers.

Les chemins **dans la vue des fichiers** sont relatifs au dossier Documents de la source sélectionnée. Par exemple, `/myfolder/note.bfly` dans une connexion dont le dossier Documents est `/mnt/data/notes` correspond à `/mnt/data/notes/myfolder/note.bfly` sur le disque.
Ne saisissez pas le chemin complet sur l’appareil dans la vue des fichiers ni dans le champ du dossier de notes d’un modèle.
Saisissez les chemins de l’appareil dans les paramètres des dossiers de la connexion.

### Ouvrir et supprimer des connexions

Pour une note ouverte depuis une connexion, la mention `@connection_name` après le chemin indique sa provenance. Une note `.bfly` ou `.tbfly` ouverte depuis le gestionnaire de fichiers de l’appareil utilise son chemin sur l’appareil et s’enregistre dans le même fichier. Aucun nom de connexion n’est nécessaire. Lorsque vous importez d’autres formats, une nouvelle note Butterfly est créée à l’enregistrement.

La suppression d’une connexion efface uniquement sa configuration dans Butterfly. Les notes, modèles et packs des dossiers connectés ne sont ni supprimés ni déplacés. Ajoutez à nouveau la connexion pour y accéder. Si vous supprimez la connexion d’un document ouvert, vous ne pouvez plus l’y enregistrer. Rétablissez la connexion ou exportez la note vers un autre dossier.

## Web {#web}

Les données de l'application sont stockées dans votre navigateur. Il est stocké dans un stockage local.
Ouvrez les outils de développement dans votre navigateur et vous verrez les données.

## Plateformes indigènes

Par défaut, l’application enregistre les données dans le sous-dossier « Linwood/Butterfly » de votre dossier Documents. Ce dossier est créé lors du premier enregistrement. Ce dossier peut être modifié dans les paramètres.

## Stockage à distance {#remote}

:::note

Cette fonctionnalité n'est pas disponible sur le Web.

:::

Vous pouvez stocker les données de l’application sur un serveur distant. Ceci est utile si vous voulez partager les données avec d'autres personnes ou si vous avez plusieurs ordinateurs. Actuellement, seul le protocole `WebDAV` est pris en charge.

Pour ajouter un serveur distant, ouvrez [Paramètres → Connexions](../settings/#data-and-connections) et ajoutez une connexion.
Ajoute l'URL du serveur distant et le nom d'utilisateur et le mot de passe. Ensuite, vous pouvez spécifier le dossier où les données sont stockées.

Pour obtenir l’URL WebDAV, consultez la documentation.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (exemple : `https://nextcloud.example.com/remote.php/dav/files/username/`, en remplaçant `username` et `nextcloud.example.com` par les valeurs appropriées)

### Instructions pour Nextcloud

#### Obtenir l’URL

1. Ouvrez `Fichiers`.
  ![](@assets/img/webDAV/URLstep1.png)
2. Cliquez sur `Paramètres des fichiers` en bas de la barre latérale.
  ![](@assets/img/webDAV/URLstep2.png)
3. Descendez jusqu’à la section `WebDAV` et copiez l’URL complète.
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Revenez dans Butterfly et collez l’adresse dans le champ URL.
  ![](@assets/img/webDAV/URLstep5.png)

#### Obtenir le mot de passe et le nom d’utilisateur

1. Cliquez sur votre photo de profil dans le coin de l’écran pour accéder à votre compte Nextcloud.
2. Sélectionnez `Paramètres`.
  ![](@assets/img/webDAV/Name1.png)
3. Dans l’onglet Sécurité, descendez jusqu’à `Appareils et sessions`.
4. Saisissez le nom de votre choix dans le champ du nom de l’application.
   - Un nom comme « Connexion Butterfly » permet de l’identifier facilement.
5. Cliquez sur `Créer un mot de passe d’application`.
  ![](@assets/img/webDAV/Name2.png)
6. Après authentification, copiez le nom d’utilisateur associé au mot de passe d’application et collez-le dans le champ Nom d’utilisateur de Butterfly.
  ![](@assets/img/webDAV/Name3.png)
7. Copiez ensuite le mot de passe et collez-le dans le champ Mot de passe de Butterfly.
  ![](@assets/img/webDAV/Name4.png)

#### Finaliser la configuration de la connexion

Cliquez ensuite sur `Se connecter`.

Si la connexion réussit, de nouveaux champs apparaissent en bas de la fenêtre.
![Deux nouveaux champs apparaissent en bas de la fenêtre](@assets/img/webDAV/Directory1.jpg)

Saisissez le nom de votre choix pour cette connexion dans le champ `Nom`.

Dans `Répertoire`, indiquez où Butterfly doit enregistrer les fichiers dans le cloud.

Si vous saisissez `ButterflyDocs` dans `Répertoire`, Butterfly enregistre tous vos fichiers dans le dossier `ButterflyDocs` du cloud.

:::note

- Par précaution, évitez les caractères spéciaux dans les noms de dossiers.
- Si le dossier n’existe pas, Butterfly le crée.
:::

Après avoir indiqué le dossier où Butterfly doit enregistrer les notes, cliquez sur `Créer`.

La configuration est terminée. La synchronisation avec le cloud devrait maintenant fonctionner. 🎉

### Synchronisation hors ligne {#offline}

Cette fonctionnalité vous permet de modifier vos fichiers sur des serveurs distants pendant que vous êtes hors ligne.
Ouvrez le menu contextuel sur un fichier ou un dossier et cliquez sur `Sync`. Cela téléchargera le fichier ou le dossier et l'enregistrera localement. Pour synchroniser l'ensemble du répertoire racine, cliquez sur la case à cocher dans la boîte de dialogue de création ou cliquez sur la télécommande dans le paramètre, puis cliquez sur la case à cocher dans la section Gérer .

Il y a quelques limitations :

- Vous ne pouvez pas supprimer un fichier ou un dossier lorsque vous êtes hors ligne.
- Vous ne pouvez pas ajouter, modifier ou supprimer des modèles lorsque vous êtes hors ligne.

## Autres méthodes de stockage

Si vous êtes sur un périphérique natif, vous pouvez également synchroniser le répertoire d'application avec votre plateforme préférée.
Google Drive propose une [application officielle](https://www.google.com/drive/download/) pour Windows. Le Play Store propose aussi des applications non officielles.
Sous Linux, vous pouvez aussi utiliser le stockage distant du système et y placer votre répertoire de données ou ajouter un stockage externe via le bouton d’ajout de connexion.

## Types de fichiers pris en charge {#supported-file-types}

Butterfly peut importer des fichiers SVG, des notes Butterfly (.bfly) et des notes Butterfly brutes (.tbfly).

Pour insérer des fichiers dans un document ou produire des fichiers de sortie, consultez [Importer](../importing/) et [Exporter](../exporting/).

### Note Butterfly (.bfly)

Ce format est recommandé pour enregistrer vos notes.

Il s’agit d’une archive ZIP contenant les données de la note, principalement sous forme de fichiers JSON.
Ces fichiers JSON bruts sont peu lisibles pour un lecteur humain.

### Note Butterfly brute (.tbfly)

Ce format est recommandé pour les logiciels de gestion de versions comme Git.

Ce fichier est au format _JSON_. Ce n’est **pas** une archive ZIP.
Il regroupe toutes les informations de la note dans un seul fichier JSON mis en forme pour faciliter la lecture. Son chargement prend plus de temps que celui d’une note Butterfly standard.

### SVG

Ce type de fichier n’enregistre aucune information sur la note !
À l’importation, Butterfly traite ce fichier comme une seule image.

Utilisez ce format _UNIQUEMENT_ si la note ne doit pas être modifiée dans Butterfly.

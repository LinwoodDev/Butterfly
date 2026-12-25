---
title: Importer depuis Microsoft OneNote
---

:::note
Cette fonctionnalité est disponible à partir de Butterfly 2.6.0-beta.1.
:::

Butterfly peut convertir des sections et des blocs-notes Microsoft OneNote empaquetés en documents Butterfly.

## Types de fichiers pris en charge

Butterfly accepte les formats OneNote suivants.

- `.one` — une section OneNote
- `.onepkg` — un bloc-notes OneNote empaqueté contenant plusieurs sections et groupes de sections

Pour transférer un bloc-notes entier, le format `.onepkg` est généralement le plus pratique. Utilisez `.one` pour transférer une seule section.

Butterfly ne peut pas encore importer directement les fichiers `.onetoc2` isolés ni les archives ZIP téléchargées depuis OneNote pour le web.

:::note
Conservez les fichiers OneNote d’origine jusqu’à ce que vous ayez vérifié le document importé.
L’importation convertit les données et Butterfly ne reproduit pas toujours à l’identique les fonctionnalités de OneNote.
:::

## Exporter depuis l’application de bureau OneNote

Ces instructions concernent l’application de bureau OneNote pour Windows fournie avec Microsoft 365 et les versions de bureau récentes de Microsoft Office.

Avant l’exportation, attendez que OneNote termine la synchronisation du bloc-notes. C’est particulièrement important pour les blocs-notes stockés sur OneDrive ou SharePoint.

### Exporter un bloc-notes entier

1. Ouvrez le bloc-notes dans l’application de bureau OneNote.
2. Sélectionnez **Fichier** en haut à gauche.
3. Sélectionnez **Exporter**.
4. Sous **Exporter l’élément actif**, choisissez **Bloc-notes**.
5. Sous **Sélectionner le format**, choisissez **Package OneNote (`*.onepkg`)**.
6. Sélectionnez **Exporter**.
7. Choisissez un dossier local et nommez le fichier à exporter.
8. Sélectionnez **Enregistrer**.

Vous pouvez maintenant importer le fichier `.onepkg` obtenu dans Butterfly.

Le package contient les sections et groupes de sections du bloc-notes. Butterfly s’appuie sur cette structure pour nommer et organiser les pages importées.

:::note
Les formats disponibles varient selon la version de OneNote. Si **Package OneNote (`*.onepkg`)** n’apparaît pas, exportez chaque section au format `.one` en suivant les étapes ci-dessous.
:::

### Exporter une seule section

1. Ouvrez le bloc-notes dans l’application de bureau OneNote.

2. Sélectionnez la section à exporter.

3. Sélectionnez **Fichier**.

4. Sélectionnez **Exporter**.

5. Sous **Exporter l’élément actif**, choisissez **Section**.

6. Sous **Sélectionner le format**, choisissez **Section OneNote (`*.one`)**.

   Selon la version de OneNote, cette option peut s’appeler **Section OneNote 2010–2016 (`*.one`)**.

7. Sélectionnez **Exporter**.

8. Choisissez un dossier local et nommez la section.

9. Sélectionnez **Enregistrer**.

Répétez ces étapes pour chaque section à transférer dans Butterfly.

L’exportation par section ne conserve pas toute l’arborescence du bloc-notes dans un seul fichier. Chaque fichier `.one` s’importe séparément.

### Éviter le PDF pour l’importation OneNote

OneNote propose aussi des formats d’exportation comme PDF et XPS. Ces formats conservent le rendu des pages sans leur structure OneNote d’origine.

Choisissez `.one` ou `.onepkg` pour que Butterfly convertisse les contenus modifiables tels que le texte, l’écriture manuscrite, les images, les tableaux et les pièces jointes.

N’importez le PDF que si une reproduction visuelle non modifiable des pages OneNote vous suffit.

## Télécharger un bloc-notes depuis OneNote pour le web

Microsoft permet aussi de télécharger un bloc-notes depuis OneNote pour le web.

Cette méthode est actuellement réservée aux blocs-notes stockés sur un compte OneDrive personnel. Elle ne s’applique pas aux comptes OneDrive professionnels ou scolaires ni à SharePoint.

1. Ouvrez OneNote pour le web dans un navigateur.
2. Repérez le bloc-notes dans la liste.
3. Faites un clic droit sur le bloc-notes.
4. Sélectionnez **Exporter le bloc-notes**.
5. Confirmez l’exportation.
6. Attendez la fin du téléchargement.
7. Décompressez l’archive ZIP téléchargée.

Le bloc-notes extrait contient généralement un fichier `.one` par section et un fichier de table des matières `.onetoc2`.

Butterfly ne peut pas encore importer directement l’archive ZIP téléchargée ni le fichier `.onetoc2`. Importez les fichiers de section `.one` un à un.

Pour importer un bloc-notes entier en conservant davantage de son arborescence, privilégiez l’exportation `.onepkg` depuis l’application de bureau Windows lorsqu’elle est disponible.

## Importer le fichier dans Butterfly

1. Ouvrez Butterfly.
2. Ouvrez un document Butterfly ou créez-en un.
3. Ouvrez la boîte de dialogue **Ajouter**.
4. Sélectionnez **OneNote**.
5. Choisissez le fichier `.one` ou `.onepkg` exporté.
6. Attendez que Butterfly lise et convertisse le fichier.
7. Le cas échéant, suivez les instructions concernant les impressions XPS intégrées.
8. Vérifiez les pages importées.

Un fichier `.one` correspond à une section. Un fichier `.onepkg` peut contenir plusieurs sections et groupes de sections.

Butterfly crée une page par page OneNote prise en charge et tente de conserver les éléments suivants.

- Texte et mise en forme de base
- Écriture manuscrite et traits d’encre
- Images
- Tableaux
- Pièces jointes
- Pages de documents imprimés dont les données XPS sont convertibles en PDF

Les noms des sections et des groupes de sections figurent dans les chemins des pages importées dans Butterfly.

## Limites de l’importation

OneNote et Butterfly organisent les documents différemment. L’importation ne garantit donc pas une copie de chaque page fidèle au pixel près ou entièrement modifiable.

Après l’importation, vérifiez en particulier les points suivants.

- Position du texte et retours à la ligne
- Polices absentes de l’appareil utilisé
- Mises en forme complexes
- Tableaux et contenus imbriqués
- Équations et objets OneNote peu courants
- Fichiers intégrés
- Arrière-plans des pages
- Documents imprimés
- Liens internes entre les pages OneNote
- Sections protégées par mot de passe ou chiffrées

Certains objets OneNote inconnus ou non pris en charge peuvent être omis. Des avertissements de l’analyseur peuvent aussi être enregistrés avec le document ou la page importée.

L’importation de blocs-notes volumineux peut prendre du temps. Les blocs-notes riches en images, pièces jointes ou impressions demandent aussi plus de mémoire et d’espace disque.

## Documents imprimés et fichiers XPS

OneNote peut stocker les impressions insérées sous forme de fichiers XPS. Butterfly les affiche comme des éléments PDF et doit donc d’abord convertir les données XPS en PDF.

### Conversion automatique

Dans l’application de bureau, Butterfly tente d’abord d’exécuter la commande suivante.

```text
xpstopdf
```

La conversion automatique exige que `xpstopdf` soit installé et accessible via la variable système `PATH`.

Si la commande est introuvable ou si la conversion échoue, Butterfly ouvre la boîte de dialogue de conversion manuelle.

La version web de Butterfly ne propose pas de conversion XPS automatique.

### Conversion manuelle

Si Butterfly vous demande de convertir manuellement une impression XPS, procédez comme suit.

1. Sélectionnez **Convert manually** (Convertir manuellement).
2. Sélectionnez **Export XPS** (Exporter le fichier XPS).
3. Enregistrez le fichier `.xps` exporté à un emplacement facile à retrouver.
4. Convertissez le fichier XPS en PDF avec une application externe.
5. Revenez dans Butterfly.
6. Sélectionnez **Select converted PDF** (Choisir le PDF converti).
7. Sélectionnez le fichier PDF correspondant.

Butterfly vérifie que le fichier sélectionné semble être un PDF valide avant de poursuivre l’importation.

Si vous annulez la sélection du fichier, vous revenez à la conversion sans annuler toute l’importation OneNote.

Vous disposez également des options suivantes.

- **Skip this file** — ignorer uniquement l’impression en cours
- **Skip all XPS files** — ignorer toutes les impressions XPS restantes et importer le reste du bloc-notes
- **Export XPS again** — enregistrer une autre copie du fichier XPS actuel

Si vous ignorez une impression XPS, Butterfly importe tout de même la page OneNote correspondante et le reste du bloc-notes. Seule l’impression concernée est omise.

:::caution[MuPDF et fichiers XPS de OneNote]
MuPDF ne traite pas correctement les fichiers XPS générés ou intégrés par OneNote.

N’utilisez pas les outils reposant sur MuPDF, notamment `mutool`, pour convertir ces fichiers.
Choisissez un autre convertisseur XPS vers PDF.
:::

Quand plusieurs pages imprimées de OneNote renvoient au même document XPS, Butterfly réutilise le PDF converti sans vous redemander la conversion.

## Dépannage

### L’option OneNote est absente de Butterfly

Vérifiez que votre version de Butterfly prend en charge l’importation OneNote. Les extensions acceptées sont `.one` et `.onepkg`.

### OneNote ne propose pas le format `.onepkg`

Les formats d’exportation dépendent de l’édition de OneNote et de la configuration du compte.

Exportez alors chaque section au format `.one`. Pour un bloc-notes OneDrive personnel, vous pouvez aussi le télécharger depuis OneNote pour le web, décompresser l’archive et importer les fichiers `.one` séparément.

### Butterfly demande `xpstopdf`

Le bloc-notes contient au moins un document imprimé enregistré au format XPS.

Installez `xpstopdf` et vérifiez qu’il est accessible via `PATH`, ou procédez à une conversion manuelle.

### Le PDF converti est refusé

Vérifiez que vous avez sélectionné le PDF issu de la conversion et non le fichier XPS d’origine ou un fichier renommé.

Changer l’extension `.xps` en `.pdf` ne convertit pas le document.

### Une impression manque après l’importation

La conversion XPS a peut-être échoué ou le fichier a été ignoré. Réimportez le bloc-notes et fournissez le PDF converti lorsque Butterfly affiche la boîte de dialogue de conversion.

### Des contenus manquent ou leur mise en forme a changé

L’analyseur OneNote ou le modèle de document de Butterfly ne prend peut-être pas encore cet objet en charge. Conservez le bloc-notes OneNote d’origine pour le comparer au résultat de l’importation.

## Remerciements

Pour importer des fichiers OneNote, Butterfly utilise des interfaces Dart et Flutter basées sur [onenote.rs](https://github.com/msiemens/onenote.rs), un analyseur open source de fichiers Microsoft OneNote écrit en Rust.

Nous remercions tout particulièrement Matthias Siemens et toutes les personnes ayant contribué à `onenote.rs` pour leur travail d’analyse et de mise en œuvre des formats de fichiers OneNote.
C’est grâce à leur projet que Butterfly peut importer directement des fichiers OneNote.

`onenote.rs` est un projet open source indépendant, sans affiliation avec Microsoft ni soutien officiel de sa part.

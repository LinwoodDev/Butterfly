---
title: Collaboration
---

:::caution[🧪 Fonction expérimentale]

Cette fonctionnalité nécessite l’activation d’une option expérimentale. Pour en savoir plus, cliquez [ici](/community/nightly#experiments).
Tout ce qui figure dans cette section est susceptible de changer.

:::

## Introduction

Butterfly prend en charge la collaboration depuis la version bêta 2.0. Cela signifie que vous pouvez modifier le même fichier avec plusieurs personnes en même temps. C'est utile lorsque vous souhaitez travailler ensemble sur un document.

## Options de collaboration

Ouvrez les **Options de collaboration** dans **Paramètres → Comportements** ou utilisez le bouton en forme d’engrenage lorsque vous démarrez, rejoignez ou consultez une session de collaboration. Choisissez **Enregistrer par défaut** pour appliquer ces réglages aux prochaines sessions ou **Enregistrer pour cette session** pour les appliquer uniquement à la connexion actuelle.

- **Synchroniser la barre d’outils** partage les modifications de la barre d’outils. Cette option est désactivée par défaut.
- **Synchroniser la page actuelle** permet de suivre les changements de page. Cette option est désactivée par défaut pour permettre aux participants de travailler sur des pages différentes. Les modifications s’appliquent toujours à la page sur laquelle elles ont été effectuées.
- **Synchroniser la zone actuelle** permet de suivre les changements de zone si l’option **Synchroniser la page actuelle** est activée. Cette option est désactivée par défaut.
- **Afficher les curseurs des collaborateurs** et **Afficher les aperçus en direct** déterminent les activités des autres participants visibles sur la page actuelle. Les deux options sont activées par défaut. Masquer les aperçus en direct peut améliorer les performances sur les appareils plus lents.

Pour synchroniser la barre d’outils, la page ou la zone, l’expéditeur et le destinataire doivent tous deux activer l’option correspondante. Les réglages propres à la session expirent à la déconnexion.

## Swamp

Swamp est un protocole qui permet de partager un document avec d’autres personnes via un serveur distant. C’est utile lorsque vous ne partagez pas le même réseau. Le serveur relaie la connexion sans pouvoir lire les données, qui sont chiffrées de bout en bout.

### Configurer Swamp

Créez un serveur Swamp depuis le [site de Swamp](https://swamp.linwood.dev).
Saisissez l’URL du serveur dans la vue de collaboration. L’URL doit ressembler à `wss://example.com` ou `ws://example.com`. La version web accepte uniquement les connexions sécurisées. Vérifiez également que le serveur est accessible depuis Internet.

Cliquez sur `Démarrer` pour lancer le serveur. Utilisez le lien obtenu pour partager le document. Les autres personnes peuvent coller le lien dans la fenêtre de connexion et cliquer sur `Se connecter`. Elles seront alors connectées au serveur et pourront modifier le document.

Lorsque vous cliquez sur **Se connecter** ou ouvrez un lien d’invitation, Butterfly tente de rejoindre la session en tant qu’invité. Si le serveur exige une authentification, Butterfly ouvre une boîte de dialogue pour vous demander votre jeton d’accès.

Pour héberger une session, un jeton autorisant la création de salles peut être nécessaire. Pour exiger un jeton de l’hôte tout en autorisant les invités, configurez une source d’authentification et définissez `SWAMP_AUTH_REQUIRE_CONNECTION=false` et `SWAMP_AUTH_REQUIRE_CREATE=true`. Consultez les [paramètres d’authentification de Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Cochez **Mémoriser le jeton pour ce serveur** pour conserver le jeton dans un espace sécurisé une fois la connexion établie. Butterfly mémorise séparément les jetons d’hébergement et de participation. Pour effacer un jeton, décochez la case lors de votre prochaine connexion avec ce jeton. Les liens d’invitation ne contiennent aucun jeton d’accès.

## WebSocket

Butterfly utilise un serveur WebSocket hébergé sur votre ordinateur. Ce serveur doit être accessible depuis internet ou depuis votre réseau local. Le client se connectera sur ce serveur. Le serveur synchronise toutes les modifications et tous les événements avec tous les clients.

### Configuration du serveur

:::note

Cette fonctionnalité de serveur n'est pas disponible dans la version web.

:::

Tout d'abord, activez la collaboration expérimentale dans les paramètres. Ouvrez ensuite le document à partager. Cliquez sur le bouton de partage en haut à gauche, à droite du titre. Cela ouvrira une boîte de dialogue. Cliquez sur `Début`.

Par défaut, le serveur écoute sur le port `28005` de toutes les interfaces. Vous pouvez changer cela dans la boîte de dialogue. Vous devez vous assurer que ce serveur est accessible au client.
Dans le réseau local, cela devrait fonctionner sans problème. Si vous souhaitez accéder au serveur depuis internet, vous devez rediriger le port sur votre routeur. Vous pouvez trouver plus d'informations à ce sujet [ici](https://fr.wikipedia.org/wiki/Redirection_de_port).

Si vous ne pouvez pas rediriger le port, vous pouvez utiliser un service comme [ngrok](https://ngrok.com/). Cela va créer un tunnel vers votre serveur local. C'est utile si vous voulez partager le document avec d'autres personnes.

Pour ngrok, la commande ressemblerait à ceci :

```bash
ngrok http 28005
```

### Se connecter au serveur

Vous devez maintenant vous connecter au serveur. Pour ce faire, allez à la page d'accueil et cliquez sur le bouton "plus" comme si vous alliez créer un nouveau document. Là, vous verrez un nouvel élément de menu appelé `Connecter`.

Cliquez dessus et vous verrez une boîte de dialogue. Saisissez ici l’URL de connexion.
Sur le même réseau, vous pouvez utiliser l’adresse IP locale de l’ordinateur qui héberge le serveur.
L’URL doit avoir le format suivant : `ws://{ip}:28005`. Remplacez `{ip}` par l’adresse IP de l’ordinateur. Pour trouver l’adresse IP, utilisez la commande `ipconfig` sous Windows ou `ifconfig` sous Linux. Sur Android, l’adresse IP se trouve dans les paramètres Wi-Fi.

Si vous êtes sur des réseaux différents, utilisez l’adresse IP publique de l’ordinateur. Pour la trouver, recherchez `quelle est mon IP` dans votre moteur de recherche préféré. L’URL reprend le format précédent avec l’adresse IP publique.

Avec ngrok, la configuration est légèrement différente. Remplacez `https` par `wss` et ajoutez le port `:28005` à la fin. L’URL doit avoir le format suivant : `wss://{random}:28005`. Remplacez la partie aléatoire par celle que fournit ngrok.

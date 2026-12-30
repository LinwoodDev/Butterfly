---
title: Intégrer
---

Intégrer est un moyen simple d'inclure l'application dans votre site Web.
Ajoute le code suivant à ton site web :

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Options

| Option     | Type de texte                                                                                  | Par défaut | Description                                                                                                                                                                                  |
| ---------- | ---------------------------------------------------------------------------------------------- | ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Booléen (true, false)                                                       | true       | Activer la sauvegarde. Si désactivé, seul un bouton de sortie sera affiché                                                                                                   |
| editable   | Booléen (true, false)                                                       | true       | Activer l'édition. Si désactivé, le document sera en lecture seule                                                                                                           |
| fullScreen | Chaîne de caractères (enabled, layoutOnly, startInLayout, forced, disabled) | enabled    | Configure le comportement du mode plein écran. L’application intégrée ne passe jamais automatiquement en plein écran dans le navigateur ou le système.       |
| language   | String (..., system, user)  | user       | Langue du document. Si le système, la langue sera détectée à partir du navigateur. Si l'utilisateur, la langue sera définie à la préférence des utilisateurs |
| fileName   | Chaîne de caractères                                                                           |            | Affiche ce nom de fichier dans le titre de l’application intégrée. Seul l’affichage change. Les métadonnées du document restent intactes.    |

### Modes plein écran

| Valeur        | Disposition initiale | Bascule | Plein écran du navigateur ou du système |
| ------------- | -------------------- | ------- | --------------------------------------- |
| enabled       | Normale              | Oui     | Sur activation par l’utilisateur        |
| layoutOnly    | Normale              | Oui     | Jamais                                  |
| startInLayout | Plein écran          | Oui     | Jamais                                  |
| forced        | Plein écran          | Non     | Jamais                                  |
| disabled      | Normale              | Non     | Jamais                                  |

## Échange de messages

L’application intégrée utilise les événements `postMessage` du navigateur. Seule la fenêtre parente directe peut envoyer des commandes. Butterfly fixe l’origine HTTP(S) de la fenêtre parente à partir du référent ou, à défaut de référent HTTP(S), de la première commande reconnue de la fenêtre parente.
Les messages provenant d’autres fenêtres ou dont l’origine a changé sont ignorés.

Si le navigateur omet le référent, envoyez une commande telle que `getViewState` après le chargement de l’éditeur pour activer les notifications. Un panneau Joplin chargé depuis un fichier peut aussi avoir une origine opaque, indiquée par `"null"`. Butterfly n’accepte cette origine que si aucune origine HTTP(S) n’a été fixée. Dans ce cas, les réponses, y compris les données du document, sont envoyées à la fenêtre parente directe avec `*` comme origine cible, car le navigateur ne peut pas cibler une origine opaque par son nom.

Envoyez des messages à l’iframe avec `iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly répond à la fenêtre parente avec des messages au même format :
`{ type: string, message?: unknown }`.

L’[exemple d’intégration](/community/embed-example/) montre une page qui envoie des messages à l’iframe et reçoit ses réponses.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed?save=true&editable=true&fileName=Example.bfly"
  width="100%"
  height="500"
></iframe>

<script>
  const butterflyOrigin = 'https://web.butterfly.linwood.dev';
  const butterfly = document.querySelector('#butterfly');

  function sendToButterfly(type, message) {
    butterfly.contentWindow.postMessage({ type, message }, butterflyOrigin);
  }

  window.addEventListener('message', (event) => {
    if (
      event.origin !== butterflyOrigin ||
      event.source !== butterfly.contentWindow
    ) {
      return;
    }

    const { type, message } = event.data ?? {};

    if (type === 'save') {
      const documentBytes = Array.from(message);
      console.log('Save requested by the embed', documentBytes);
    }

    if (type === 'exit') {
      const documentBytes = Array.from(message);
      console.log('Exit requested by the embed', documentBytes);
    }

    if (type === 'change') {
      console.log('Document changed', message);
    }

    if (type === 'getData') {
      console.log('Current document bytes', message);
    }

    if (type === 'getThumbnail') {
      // null means that the document has no captured thumbnail.
      console.log('Captured thumbnail', message);
    }

    if (type === 'render') {
      const image = new Image();
      image.src = `data:image/png;base64,${message}`;
      document.body.append(image);
    }

    if (type === 'renderSVG') {
      const preview = document.createElement('div');
      preview.innerHTML = message;
      document.body.append(preview);
    }
  });

  butterfly.addEventListener('load', () => {
    sendToButterfly('getData');

    // Omit camera and size fields to render the current visible canvas view.
    sendToButterfly('render', {
      renderBackground: true,
    });

    // Set the camera explicitly to render from the document origin instead.
    sendToButterfly('render', {
      x: 0,
      y: 0,
      width: 600,
      height: 400,
      scale: 1,
      rotation: 0,
      padding: { top: 0, right: 0, bottom: 0, left: 0 },
      renderBackground: true,
    });
  });
</script>
```

Pour charger les octets du document dans l’application intégrée, envoyez un tableau d’octets.

```javascript
sendToButterfly('setData', documentBytes);
```

La vue est indépendante des octets du document. Pour enregistrer et restaurer la même vue de la caméra, appelez `getViewState` et conservez la réponse avec les octets. Au chargement du document, transmettez les deux à `setData` :

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Si vous envoyez les deux dans un seul message `setData`, la vue s’applique après le chargement du document de remplacement. Pour déplacer la vue intégrée actuelle sans remplacer son document, utilisez `setViewState`.

Pour remplacer le document par un document vierge sans recharger l’iframe, envoyez l’un des messages suivants.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Évènements

Écoutez les événements avec `window.addEventListener('message', ...)`.

### save

> L’événement `save` est émis lorsque vous cliquez sur le bouton d’enregistrement.

Paramètres:

- `message` (type `List<int>`) contient les données du document.

### exit

> L’événement `exit` est émis lorsque vous cliquez sur le bouton de sortie.

Paramètres:

- `message` (type `List<int>`) contient les données du document.

### change

> L’événement `change` est émis lorsque vous modifiez le document.

Paramètres:

- `message` (type `List<int>`) contient les données du document.

### viewChange

> L’événement `viewChange` est émis après une modification de la position de la caméra, du zoom ou de la rotation. Pendant les déplacements, les événements sont regroupés et émis après une courte pause.

Paramètres:

- `message` (type `Object`) : `{ x, y, zoom, rotation }` pour la vue actuelle.

## Méthodes

Appelez les méthodes avec `iframe.contentWindow.postMessage(...)`. Les méthodes qui renvoient des données envoient un autre message avec le même `type`.

### getData

> La méthode `getData` renvoie les données du document.

Aucun paramètre.
Renvoie: `List<int>`

### getViewState

> La méthode `getViewState` renvoie la vue actuelle de la caméra.

Aucun paramètre.
Renvoie: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> La méthode `setViewState` déplace la caméra sans modifier le document.

Paramètres:

- `viewState` (type `Object`) : `{ x, y, zoom, rotation }`. Tous les champs sont obligatoires et doivent contenir des nombres finis. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> La méthode `getThumbnail` renvoie la miniature enregistrée du document sans effectuer le rendu du canevas.

Passez `"png"` ou `{ format: "png" }` pour obtenir un PNG encodé en Base64. Passez `"svg"` ou `{ format: "svg" }` pour obtenir un SVG contenant le PNG capturé.
Le SVG contient une image matricielle, sans conversion en tracé vectoriel. Si aucune miniature du document n’a été enregistrée, la réponse est `null`. Pour exporter la vue actuelle du canevas, utilisez `render` ou `renderSVG`.

Renvoie: `String | null`

### setData

> La méthode `setData` remplace le document ou crée un document vierge si vous passez `null`.

Paramètres:

- `data` (type `List<int> | { data: List<int>, viewState?: Object } | null`) : les octets du document, un objet contenant les octets et éventuellement une vue de la caméra, ou `null` pour réinitialiser le document. Un état de vue non valide renvoie un message `error` et conserve le document actuel.

### reset

> La méthode `reset` remplace le document actuel par un nouveau document vierge.

Aucun paramètre.

### render

> La méthode `render` produit une image PNG du document.

Tous les paramètres sont facultatifs. Sans paramètres de caméra ni de taille, Butterfly exporte la partie visible du canevas. Pour exporter depuis l’origine du document, indiquez `x: 0`, `y: 0`, `scale: 1` et `rotation: 0` avec la taille de sortie souhaitée.

Les marges augmentent les dimensions de sortie. La largeur finale est `width + left + right` et la hauteur finale `height + top + bottom`.

Pour `render` comme pour `renderSVG`, fournissez des nombres finis pour les paramètres de la caméra, les dimensions et les marges intérieures. La largeur, la hauteur et le facteur d’échelle doivent être supérieurs à zéro.
En cas d’options non valides ou d’échec du rendu, un événement `error` est renvoyé. Le champ `message.method` identifie la commande et `message.message` décrit le problème.

Paramètres:

| Paramètre          | Type      | Par défaut                      | Description                                                                                   |
| ------------------ | --------- | ------------------------------- | --------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordonnée x de la vue actuelle | Position horizontale de la vue exportée dans le document.                     |
| `y`                | `Number`  | Coordonnée y de la vue actuelle | Position verticale de la vue exportée dans le document.                       |
| `width`            | `Number`  | Largeur de la zone visible      | Largeur de sortie en pixels.                                                  |
| `height`           | `Number`  | Hauteur de la zone visible      | Hauteur de sortie en pixels.                                                  |
| `scale`            | `Number`  | Zoom actuel                     | Zoom de la caméra utilisé pour l’exportation.                                 |
| `rotation`         | `Number`  | Rotation actuelle               | Rotation de la caméra en radians.                                             |
| `padding`          | `Object`  | `0` de chaque côté              | Pixels ajoutés à la sortie par les champs `top`, `right`, `bottom` et `left`. |
| `renderBackground` | `Boolean` | `true`                          | Indique s’il faut inclure l’arrière-plan du document.                         |

Renvoie une valeur de type `String` (image encodée en Base64)

### renderSVG

> La méthode `renderSVG` produit une image SVG du document.

La méthode accepte les mêmes paramètres de vue facultatifs que `render`. Sans ces paramètres, Butterfly exporte la partie visible du canevas. Une transformation identité explicite de la caméra lance l’exportation depuis l’origine du document.

Paramètres:

| Paramètre          | Type      | Par défaut                      | Description                                                                                   |
| ------------------ | --------- | ------------------------------- | --------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordonnée x de la vue actuelle | Position horizontale de la vue exportée dans le document.                     |
| `y`                | `Number`  | Coordonnée y de la vue actuelle | Position verticale de la vue exportée dans le document.                       |
| `width`            | `Number`  | Largeur de la zone visible      | Largeur de sortie en pixels.                                                  |
| `height`           | `Number`  | Hauteur de la zone visible      | Hauteur de sortie en pixels.                                                  |
| `scale`            | `Number`  | Zoom actuel                     | Zoom de la caméra utilisé pour l’exportation.                                 |
| `rotation`         | `Number`  | Rotation actuelle               | Rotation de la caméra en radians.                                             |
| `padding`          | `Object`  | `0` de chaque côté              | Pixels ajoutés à la sortie par les champs `top`, `right`, `bottom` et `left`. |
| `renderBackground` | `Boolean` | `true`                          | Indique s’il faut inclure l’arrière-plan du document.                         |

Renvoie: `String` (SVG)

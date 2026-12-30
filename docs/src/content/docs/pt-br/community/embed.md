---
title: Incorporação
---

Embutir é uma maneira simples de incluir o aplicativo em seu site.
Adicione o seguinte código ao seu site:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Opções

| Alternativa | Tipo                                                                                           | Padrão  | Descrição                                                                                                                                                                          |
| ----------- | ---------------------------------------------------------------------------------------------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save        | Valor booleano (true, false)                                                | true    | Habilitar salvamento. Se desativado, somente um botão de saída será mostrado                                                                                       |
| editable    | Boolean (true, false)                                                       | true    | Habilitar edição. Se desativado, o documento será somente leitura                                                                                                  |
| fullScreen  | Cadeia de caracteres (enabled, layoutOnly, startInLayout, forced, disabled) | enabled | Configure o comportamento do modo de tela cheia. O editor incorporado nunca ativa automaticamente o modo de tela cheia do navegador ou do sistema. |
| language    | String (..., system, user)  | user    | Idioma do documento. Se o sistema, o idioma será detectado do navegador. Se o usuário, o idioma será ajustado para as preferências de usuários     |
| fileName    | Cadeia de caracteres                                                                           |         | Mostra este nome de arquivo no título do editor incorporado. A alteração é apenas visual e não modifica os metadados do documento.                 |

### Modos de tela cheia

| Valor         | Layout inicial | Alternar | Tela cheia do navegador ou sistema |
| ------------- | -------------- | -------- | ---------------------------------- |
| enabled       | Normal         | Sim      | Quando ativado pelo usuário        |
| layoutOnly    | Normal         | Sim      | nunca                              |
| startInLayout | Tela cheia     | Sim      | nunca                              |
| forced        | Tela cheia     | Não      | nunca                              |
| disabled      | Normal         | Não      | nunca                              |

## Troca de mensagens

O editor incorporado usa eventos `postMessage` do navegador. Apenas a janela principal imediata pode enviar comandos. O Butterfly fixa a origem HTTP(S) da janela principal a partir do referenciador ou, se não houver referenciador HTTP(S), do primeiro comando reconhecido dessa janela.
As mensagens de outras janelas ou de origens alteradas são ignoradas.

Se o navegador omitir o referenciador, envie um comando como `getViewState` após o carregamento do editor para ativar as notificações. Um painel do Joplin carregado de um arquivo também pode ter uma origem opaca, indicada como `"null"`. O Butterfly só aceita essa origem se nenhuma origem HTTP(S) estiver fixada. Nesse caso, as respostas, incluindo os dados do documento, são enviadas à janela principal imediata com origem de destino `*`, pois o navegador não consegue identificar uma origem opaca pelo nome.

Envie mensagens para o iframe com `iframe.contentWindow.postMessage({ type, message }, origin)`. O Butterfly envia mensagens de volta à janela principal no mesmo formato: `{ type: string, message?: unknown }`.

Veja no [exemplo de incorporação](/community/embed-example/) uma página funcional que envia e recebe mensagens do iframe.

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

Para carregar os bytes do documento no editor incorporado, envie um vetor de bytes:

```javascript
sendToButterfly('setData', documentBytes);
```

A vista é independente dos bytes do documento. Para salvar e restaurar a mesma vista da câmera, chame `getViewState` e salve a resposta com os bytes. Ao carregar o documento, passe ambos a `setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Enviar ambos em uma mensagem `setData` aplica a vista após o carregamento do novo documento. Use `setViewState` para mover a vista incorporada sem substituir o documento.

Para substituir o documento atual por um novo documento em branco sem recarregar o iframe, envie uma destas mensagens:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Eventos

Use `window.addEventListener('message', ...)` para escutar eventos.

### save

> O evento `save` é emitido quando o usuário clica no botão salvar.

Parâmetros:

- `message` (tipo `List<int>`): dados do documento.

### exit

> O evento `exit` é emitido quando o usuário clica no botão de sair.

Parâmetros:

- `message` (tipo `List<int>`): dados do documento.

### change

> O evento `change` é emitido quando o usuário altera o documento.

Parâmetros:

- `message` (tipo `List<int>`): dados do documento.

### viewChange

> O evento `viewChange` é emitido quando muda a posição da câmera, o zoom ou a rotação. Durante o movimento da vista, os eventos são agrupados e enviados após uma breve pausa.

Parâmetros:

- `message` (tipo `Object`): `{ x, y, zoom, rotation }` da vista atual.

## Métodos

Chame os métodos com `iframe.contentWindow.postMessage(...)`. Os métodos que retornam dados enviam outra mensagem com o mesmo `type`.

### getData

> O método `getData` retorna os dados do documento.

Nenhum parâmetro.
Retorna: `List<int>`

### getViewState

> O método `getViewState` retorna a vista atual da câmera.

Nenhum parâmetro.
Retorna: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> O método `setViewState` move a câmera sem alterar o documento.

Parâmetros:

- `viewState` (tipo `Object`): `{ x, y, zoom, rotation }`. Todos os campos são obrigatórios e devem conter números finitos. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> O método `getThumbnail` retorna a miniatura capturada do documento sem renderizar a tela.

Passe `"png"` ou `{ format: "png" }` para receber um PNG codificado em Base64. Passe `"svg"` ou `{ format: "svg" }` para receber um SVG com o PNG capturado.
O SVG contém uma imagem rasterizada sem conversão para gráficos vetoriais. Se o documento não tiver uma miniatura capturada, a resposta é `null`. Use `render` ou `renderSVG` para exportar a vista atual da tela.

Retorna: `String | null`

### setData

> O método `setData` substitui o documento ou cria um novo documento em branco quando recebe `null`.

Parâmetros:

- `data` (tipo `List<int> | { data: List<int>, viewState?: Object } | null`): bytes do documento, um objeto com os bytes e uma vista opcional da câmera ou `null` para redefinir o documento. Um estado de vista inválido gera uma mensagem `error` e mantém o documento atual.

### reset

> O método `reset` substitui o documento atual por um novo documento em branco.

Nenhum parâmetro.

### render

> O método `render` renderiza o documento em uma imagem png.

Todos os parâmetros são opcionais. Sem parâmetros de câmera ou tamanho, o Butterfly exporta a parte visível da tela. Para exportar a partir da origem do documento, defina `x: 0`, `y: 0`, `scale: 1` e `rotation: 0` com o tamanho de saída desejado.

As margens aumentam o tamanho da saída. A largura final é `width + left + right` e a altura final é `height + top + bottom`.

Em `render` e `renderSVG`, use números finitos para os parâmetros da câmera, dimensões e margens. A largura, a altura e a escala devem ser maiores que zero.
Opções inválidas ou uma falha de renderização geram um evento `error`. `message.method` identifica o comando e `message.message` descreve o problema.

Parâmetros:

| Parâmetro          | tipo      | Padrão                        | Descrição                                                                                             |
| ------------------ | --------- | ----------------------------- | ----------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordenada x da vista atual   | Posição x da vista exportada no documento.                                            |
| `y`                | `Number`  | Coordenada y da vista atual   | Posição y da vista exportada no documento.                                            |
| `width`            | `Number`  | Largura atual da área visível | Largura de saída em pixels.                                                           |
| `height`           | `Number`  | Altura atual da área visível  | Altura de saída em pixels.                                                            |
| `scale`            | `Number`  | Zoom atual                    | Zoom da câmera usado na exportação.                                                   |
| `rotation`         | `Number`  | Rotação atual                 | Rotação da câmera em radianos.                                                        |
| `padding`          | `Object`  | `0` em todos os lados         | Pixels adicionais na saída, definidos pelos campos `top`, `right`, `bottom` e `left`. |
| `renderBackground` | `Boolean` | `true`                        | Indica se o fundo do documento deve ser incluído.                                     |

Retorna: `String` (imagem codificada em Base64)

### renderSVG

> O método `renderSVG` renderiza o documento em uma imagem svg.

Aceita os mesmos parâmetros opcionais de visualização que `render`. Sem esses parâmetros, é exportada a parte visível da tela. Defina explicitamente a transformação identidade da câmera para exportar a partir da origem do documento.

Parâmetros:

| Parâmetro          | tipo      | Padrão                        | Descrição                                                                                             |
| ------------------ | --------- | ----------------------------- | ----------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Coordenada x da vista atual   | Posição x da vista exportada no documento.                                            |
| `y`                | `Number`  | Coordenada y da vista atual   | Posição y da vista exportada no documento.                                            |
| `width`            | `Number`  | Largura atual da área visível | Largura de saída em pixels.                                                           |
| `height`           | `Number`  | Altura atual da área visível  | Altura de saída em pixels.                                                            |
| `scale`            | `Number`  | Zoom atual                    | Zoom da câmera usado na exportação.                                                   |
| `rotation`         | `Number`  | Rotação atual                 | Rotação da câmera em radianos.                                                        |
| `padding`          | `Object`  | `0` em todos os lados         | Pixels adicionais na saída, definidos pelos campos `top`, `right`, `bottom` e `left`. |
| `renderBackground` | `Boolean` | `true`                        | Indica se o fundo do documento deve ser incluído.                                     |

Retorna: `String` (SVG)

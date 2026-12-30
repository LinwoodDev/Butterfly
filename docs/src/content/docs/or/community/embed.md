---
title: ଏମ୍ବେଡ୍ କରିବା
---

ଏମ୍ବେଡ୍ କରି ଆପଣ ସହଜରେ ନିଜ ୱେବସାଇଟ୍‌ରେ ଆପ୍‌ଟି ଯୋଡ଼ିପାରିବେ।
ନିଜ ୱେବସାଇଟ୍‌ରେ ଏହି କୋଡ୍ ଯୋଡ଼ନ୍ତୁ:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## ବିକଳ୍ପଗୁଡ଼ିକ

| ବିକଳ୍ପ     | ପ୍ରକାର                                                                                        | ଡିଫଲ୍ଟ  | ବିବରଣୀ                                                                                               |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | ---------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true    | ସଞ୍ଚୟ ସକ୍ରିୟ କରନ୍ତୁ। ନିଷ୍କ୍ରିୟ ଥିଲେ କେବଳ ବାହାରିବା ବଟନ୍ ଦିଶିବ                                         |
| editable   | Boolean (true, false)                                                      | true    | ସମ୍ପାଦନା ସକ୍ରିୟ କରନ୍ତୁ। ନିଷ୍କ୍ରିୟ ଥିଲେ ଦସ୍ତାବିଜ କେବଳ ପଢ଼ିପାରିବେ                                      |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled | ପୂରା ସ୍କ୍ରିନ୍‌ର ଆଚରଣ ସେଟ୍ କରନ୍ତୁ। ଏମ୍ବେଡ୍ କେବେ ଆପେ ବ୍ରାଉଜର ବା ସିଷ୍ଟମ୍‌ର ପୂରା ସ୍କ୍ରିନ୍‌ରେ ଖୋଲେ ନାହିଁ  |
| language   | String (..., system, user) | user    | ଦସ୍ତାବିଜର ଭାଷା। system ଥିଲେ ବ୍ରାଉଜରରୁ ଭାଷା ଚିହ୍ନଟ ହେବ। user ଥିଲେ ବ୍ୟବହାରକାରୀଙ୍କ ପସନ୍ଦର ଭାଷା ସେଟ୍ ହେବ |
| fileName   | String                                                                                        |         | ଏମ୍ବେଡ୍ ଶୀର୍ଷକରେ ଏହି ଫାଇଲ୍ ନାମ ଦେଖାନ୍ତୁ। ଏହା କେବଳ ଦେଖାଇବା ପାଇଁ, ଦସ୍ତାବିଜର ମେଟାଡାଟା ବଦଳାଏ ନାହିଁ       |

### ପୂର୍ଣ୍ଣ ସ୍କ୍ରିନ୍ ମୋଡ୍

| ମୂଲ୍ୟ         | ପ୍ରାରମ୍ଭିକ ବିନ୍ୟାସ | ଚାଲୁ ବା ବନ୍ଦ କରନ୍ତୁ | ବ୍ରାଉଜର/ସିଷ୍ଟମ୍‌ର ପୂରା ସ୍କ୍ରିନ୍ |
| ------------- | ------------------ | ------------------- | ------------------------------- |
| enabled       | ସାଧାରଣ             | ହଁ                  | ବ୍ୟବହାରକାରୀ ସକ୍ରିୟ କଲେ          |
| layoutOnly    | ସାଧାରଣ             | ହଁ                  | କେବେ ନୁହେଁ                      |
| startInLayout | ପୂର୍ଣ୍ଣ ସ୍କ୍ରିନ୍   | ହଁ                  | କେବେ ନୁହେଁ                      |
| forced        | ପୂର୍ଣ୍ଣ ସ୍କ୍ରିନ୍   | ନା                  | କେବେ ନୁହେଁ                      |
| disabled      | ସାଧାରଣ             | ନା                  | କେବେ ନୁହେଁ                      |

## ସନ୍ଦେଶ ଆଦାନପ୍ରଦାନ

ଏମ୍ବେଡ୍ ବ୍ରାଉଜରର `postMessage` ଇଭେଣ୍ଟ ବ୍ୟବହାର କରେ। କେବଳ ସିଧାସଳଖ ପ୍ୟାରେଣ୍ଟ ୱିଣ୍ଡୋ
କମାଣ୍ଡ ପଠାଇପାରେ। Butterfly ରେଫରର୍‌ରୁ ପ୍ୟାରେଣ୍ଟର HTTP(S) ଉତ୍ସ ସ୍ଥିର କରେ।
HTTP(S) ରେଫରର୍ ନ ଥିଲେ ପ୍ରଥମ ଚିହ୍ନିତ ପ୍ୟାରେଣ୍ଟ କମାଣ୍ଡରୁ ତାହା ନିଏ।
ଅନ୍ୟ ୱିଣ୍ଡୋ ବା ବଦଳିଥିବା ଉତ୍ସରୁ ଆସିଥିବା ବାର୍ତ୍ତାକୁ ଅଣଦେଖା କରାଯାଏ।

ବ୍ରାଉଜର ରେଫରର୍ ନ ପଠାଇଲେ ସୂଚନା ସକ୍ରିୟ କରିବାକୁ
ସମ୍ପାଦକ ଲୋଡ୍ ହେବା ପରେ `getViewState` ପରି କମାଣ୍ଡ ପଠାନ୍ତୁ। ଫାଇଲ୍ ଆଧାରିତ Joplin ପ୍ୟାନେଲ୍‌ର ଉତ୍ସ ମଧ୍ୟ ଅସ୍ପଷ୍ଟ ହୋଇପାରେ,
ଯାହା `"null"` ଭାବେ ଦିଶେ। କୌଣସି HTTP(S) ଉତ୍ସ ସ୍ଥିର ହୋଇ ନ ଥିଲେ ହିଁ
Butterfly ଏହି ଉତ୍ସ ଗ୍ରହଣ କରେ। ଏପରି ସ୍ଥଳେ ଦସ୍ତାବିଜର ତଥ୍ୟ ସମେତ ଉତ୍ତରଗୁଡ଼ିକ
ଲକ୍ଷ୍ୟ ଉତ୍ସ `*` ସହ ସିଧାସଳଖ ପ୍ୟାରେଣ୍ଟକୁ ଯାଏ,
କାରଣ ବ୍ରାଉଜର ନାମ ଦ୍ୱାରା ଅସ୍ପଷ୍ଟ ଉତ୍ସକୁ ଲକ୍ଷ୍ୟ କରିପାରେ ନାହିଁ।

iframe କୁ ବାର୍ତ୍ତା ପଠାଇବା ପାଇଁ ବ୍ୟବହାର କରନ୍ତୁ
`iframe.contentWindow.postMessage({ type, message }, origin)`। Butterfly ସେହି ଢାଞ୍ଚାରେ
ମୂଳ ୱିଣ୍ଡୋକୁ ବାର୍ତ୍ତା ଫେରାଏ:
`{ type: string, message?: unknown }`।

iframe କୁ ବାର୍ତ୍ତା ପଠାଉଥିବା ଓ ସେଠାରୁ ବାର୍ତ୍ତା ଗ୍ରହଣ କରୁଥିବା
ପୃଷ୍ଠା ଦେଖିବାକୁ [ଏମ୍ବେଡ୍ ଉଦାହରଣ](/community/embed-example/) ଦେଖନ୍ତୁ।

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

ଏମ୍ବେଡ୍‌ରେ ଦସ୍ତାବିଜର ବାଇଟ୍ ଲୋଡ୍ କରିବାକୁ ବାଇଟ୍ ମାନର ଏକ ଆରେ ପଠାନ୍ତୁ:

```javascript
sendToButterfly('setData', documentBytes);
```

ଦୃଶ୍ୟ ଓ ଦସ୍ତାବିଜର ବାଇଟ୍ ଅଲଗା ଥାଏ। ସମାନ କ୍ୟାମେରା ଦୃଶ୍ୟ ସଞ୍ଚୟ କରି ପୁଣି ଫେରାଇବାକୁ
`getViewState` ମାଗନ୍ତୁ ଓ ଉତ୍ତରକୁ ବାଇଟ୍ ସହ ରଖନ୍ତୁ। ଦସ୍ତାବିଜ ଲୋଡ୍ କରିବାବେଳେ
ଉଭୟକୁ `setData` ରେ ଦିଅନ୍ତୁ:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

ଉଭୟକୁ ଗୋଟିଏ `setData` ବାର୍ତ୍ତାରେ ପଠାଇଲେ ନୂଆ ଦସ୍ତାବିଜ ଲୋଡ୍ ହେବା ପରେ
ଦୃଶ୍ୟ ଲାଗୁ ହୁଏ। ଦସ୍ତାବିଜ ନ ବଦଳାଇ ବର୍ତ୍ତମାନ ଏମ୍ବେଡ୍କୁ ଘୁଞ୍ଚାଇବାକୁ
`setViewState` ବ୍ୟବହାର କରନ୍ତୁ।

iframe ପୁଣି ଲୋଡ୍ ନ କରି ବର୍ତ୍ତମାନର ଦସ୍ତାବିଜ ବଦଳରେ ଏକ ନୂଆ ଖାଲି
ଦସ୍ତାବିଜ ଆଣିବାକୁ ଏଥିରୁ ଗୋଟିଏ ବାର୍ତ୍ତା ପଠାନ୍ତୁ:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## ଇଭେଣ୍ଟ

ଇଭେଣ୍ଟ ଗ୍ରହଣ ପାଇଁ `window.addEventListener('message', ...)` ବ୍ୟବହାର କରନ୍ତୁ।

### save

> ସଞ୍ଚୟ ବଟନ୍ କ୍ଲିକ୍ କଲେ `save` ଇଭେଣ୍ଟ ପଠାଯାଏ।

ପାରାମିଟର୍:

- `message` (ପ୍ରକାର `List<int>`): ଦସ୍ତାବିଜର ତଥ୍ୟ।

### exit

> ବାହାରିବା ବଟନ୍ କ୍ଲିକ୍ କଲେ `exit` ଇଭେଣ୍ଟ ପଠାଯାଏ।

ପାରାମିଟର୍:

- `message` (ପ୍ରକାର `List<int>`): ଦସ୍ତାବିଜର ତଥ୍ୟ।

### change

> ଦସ୍ତାବିଜ ବଦଳାଇଲେ `change` ଇଭେଣ୍ଟ ପଠାଯାଏ।

ପାରାମିଟର୍:

- `message` (ପ୍ରକାର `List<int>`): ଦସ୍ତାବିଜର ତଥ୍ୟ।

### viewChange

> କ୍ୟାମେରାର ସ୍ଥିତି, ଜୁମ୍ ବା ଘୂର୍ଣ୍ଣନ ବଦଳିଲେ `viewChange` ଇଭେଣ୍ଟ ପଠାଯାଏ। ଦୃଶ୍ୟ ଘୁଞ୍ଚୁଥିବା ବେଳେ ବାରମ୍ବାର ଇଭେଣ୍ଟ ପଠାଇବା ରୋକାଯାଏ।

ପାରାମିଟର୍:

- `message` (ପ୍ରକାର `Object`): ବର୍ତ୍ତମାନ ଦୃଶ୍ୟ ପାଇଁ `{ x, y, zoom, rotation }`।

## ମେଥଡ୍

`iframe.contentWindow.postMessage(...)` ଦ୍ୱାରା ପଦ୍ଧତି ଡାକନ୍ତୁ। ତଥ୍ୟ ଫେରାଉଥିବା ପଦ୍ଧତିଗୁଡ଼ିକ
ସେହି `type` ସହ ଆଉ ଏକ ବାର୍ତ୍ତା ଫେରାନ୍ତି।

### getData

> `getData` ପଦ୍ଧତି ଦସ୍ତାବିଜର ତଥ୍ୟ ଫେରାଏ।

କୌଣସି ପାରାମିଟର ନାହିଁ।
ଫେରସ୍ତ ମୂଲ୍ୟ: `List<int>`

### getViewState

> `getViewState` ପଦ୍ଧତି ବର୍ତ୍ତମାନର କ୍ୟାମେରା ଦୃଶ୍ୟ ଫେରାଏ।

କୌଣସି ପାରାମିଟର ନାହିଁ।
ଫେରସ୍ତ ମୂଲ୍ୟ: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` ପଦ୍ଧତି ଦସ୍ତାବିଜ ନ ବଦଳାଇ ବର୍ତ୍ତମାନର କ୍ୟାମେରା ଘୁଞ୍ଚାଏ।

ପାରାମିଟର୍:

- `viewState` (ପ୍ରକାର `Object`): `{ x, y, zoom, rotation }`। ସବୁ ଫିଲ୍ଡ ଆବଶ୍ୟକ ଓ ପ୍ରତିଟିରେ ସସୀମ ସଂଖ୍ୟା ଦେବା ଆବଶ୍ୟକ। Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` ପଦ୍ଧତି କ୍ୟାନଭାସ୍ ରେଣ୍ଡର୍ ନ କରି ଦସ୍ତାବିଜର ସଞ୍ଚିତ ଥମ୍ବନେଲ୍ ଫେରାଏ।

Base64 ଏନକୋଡ୍ ହୋଇଥିବା PNG ପାଇବାକୁ `"png"` ବା `{ format: "png" }` ଦିଅନ୍ତୁ। ସଞ୍ଚିତ PNG ଥିବା SVG ପାଇବାକୁ
`"svg"` ବା `{ format: "svg" }` ଦିଅନ୍ତୁ।
SVG ଭିତରେ ରାଷ୍ଟର ଛବି ଥାଏ, ଭେକ୍ଟର ରେଣ୍ଡରିଂ ନୁହେଁ। ଦସ୍ତାବିଜରେ ସଞ୍ଚିତ ଥମ୍ବନେଲ୍ ନ ଥିଲେ
ଉତ୍ତର `null` ହୁଏ। କ୍ୟାନଭାସ୍‌ର ବର୍ତ୍ତମାନ ଦୃଶ୍ୟ ରପ୍ତାନି କରିବାକୁ
`render` ବା `renderSVG` ବ୍ୟବହାର କରନ୍ତୁ।

ଫେରସ୍ତ ମୂଲ୍ୟ: `String | null`

### setData

> `setData` ପଦ୍ଧତି ଦସ୍ତାବିଜ ବଦଳାଏ ବା `null` ଦେଲେ ନୂଆ ଖାଲି ଦସ୍ତାବିଜ ତିଆରି କରେ।

ପାରାମିଟର୍:

- `data` (ପ୍ରକାର `List<int> | { data: List<int>, viewState?: Object } | null`): ଦସ୍ତାବିଜର ବାଇଟ୍, ବାଇଟ୍ ଓ ଇଚ୍ଛାଧୀନ କ୍ୟାମେରା ଦୃଶ୍ୟ ଥିବା ଅବଜେକ୍ଟ ବା ପୁନଃସ୍ଥାପନ ପାଇଁ `null`। ଅବୈଧ ଦୃଶ୍ୟ ସ୍ଥିତି ଦେଲେ `error` ବାର୍ତ୍ତା ମିଳେ ଓ ବର୍ତ୍ତମାନର ଦସ୍ତାବିଜ ଅପରିବର୍ତ୍ତିତ ରହେ।

### reset

> `reset` ପଦ୍ଧତି ବର୍ତ୍ତମାନର ଦସ୍ତାବିଜ ବଦଳରେ ନୂଆ ଖାଲି ଦସ୍ତାବିଜ ଆଣେ।

କୌଣସି ପାରାମିଟର ନାହିଁ।

### render

> `render` ପଦ୍ଧତି ଦସ୍ତାବିଜକୁ PNG ଛବି ଭାବେ ରେଣ୍ଡର୍ କରେ।

ସବୁ ପାରାମିଟର ଇଚ୍ଛାଧୀନ। କ୍ୟାମେରା ବା ଆକାର ପାରାମିଟର ନ ଦେଲେ Butterfly
କ୍ୟାନଭାସ୍‌ର ବର୍ତ୍ତମାନ ଦୃଶ୍ୟ ରପ୍ତାନି କରେ। ଦସ୍ତାବିଜର ମୂଳବିନ୍ଦୁରୁ ରପ୍ତାନି କରିବାକୁ
ଚାହୁଁଥିବା ଆଉଟପୁଟ୍ ଆକାର ସହ `x: 0`, `y: 0`, `scale: 1` ଓ
`rotation: 0` ସେଟ୍ କରନ୍ତୁ।

ପ୍ୟାଡିଂ ଆଉଟପୁଟ୍ ଆକାର ବଢ଼ାଏ। ଶେଷ ପ୍ରସ୍ଥ `width + left + right`
ଓ ଶେଷ ଉଚ୍ଚତା `height + top + bottom` ହୁଏ।

`render` ଓ `renderSVG` ଉଭୟରେ କ୍ୟାମେରା ସେଟିଂସ୍,
ଆକାର ଓ ପ୍ୟାଡିଂ ପାଇଁ ସସୀମ ସଂଖ୍ୟା ଦିଅନ୍ତୁ। ପ୍ରସ୍ଥ, ଉଚ୍ଚତା ଓ ସ୍କେଲ୍ ଶୂନଠାରୁ ଅଧିକ ହେବା ଆବଶ୍ୟକ।
ଅବୈଧ ବିକଳ୍ପ ଦେଲେ ବା ରେଣ୍ଡର୍ ବିଫଳ ହେଲେ `error` ଇଭେଣ୍ଟ ମିଳେ। ଏହାର `message.method` କମାଣ୍ଡକୁ ଚିହ୍ନାଏ
ଓ `message.message` ସମସ୍ୟା ବର୍ଣ୍ଣନା କରେ।

ପାରାମିଟର୍:

| ପାରାମିଟର୍          | ପ୍ରକାର    | ଡିଫଲ୍ଟ                         | ବିବରଣୀ                                                                          |
| ------------------ | --------- | ------------------------------ | ------------------------------------------------------------------------------- |
| `x`                | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟର x             | ଦସ୍ତାବିଜରେ ରପ୍ତାନି ହୋଇଥିବା ଦୃଶ୍ୟର x ସ୍ଥାନାଙ୍କ।                                  |
| `y`                | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟର y             | ଦସ୍ତାବିଜରେ ରପ୍ତାନି ହୋଇଥିବା ଦୃଶ୍ୟର y ସ୍ଥାନାଙ୍କ।                                  |
| `width`            | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟକ୍ଷେତ୍ରର ପ୍ରସ୍ଥ | ଆଉଟପୁଟ୍ ପ୍ରସ୍ଥ ପିକ୍ସେଲ୍‌ରେ।                                                     |
| `height`           | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟକ୍ଷେତ୍ରର ଉଚ୍ଚତା | ଆଉଟପୁଟ୍ ଉଚ୍ଚତା ପିକ୍ସେଲ୍‌ରେ।                                                     |
| `scale`            | `Number`  | ବର୍ତ୍ତମାନ ଜୁମ୍                 | ରପ୍ତାନି ପାଇଁ ବ୍ୟବହୃତ କ୍ୟାମେରା ଜୁମ୍।                                             |
| `rotation`         | `Number`  | ବର୍ତ୍ତମାନ ଘୂର୍ଣ୍ଣନ             | କ୍ୟାମେରା ଘୂର୍ଣ୍ଣନ ରେଡିଆନ୍‌ରେ।                                                   |
| `padding`          | `Object`  | ସବୁ ପଟେ `0`                    | `top`, `right`, `bottom` ଓ `left` ଫିଲ୍ଡ ଦ୍ୱାରା ଯୋଡ଼ା ଅତିରିକ୍ତ ଆଉଟପୁଟ୍ ପିକ୍ସେଲ୍। |
| `renderBackground` | `Boolean` | `true`                         | ଦସ୍ତାବିଜର ପୃଷ୍ଠଭୂମି ସାମିଲ ହେବ କି ନାହିଁ।                                         |

ଫେରାଏ: `String` (Base64 ଏନକୋଡ୍ ହୋଇଥିବା ଛବି)

### renderSVG

> `renderSVG` ପଦ୍ଧତି ଦସ୍ତାବିଜକୁ SVG ଛବି ଭାବେ ରେଣ୍ଡର୍ କରେ।

ଏହା `render` ପରି ସମାନ ଇଚ୍ଛାଧୀନ ଦୃଶ୍ୟ ପାରାମିଟର ଗ୍ରହଣ କରେ। ଏଗୁଡ଼ିକ ଛାଡ଼ିଦେଲେ କ୍ୟାନଭାସ୍‌ର ବର୍ତ୍ତମାନ ଦୃଶ୍ୟ ରପ୍ତାନି ହୁଏ।
କ୍ୟାମେରାକୁ ସ୍ପଷ୍ଟ ଭାବେ ମୂଳ ଅବସ୍ଥାରେ ସେଟ୍ କଲେ
ଦସ୍ତାବିଜର ମୂଳବିନ୍ଦୁରୁ ରପ୍ତାନି ହୁଏ।

ପାରାମିଟର୍:

| ପାରାମିଟର୍          | ପ୍ରକାର    | ଡିଫଲ୍ଟ                         | ବିବରଣୀ                                                                          |
| ------------------ | --------- | ------------------------------ | ------------------------------------------------------------------------------- |
| `x`                | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟର x             | ଦସ୍ତାବିଜରେ ରପ୍ତାନି ହୋଇଥିବା ଦୃଶ୍ୟର x ସ୍ଥାନାଙ୍କ।                                  |
| `y`                | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟର y             | ଦସ୍ତାବିଜରେ ରପ୍ତାନି ହୋଇଥିବା ଦୃଶ୍ୟର y ସ୍ଥାନାଙ୍କ।                                  |
| `width`            | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟକ୍ଷେତ୍ରର ପ୍ରସ୍ଥ | ଆଉଟପୁଟ୍ ପ୍ରସ୍ଥ ପିକ୍ସେଲ୍‌ରେ।                                                     |
| `height`           | `Number`  | ବର୍ତ୍ତମାନ ଦୃଶ୍ୟକ୍ଷେତ୍ରର ଉଚ୍ଚତା | ଆଉଟପୁଟ୍ ଉଚ୍ଚତା ପିକ୍ସେଲ୍‌ରେ।                                                     |
| `scale`            | `Number`  | ବର୍ତ୍ତମାନ ଜୁମ୍                 | ରପ୍ତାନି ପାଇଁ ବ୍ୟବହୃତ କ୍ୟାମେରା ଜୁମ୍।                                             |
| `rotation`         | `Number`  | ବର୍ତ୍ତମାନ ଘୂର୍ଣ୍ଣନ             | କ୍ୟାମେରା ଘୂର୍ଣ୍ଣନ ରେଡିଆନ୍‌ରେ।                                                   |
| `padding`          | `Object`  | ସବୁ ପଟେ `0`                    | `top`, `right`, `bottom` ଓ `left` ଫିଲ୍ଡ ଦ୍ୱାରା ଯୋଡ଼ା ଅତିରିକ୍ତ ଆଉଟପୁଟ୍ ପିକ୍ସେଲ୍। |
| `renderBackground` | `Boolean` | `true`                         | ଦସ୍ତାବିଜର ପୃଷ୍ଠଭୂମି ସାମିଲ ହେବ କି ନାହିଁ।                                         |

ଫେରସ୍ତ ମୂଲ୍ୟ: `String` (SVG)

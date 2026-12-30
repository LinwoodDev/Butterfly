---
title: एम्बेड करना
---

एम्बेड करके आप अपनी वेबसाइट में आसानी से ऐप जोड़ सकते हैं।
अपनी वेबसाइट में नीचे दिया गया कोड जोड़ें।

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## विकल्प

| विकल्प     | प्रकार                                                                                        | डिफ़ॉल्ट | विवरण                                                                                                                                   |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true     | सहेजने की सुविधा चालू करें। इसे बंद करने पर सिर्फ़ बाहर निकलने का बटन दिखेगा।                                                           |
| editable   | Boolean (true, false)                                                      | true     | संपादन की सुविधा चालू करें। इसे बंद करने पर दस्तावेज़ सिर्फ़ पढ़ा जा सकेगा।                                                             |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | फ़ुल स्क्रीन मोड का व्यवहार तय करें। एम्बेड किया गया ऐप कभी भी अपने आप ब्राउज़र या सिस्टम के फ़ुल स्क्रीन मोड में नहीं जाता             |
| language   | String (..., system, user) | user     | दस्तावेज़ की भाषा। system चुनने पर ब्राउज़र की भाषा का पता अपने आप लगाया जाएगा। user चुनने पर उपयोगकर्ता की पसंद की भाषा इस्तेमाल होगी। |
| fileName   | String                                                                                        |          | एम्बेड किए गए ऐप के शीर्षक में यह फ़ाइल नाम दिखाएँ। यह सिर्फ़ दिखने के लिए है। दस्तावेज़ का मेटाडेटा नहीं बदलता।                        |

### फ़ुल स्क्रीन मोड

| मान           | शुरुआती लेआउट | चालू या बंद करें | ब्राउज़र या सिस्टम का फ़ुल स्क्रीन मोड |
| ------------- | ------------- | ---------------- | -------------------------------------- |
| enabled       | सामान्य       | हाँ              | उपयोगकर्ता के चालू करने पर             |
| layoutOnly    | सामान्य       | हाँ              | कभी नहीं                               |
| startInLayout | फ़ुल स्क्रीन  | हाँ              | कभी नहीं                               |
| forced        | फ़ुल स्क्रीन  | नहीं             | कभी नहीं                               |
| disabled      | सामान्य       | नहीं             | कभी नहीं                               |

## संदेश भेजना

एम्बेड किया गया ऐप ब्राउज़र के `postMessage` इवेंट इस्तेमाल करता है। सिर्फ़ ठीक ऊपर की पैरेंट विंडो ही
कमांड भेज सकती है। Butterfly रेफ़रर से पैरेंट का HTTP(S) ओरिजिन तय कर लेता है।
HTTP(S) रेफ़रर न मिलने पर वह पैरेंट से मिले पहले पहचाने गए कमांड का ओरिजिन इस्तेमाल करता है।
दूसरी विंडो या बदले हुए ओरिजिन से आए संदेश अनदेखे किए जाते हैं।

अगर ब्राउज़र रेफ़रर नहीं भेजता, तो सूचनाएँ चालू करने के लिए
एडिटर लोड होते ही `getViewState` जैसा कमांड भेजें। फ़ाइल पर आधारित Joplin पैनल का ओरिजिन
अपारदर्शी भी हो सकता है, जो `"null"` के रूप में दिखता है। Butterfly इस ओरिजिन को तभी स्वीकार करता है
जब कोई HTTP(S) ओरिजिन तय न हो। इस स्थिति में दस्तावेज़ के डेटा सहित जवाब
`*` को लक्ष्य ओरिजिन बनाकर सीधे पैरेंट को भेजे जाते हैं,
क्योंकि ब्राउज़र किसी अपारदर्शी ओरिजिन को नाम से लक्ष्य नहीं बना सकता।

iframe को संदेश भेजने के लिए इसका इस्तेमाल करें:
`iframe.contentWindow.postMessage({ type, message }, origin)`। Butterfly मूल विंडो को इसी प्रारूप में
संदेश वापस भेजता है:
`{ type: string, message?: unknown }`।

iframe को संदेश भेजने और उससे संदेश पाने वाला पेज
देखने के लिए [एम्बेड करने का उदाहरण](/community/embed-example/) खोलें।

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

एम्बेड किए गए ऐप में दस्तावेज़ के बाइट लोड करने के लिए बाइट मानों की एक ऐरे भेजें:

```javascript
sendToButterfly('setData', documentBytes);
```

दृश्य दस्तावेज़ के बाइट से अलग होता है। कैमरे का वही दृश्य सहेजने और वापस लाने के लिए
`getViewState` का अनुरोध करें और उसका जवाब बाइट के साथ सहेजें। दस्तावेज़ लोड करते समय
दोनों को `setData` में दें:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

दोनों को एक ही `setData` संदेश में भेजने पर नया दस्तावेज़ लोड होने के बाद
दृश्य लागू होता है। दस्तावेज़ बदले बिना एम्बेड किए गए ऐप का मौजूदा दृश्य खिसकाने के लिए
`setViewState` इस्तेमाल करें।

iframe दोबारा लोड किए बिना मौजूदा दस्तावेज़ की जगह नया खाली दस्तावेज़ खोलने के लिए
इनमें से कोई एक संदेश भेजें:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## इवेंट

इवेंट सुनने के लिए `window.addEventListener('message', ...)` इस्तेमाल करें।

### save

> उपयोगकर्ता के सहेजें बटन पर क्लिक करने पर `save` इवेंट भेजा जाता है।

पैरामीटर:

- `message` (प्रकार `List<int>`): दस्तावेज़ का डेटा।

### exit

> उपयोगकर्ता के बाहर निकलें बटन पर क्लिक करने पर `exit` इवेंट भेजा जाता है।

पैरामीटर:

- `message` (प्रकार `List<int>`): दस्तावेज़ का डेटा।

### change

> उपयोगकर्ता के दस्तावेज़ में बदलाव करने पर `change` इवेंट भेजा जाता है।

पैरामीटर:

- `message` (प्रकार `List<int>`): दस्तावेज़ का डेटा।

### viewChange

> कैमरे की स्थिति, ज़ूम या घुमाव बदलने के बाद `viewChange` इवेंट भेजा जाता है। दृश्य बदलते समय बार-बार आने वाले इवेंट को डिबाउंस किया जाता है।

पैरामीटर:

- `message` (प्रकार `Object`): मौजूदा दृश्य के लिए `{ x, y, zoom, rotation }`।

## मेथड

मेथड कॉल करने के लिए `iframe.contentWindow.postMessage(...)` इस्तेमाल करें। डेटा लौटाने वाले मेथड
उसी `type` के साथ एक और संदेश भेजते हैं।

### getData

> `getData` मेथड दस्तावेज़ का डेटा लौटाता है।

कोई पैरामीटर नहीं।
लौटाता है: `List<int>`

### getViewState

> `getViewState` मेथड कैमरे का मौजूदा दृश्य लौटाता है।

कोई पैरामीटर नहीं।
लौटाता है: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> `setViewState` मेथड दस्तावेज़ बदले बिना मौजूदा कैमरा खिसकाता है।

पैरामीटर:

- `viewState` (प्रकार `Object`): `{ x, y, zoom, rotation }`। सभी फ़ील्ड ज़रूरी हैं और उनके मान परिमित संख्याएँ होने चाहिए। Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> `getThumbnail` मेथड कैनवस को रेंडर किए बिना दस्तावेज़ का कैप्चर किया गया थंबनेल लौटाता है।

Base64 में एन्कोड की गई PNG पाने के लिए `"png"` या `{ format: "png" }` दें। कैप्चर की गई PNG वाली SVG पाने के लिए
`"svg"` या `{ format: "svg" }` दें।
यह SVG रास्टर इमेज का आवरण है। इसमें वेक्टर रेंडरिंग नहीं होती। अगर दस्तावेज़ में कैप्चर किया गया थंबनेल
नहीं है, तो जवाब `null` होगा। इसके बजाय कैनवस का मौजूदा दृश्य निर्यात करने के लिए
`render` या `renderSVG` इस्तेमाल करें।

लौटाता है: `String | null`

### setData

> `setData` मेथड दस्तावेज़ बदलता है और `null` देने पर नया खाली दस्तावेज़ बनाता है।

पैरामीटर:

- `data` (प्रकार `List<int> | { data: List<int>, viewState?: Object } | null`): दस्तावेज़ के बाइट, बाइट और वैकल्पिक कैमरा दृश्य वाला ऑब्जेक्ट या रीसेट करने के लिए `null`। दृश्य की अमान्य स्थिति पर `error` संदेश लौटता है और मौजूदा दस्तावेज़ वैसा ही रहता है।

### reset

> `reset` मेथड मौजूदा दस्तावेज़ की जगह नया खाली दस्तावेज़ बनाता है।

कोई पैरामीटर नहीं।

### render

> `render` मेथड दस्तावेज़ को PNG इमेज के रूप में रेंडर करता है।

सभी पैरामीटर वैकल्पिक हैं। कैमरे या आकार के पैरामीटर न देने पर Butterfly
कैनवस का अभी दिख रहा दृश्य निर्यात करता है। दस्तावेज़ के मूल बिंदु से निर्यात करने के लिए
आउटपुट के मनचाहे आकार के साथ `x: 0`, `y: 0`, `scale: 1` और `rotation: 0`
सेट करें।

पैडिंग से आउटपुट का आकार बढ़ता है। अंतिम चौड़ाई `width + left + right`
और अंतिम ऊँचाई `height + top + bottom` होती है।

`render` और `renderSVG` दोनों में कैमरा सेटिंग्स,
आयामों और पैडिंग के लिए परिमित संख्याएँ दें। चौड़ाई, ऊँचाई और स्केल शून्य से बड़े होने चाहिए।
विकल्प अमान्य होने या रेंडर विफल होने पर `error` इवेंट लौटता है। इसका `message.method`
कमांड की पहचान बताता है और `message.message` समस्या का वर्णन करता है।

पैरामीटर:

| पैरामीटर           | प्रकार    | डिफ़ॉल्ट                   | विवरण                                                                              |
| ------------------ | --------- | -------------------------- | ---------------------------------------------------------------------------------- |
| `x`                | `Number`  | मौजूदा दृश्य का x          | दस्तावेज़ में निर्यात किए गए दृश्य की x स्थिति।                                    |
| `y`                | `Number`  | मौजूदा दृश्य का y          | दस्तावेज़ में निर्यात किए गए दृश्य की y स्थिति।                                    |
| `width`            | `Number`  | मौजूदा व्यूपोर्ट की चौड़ाई | पिक्सेल में आउटपुट की चौड़ाई।                                                      |
| `height`           | `Number`  | मौजूदा व्यूपोर्ट की ऊँचाई  | पिक्सेल में आउटपुट की ऊँचाई।                                                       |
| `scale`            | `Number`  | मौजूदा ज़ूम                | निर्यात के लिए इस्तेमाल होने वाला कैमरे का ज़ूम।                                   |
| `rotation`         | `Number`  | मौजूदा घुमाव               | रेडियन में कैमरे का घुमाव।                                                         |
| `padding`          | `Object`  | सभी ओर `0`                 | `top`, `right`, `bottom` और `left` फ़ील्ड से आउटपुट में जोड़े गए अतिरिक्त पिक्सेल। |
| `renderBackground` | `Boolean` | `true`                     | दस्तावेज़ की पृष्ठभूमि शामिल करनी है या नहीं।                                      |

लौटाया गया मान: `String` (Base64 में एन्कोड की गई इमेज)

### renderSVG

> `renderSVG` मेथड दस्तावेज़ को SVG इमेज के रूप में रेंडर करता है।

इसमें भी `render` वाले वैकल्पिक दृश्य पैरामीटर इस्तेमाल होते हैं। इन्हें छोड़ने पर कैनवस का मौजूदा दृश्य निर्यात होता है।
कैमरे को स्पष्ट रूप से इकाई रूपांतरण पर सेट करने से निर्यात
दस्तावेज़ के मूल बिंदु से शुरू होता है।

पैरामीटर:

| पैरामीटर           | प्रकार    | डिफ़ॉल्ट                   | विवरण                                                                              |
| ------------------ | --------- | -------------------------- | ---------------------------------------------------------------------------------- |
| `x`                | `Number`  | मौजूदा दृश्य का x          | दस्तावेज़ में निर्यात किए गए दृश्य की x स्थिति।                                    |
| `y`                | `Number`  | मौजूदा दृश्य का y          | दस्तावेज़ में निर्यात किए गए दृश्य की y स्थिति।                                    |
| `width`            | `Number`  | मौजूदा व्यूपोर्ट की चौड़ाई | पिक्सेल में आउटपुट की चौड़ाई।                                                      |
| `height`           | `Number`  | मौजूदा व्यूपोर्ट की ऊँचाई  | पिक्सेल में आउटपुट की ऊँचाई।                                                       |
| `scale`            | `Number`  | मौजूदा ज़ूम                | निर्यात के लिए इस्तेमाल होने वाला कैमरे का ज़ूम।                                   |
| `rotation`         | `Number`  | मौजूदा घुमाव               | रेडियन में कैमरे का घुमाव।                                                         |
| `padding`          | `Object`  | सभी ओर `0`                 | `top`, `right`, `bottom` और `left` फ़ील्ड से आउटपुट में जोड़े गए अतिरिक्त पिक्सेल। |
| `renderBackground` | `Boolean` | `true`                     | दस्तावेज़ की पृष्ठभूमि शामिल करनी है या नहीं।                                      |

लौटाता है: `String` (SVG)

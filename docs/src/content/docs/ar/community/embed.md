---
title: التضمين
---

التضمين طريقة بسيطة لإدراج التطبيق في موقع الويب الخاص بك.
أضف التعليمة البرمجية التالية إلى موقع الويب الخاص بك:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## خيارات

| خيار       | نوع                                                                                           | الافتراضي | الوصف                                                                                                                                                            |
| ---------- | --------------------------------------------------------------------------------------------- | --------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true      | تمكين الحفظ. في حالة التعطيل، سيتم عرض زر الخروج فقط                                                                                             |
| editable   | Boolean (true, false)                                                      | true      | تمكين التحرير. في حالة التعطيل، سيكون المستند للقراءة فقط                                                                                        |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled   | اضبط سلوك وضع ملء الشاشة. لا يدخل المحرر المضمّن تلقائيًا في وضع ملء الشاشة للمتصفح أو النظام                                                    |
| language   | String (..., system, user) | user      | لغة المستند. إذا كانت القيمة system، تُحدَّد اللغة من إعدادات المتصفح. إذا كانت القيمة user، تُستخدم اللغة التي يفضّلها المستخدم |
| fileName   | String                                                                                        |           | اعرض اسم الملف هذا في عنوان المحرر المضمّن. يقتصر أثره على العرض ولا يغيّر البيانات الوصفية للمستند                                              |

### أوضاع ملء الشاشة

| القيمة        | التخطيط الأولي | تبديل | ملء شاشة المتصفح أو النظام  |
| ------------- | -------------- | ----- | --------------------------- |
| enabled       | عادي           | نعم   | عند تفعيله من قِبل المستخدم |
| layoutOnly    | عادي           | نعم   | مطلقًا                      |
| startInLayout | ملء الشاشة     | نعم   | مطلقًا                      |
| forced        | ملء الشاشة     | لا    | مطلقًا                      |
| disabled      | عادي           | لا    | مطلقًا                      |

## تبادل الرسائل

يستخدم المحرر المضمّن أحداث `postMessage` في المتصفح. وحدها النافذة الأم المباشرة تستطيع
إرسال الأوامر. يثبّت Butterfly أصل HTTP(S) للنافذة الأم استنادًا إلى المُحيل أو،
عند غياب مُحيل HTTP(S)، إلى أول أمر يتعرّف عليه من النافذة الأم.
يتجاهل الرسائل الواردة من نوافذ أخرى أو من أصول تغيّرت.

إذا أغفل المتصفح المُحيل، فأرسل أمرًا مثل `getViewState`
فور تحميل المحرر لتفعيل الإشعارات. قد يكون للوحة Joplin المستندة إلى ملف
أصل مبهم أيضًا، يُبلَّغ عنه بالقيمة `"null"`. لا يقبل Butterfly
هذا الأصل إلا في غياب أصل HTTP(S) مثبّت. في هذه الحالة، تُرسل الردود،
بما فيها بيانات المستند، إلى النافذة الأم المباشرة مع تحديد `*` أصلًا مستهدفًا
لأن المتصفح لا يستطيع استهداف أصل مبهم بالاسم.

أرسل الرسائل إلى الإطار المضمّن (iframe) باستخدام
`iframe.contentWindow.postMessage({ type, message }, origin)`. يرسل Butterfly رسائل إلى النافذة الأم
بالبنية نفسها:
`{ type: string, message?: unknown }`.

راجع [مثال التضمين](/community/embed-example/) لتجربة صفحة ترسل رسائل
إلى الإطار المضمّن وتستمع إلى رسائله.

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

لتحميل بايتات المستند في المحرر المضمّن، أرسل مصفوفة بقيم البايتات:

```javascript
sendToButterfly('setData', documentBytes);
```

حالة العرض منفصلة عن بايتات المستند. لحفظ عرض الكاميرا نفسه واستعادته،
استدعِ `getViewState` واحفظ الاستجابة مع البايتات. مرّر
كليهما إلى `setData` عند تحميل المستند:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

عند إرسال كليهما في رسالة `setData` واحدة، يُطبَّق العرض بعد تحميل
المستند البديل. لتحريك العرض المضمّن الحالي دون استبدال مستنده، استخدم
`setViewState` بدلًا من ذلك.

لاستبدال المستند الحالي بمستند فارغ جديد دون إعادة تحميل
الإطار المضمّن، أرسل إحدى هاتين الرسالتين:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## الأحداث

استمع إلى الأحداث باستخدام `window.addEventListener('message', ...)`.

### save

> يصدر الحدث `save` عندما ينقر المستخدم على زر الحفظ.

المعاملات:

- `message` (النوع `List<int>`): بيانات المستند.

### exit

> يصدر الحدث `exit` عندما ينقر المستخدم على زر الخروج.

المعاملات:

- `message` (النوع `List<int>`): بيانات المستند.

### change

> يصدر الحدث `change` عندما يغيّر المستخدم المستند.

المعاملات:

- `message` (النوع `List<int>`): بيانات المستند.

### viewChange

> يصدر الحدث `viewChange` بعد تغيّر موضع الكاميرا أو مستوى التكبير أو زاوية الدوران. أثناء تحرّك العرض، يُؤجَّل إرسال الأحداث المتتالية حتى تهدأ الحركة.

المعاملات:

- `message` (النوع `Object`): `{ x, y, zoom, rotation }` للعرض الحالي.

## الدوال

استدعِ الدوال باستخدام `iframe.contentWindow.postMessage(...)`. ترسل الدوال التي تُرجع بيانات
رسالة أخرى بالقيمة نفسها للحقل `type`.

### getData

> تُرجع الدالة `getData` بيانات المستند.

لا توجد معاملات.
القيمة المُعادة: `List<int>`

### getViewState

> تُرجع الدالة `getViewState` عرض الكاميرا الحالي.

لا توجد معاملات.
القيمة المُعادة: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> تحرّك الدالة `setViewState` الكاميرا الحالية دون تغيير المستند.

المعاملات:

- `viewState` (النوع `Object`): `{ x, y, zoom, rotation }`. جميع الحقول مطلوبة ويجب أن تكون قيمها أعدادًا منتهية. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> تُرجع الدالة `getThumbnail` الصورة المصغّرة الملتقطة للمستند دون تصيير اللوحة.

مرّر `"png"` أو `{ format: "png" }` لتلقّي صورة PNG بترميز Base64. مرّر
`"svg"` أو `{ format: "svg" }` لتلقّي ملف SVG يحتوي على صورة PNG الملتقطة.
يغلّف ملف SVG صورة نقطية ولا يحوّلها إلى رسم متجهي. إذا لم تُلتقط للمستند
صورة مصغّرة، تكون الاستجابة `null`. استخدم `render` أو `renderSVG`
لتصدير العرض الحالي للوحة بدلًا من ذلك.

القيمة المُعادة: `String | null`

### setData

> تستبدل الدالة `setData` المستند، أو تنشئ مستندًا فارغًا جديدًا إذا مرّرت إليها `null`.

المعاملات:

- `data` (النوع `List<int> | { data: List<int>, viewState?: Object } | null`): بايتات المستند، أو كائن يحتوي على البايتات وعلى عرض اختياري للكاميرا، أو `null` لإعادة الضبط. إذا كانت حالة العرض غير صالحة، تُعاد رسالة `error` ويبقى المستند الحالي كما هو.

### reset

> تستبدل الدالة `reset` المستند الحالي بمستند فارغ جديد.

لا توجد معاملات.

### render

> تُصيّر الدالة `render` المستند إلى صورة PNG.

جميع المعاملات اختيارية. إذا لم تحدّد معاملات الكاميرا أو الحجم، يصدّر Butterfly
الجزء الظاهر حاليًا من اللوحة. للتصدير من نقطة أصل المستند،
اضبط القيم `x: 0` و`y: 0` و`scale: 1` و`rotation: 0` وحدّد
حجم الصورة المطلوب.

تزيد الحشوة أبعاد الصورة الناتجة، فيصبح العرض النهائي `width + left + right`
والارتفاع النهائي `height + top + bottom`.

مع كلّ من `render` و`renderSVG`، مرّر أعدادًا منتهية لإعدادات الكاميرا
والأبعاد والحشوة. يجب أن يكون كلّ من العرض والارتفاع والمقياس أكبر من صفر.
تُعاد عند إدخال خيارات غير صالحة أو فشل التصيير رسالة حدث `error`. يحدّد الحقل `message.method`
الأمر ويصف الحقل `message.message` المشكلة.

المعاملات:

| المعامل            | نوع       | الافتراضي                  | الوصف                                                                                                    |
| ------------------ | --------- | -------------------------- | -------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | الإحداثي x للعرض الحالي    | موضع العرض المُصدّر على المحور x في المستند.                                             |
| `y`                | `Number`  | الإحداثي y للعرض الحالي    | موضع العرض المُصدّر على المحور y في المستند.                                             |
| `width`            | `Number`  | عرض نافذة العرض الحالية    | عرض الصورة الناتجة بالبكسل.                                                              |
| `height`           | `Number`  | ارتفاع نافذة العرض الحالية | ارتفاع الصورة الناتجة بالبكسل.                                                           |
| `scale`            | `Number`  | مستوى التكبير الحالي       | مستوى تكبير الكاميرا المستخدم في التصدير.                                                |
| `rotation`         | `Number`  | الدوران الحالي             | زاوية دوران الكاميرا بالراديان.                                                          |
| `padding`          | `Object`  | `0` من كل جانب             | بكسلات إضافية تُضاف إلى الصورة الناتجة باستخدام الحقول `top` و`right` و`bottom` و`left`. |
| `renderBackground` | `Boolean` | `true`                     | ما إذا كان التصدير يشمل خلفية المستند.                                                   |

القيمة المُعادة هي `String` (صورة بترميز Base64)

### renderSVG

> تُصيّر الدالة `renderSVG` المستند إلى صورة SVG.

تقبل معاملات العرض الاختيارية نفسها التي تقبلها `render`. إذا أغفلتها، يُصدَّر الجزء الظاهر حاليًا من اللوحة. أما إذا ضبطت الكاميرا
صراحةً على التحويل المحايد، فيبدأ التصدير من نقطة أصل المستند.

المعاملات:

| المعامل            | نوع       | الافتراضي                  | الوصف                                                                                                    |
| ------------------ | --------- | -------------------------- | -------------------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | الإحداثي x للعرض الحالي    | موضع العرض المُصدّر على المحور x في المستند.                                             |
| `y`                | `Number`  | الإحداثي y للعرض الحالي    | موضع العرض المُصدّر على المحور y في المستند.                                             |
| `width`            | `Number`  | عرض نافذة العرض الحالية    | عرض الصورة الناتجة بالبكسل.                                                              |
| `height`           | `Number`  | ارتفاع نافذة العرض الحالية | ارتفاع الصورة الناتجة بالبكسل.                                                           |
| `scale`            | `Number`  | مستوى التكبير الحالي       | مستوى تكبير الكاميرا المستخدم في التصدير.                                                |
| `rotation`         | `Number`  | الدوران الحالي             | زاوية دوران الكاميرا بالراديان.                                                          |
| `padding`          | `Object`  | `0` من كل جانب             | بكسلات إضافية تُضاف إلى الصورة الناتجة باستخدام الحقول `top` و`right` و`bottom` و`left`. |
| `renderBackground` | `Boolean` | `true`                     | ما إذا كان التصدير يشمل خلفية المستند.                                                   |

القيمة المُعادة: `String` (SVG)

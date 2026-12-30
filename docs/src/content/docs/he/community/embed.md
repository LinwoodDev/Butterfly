---
title: הטמעה
---

הטמעה היא דרך פשוטה לשלב את היישום באתר שלכם.
הוסיפו לאתר את הקוד הבא:

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## אפשרויות

| אפשרות     | סוג                                                                                           | ברירת מחדל | תיאור                                                                                                                       |
| ---------- | --------------------------------------------------------------------------------------------- | ---------- | --------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true       | הפעלת השמירה. אם אפשרות זו כבויה, יוצג רק כפתור יציאה                                                       |
| editable   | Boolean (true, false)                                                      | true       | הפעלת העריכה. אם אפשרות זו כבויה, המסמך ייפתח לקריאה בלבד                                                   |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled    | הגדרת אופן הפעולה של מצב מסך מלא. היישום המוטמע לעולם לא עובר אוטומטית למסך מלא בדפדפן או במערכת            |
| language   | String (..., system, user) | user       | שפת המסמך. בערך system השפה מזוהה לפי הגדרות הדפדפן. בערך user השפה נקבעת לפי העדפות המשתמש |
| fileName   | String                                                                                        |            | הצגת שם הקובץ הזה בכותרת היישום המוטמע. השם משמש לתצוגה בלבד ואינו משנה את נתוני העל של המסמך               |

### מצבי מסך מלא

| ערך           | פריסה התחלתית | מעבר בין מצבים | מסך מלא בדפדפן או במערכת  |
| ------------- | ------------- | -------------- | ------------------------- |
| enabled       | רגיל          | כן             | כשהמשתמש מפעיל את האפשרות |
| layoutOnly    | רגיל          | כן             | אף פעם                    |
| startInLayout | מסך מלא       | כן             | אף פעם                    |
| forced        | מסך מלא       | לא             | אף פעם                    |
| disabled      | רגיל          | לא             | אף פעם                    |

## העברת הודעות

היישום המוטמע משתמש באירועי `postMessage` של הדפדפן. רק חלון ההורה הישיר יכול
לשלוח פקודות. Butterfly מקבע את מקור ה־HTTP(S) של חלון ההורה לפי הכתובת המפנה או,
בהיעדר כתובת HTTP(S) מפנה, לפי הפקודה המזוהה הראשונה מחלון ההורה.
היישום מתעלם מהודעות מחלונות אחרים או ממקורות שהשתנו.

אם הדפדפן משמיט את הכתובת המפנה, שלחו פקודה כמו `getViewState`
לאחר טעינת העורך כדי להפעיל התראות. גם לחלונית של Joplin המבוססת על קובץ
עשוי להיות מקור אטום שמדווח כ־`"null"`. Butterfly מקבל
מקור כזה רק אם לא קובע מקור HTTP(S). במקרה זה התשובות,
כולל נתוני המסמך, נשלחות לחלון ההורה הישיר עם מקור היעד `*`
כי הדפדפן אינו יכול לפנות למקור אטום לפי שמו.

כדי לשלוח הודעות ל־iframe השתמשו בקריאה
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly שולח
הודעות בחזרה לחלון ההורה באותו מבנה:
`{ type: string, message?: unknown }`.

[דוגמת ההטמעה](/community/embed-example/) מציגה דף פעיל ששולח
הודעות ל־iframe ומאזין להודעות ממנו.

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

כדי לטעון את הבתים של המסמך ביישום המוטמע, שלחו מערך של ערכי בתים:

```javascript
sendToButterfly('setData', documentBytes);
```

התצוגה נשמרת בנפרד מהבתים של המסמך. כדי לשמור ולשחזר את אותה
תצוגת מצלמה, קראו ל־`getViewState` ושמרו את התשובה לצד הבתים. בעת טעינת המסמך
העבירו את שניהם ל־`setData`:

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

שליחת שניהם בהודעת `setData` אחת מחילה את התצוגה לאחר טעינת
המסמך החלופי. כדי להזיז את התצוגה ביישום המוטמע בלי להחליף את המסמך, השתמשו
ב־`setViewState` במקום זאת.

כדי להחליף את המסמך הנוכחי במסמך ריק חדש בלי לטעון מחדש את
ה־iframe, שלחו אחת מההודעות הבאות:

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## אירועים

כדי להאזין לאירועים השתמשו ב־`window.addEventListener('message', ...)`.

### save

> האירוע `save` נשלח כשהמשתמש לוחץ על כפתור השמירה.

פרמטרים:

- `message` (מסוג `List<int>`): נתוני המסמך.

### exit

> האירוע `exit` נשלח כשהמשתמש לוחץ על כפתור היציאה.

פרמטרים:

- `message` (מסוג `List<int>`): נתוני המסמך.

### change

> האירוע `change` נשלח כשהמשתמש משנה את המסמך.

פרמטרים:

- `message` (מסוג `List<int>`): נתוני המסמך.

### viewChange

> האירוע `viewChange` נשלח לאחר שינוי במיקום המצלמה, ברמת הזום או בזווית הסיבוב. בזמן הזזת התצוגה, שליחת האירועים מושהית עד להפסקה בתנועה.

פרמטרים:

- `message` (מסוג `Object`): `{ x, y, zoom, rotation }` עבור התצוגה הנוכחית.

## מתודות

כדי לקרוא למתודות השתמשו ב־`iframe.contentWindow.postMessage(...)`. מתודות שמחזירות
נתונים שולחות בחזרה הודעה נוספת עם אותו ערך `type`.

### getData

> המתודה `getData` מחזירה את נתוני המסמך.

אין פרמטרים.
ערך מוחזר: `List<int>`

### getViewState

> המתודה `getViewState` מחזירה את תצוגת המצלמה הנוכחית.

אין פרמטרים.
ערך מוחזר: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> המתודה `setViewState` מזיזה את המצלמה הנוכחית בלי לשנות את המסמך.

פרמטרים:

- `viewState` (מסוג `Object`): `{ x, y, zoom, rotation }`. כל השדות הם חובה וצריכים להכיל מספרים סופיים. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> המתודה `getThumbnail` מחזירה את התמונה הממוזערת שנשמרה עבור המסמך בלי לרנדר את משטח הציור.

העבירו `"png"` או `{ format: "png" }` כדי לקבל קובץ PNG בקידוד Base64. העבירו
`"svg"` או `{ format: "svg" }` כדי לקבל קובץ SVG שמכיל את תמונת ה־PNG שנשמרה.
קובץ ה־SVG עוטף תמונת מפת סיביות ואינו מכיל גרסה וקטורית שלה. אם לא נשמרה למסמך
תמונה ממוזערת, התשובה היא `null`. אפשר להשתמש ב־`render` או ב־`renderSVG` כדי
לייצא במקומה את התצוגה הנוכחית של משטח הציור.

ערך מוחזר: `String | null`

### setData

> המתודה `setData` מחליפה את המסמך או יוצרת מסמך ריק חדש אם מעבירים לה `null`.

פרמטרים:

- `data` (מסוג `List<int> | { data: List<int>, viewState?: Object } | null`): הבתים של המסמך, אובייקט עם הבתים ותצוגת מצלמה אופציונלית, או `null` לאיפוס המסמך. מצב תצוגה לא תקין מחזיר הודעת `error` ומשאיר את המסמך הנוכחי ללא שינוי.

### reset

> המתודה `reset` מחליפה את המסמך הנוכחי במסמך ריק חדש.

אין פרמטרים.

### render

> המתודה `render` יוצרת מהמסמך תמונת PNG.

כל הפרמטרים הם רשות. ללא פרמטרים של מצלמה או גודל, Butterfly
מייצא את החלק הגלוי כעת במשטח הציור. כדי לייצא מראשית הצירים של המסמך,
הגדירו `x: 0`, `y: 0`, `scale: 1` ו־`rotation: 0` לצד גודל
הפלט הרצוי.

הריווח הפנימי מגדיל את ממדי הפלט. הרוחב הסופי הוא `width + left + right`
והגובה הסופי הוא `height + top + bottom`.

גם ב־`render` וגם ב־`renderSVG` יש להעביר מספרים סופיים להגדרות המצלמה,
לממדים ולריווח הפנימי. הרוחב, הגובה ומקדם ההגדלה חייבים להיות גדולים מאפס.
אפשרויות לא תקינות או כשל ביצירת התמונה מחזירים אירוע `error`. השדה `message.method` שלו
מזהה את הפקודה והשדה `message.message` מתאר את הבעיה.

פרמטרים:

| פרמטר              | סוג       | ברירת מחדל              | תיאור                                                                            |
| ------------------ | --------- | ----------------------- | -------------------------------------------------------------------------------- |
| `x`                | `Number`  | ערך x של התצוגה הנוכחית | מיקום התצוגה המיוצאת במסמך בציר x.                               |
| `y`                | `Number`  | ערך y של התצוגה הנוכחית | מיקום התצוגה המיוצאת במסמך בציר y.                               |
| `width`            | `Number`  | רוחב חלון התצוגה הנוכחי | רוחב הפלט בפיקסלים.                                              |
| `height`           | `Number`  | גובה חלון התצוגה הנוכחי | גובה הפלט בפיקסלים.                                              |
| `scale`            | `Number`  | רמת הזום הנוכחית        | רמת הזום של המצלמה לייצוא.                                       |
| `rotation`         | `Number`  | הסיבוב הנוכחי           | זווית הסיבוב של המצלמה ברדיאנים.                                 |
| `padding`          | `Object`  | `0` מכל הצדדים          | פיקסלים נוספים בפלט לפי השדות `top`, `right`, `bottom` ו־`left`. |
| `renderBackground` | `Boolean` | `true`                  | האם לכלול את רקע המסמך.                                          |

ערך מוחזר: `String` (תמונה בקידוד Base64)

### renderSVG

> המתודה `renderSVG` יוצרת מהמסמך תמונת SVG.

היא מקבלת את אותם פרמטרי תצוגה אופציונליים כמו `render`. השמטתם מייצאת
את החלק הגלוי כעת במשטח הציור. הגדרה מפורשת של מצלמה ללא התמרה מייצאת
מראשית הצירים של המסמך.

פרמטרים:

| פרמטר              | סוג       | ברירת מחדל              | תיאור                                                                            |
| ------------------ | --------- | ----------------------- | -------------------------------------------------------------------------------- |
| `x`                | `Number`  | ערך x של התצוגה הנוכחית | מיקום התצוגה המיוצאת במסמך בציר x.                               |
| `y`                | `Number`  | ערך y של התצוגה הנוכחית | מיקום התצוגה המיוצאת במסמך בציר y.                               |
| `width`            | `Number`  | רוחב חלון התצוגה הנוכחי | רוחב הפלט בפיקסלים.                                              |
| `height`           | `Number`  | גובה חלון התצוגה הנוכחי | גובה הפלט בפיקסלים.                                              |
| `scale`            | `Number`  | רמת הזום הנוכחית        | רמת הזום של המצלמה לייצוא.                                       |
| `rotation`         | `Number`  | הסיבוב הנוכחי           | זווית הסיבוב של המצלמה ברדיאנים.                                 |
| `padding`          | `Object`  | `0` מכל הצדדים          | פיקסלים נוספים בפלט לפי השדות `top`, `right`, `bottom` ו־`left`. |
| `renderBackground` | `Boolean` | `true`                  | האם לכלול את רקע המסמך.                                          |

ערך מוחזר: `String` (SVG)

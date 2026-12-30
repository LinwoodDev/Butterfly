---
title: การฝัง
---

การฝังเป็นวิธีง่าย ๆ ในการเพิ่มแอปลงในเว็บไซต์
เพิ่มโค้ดต่อไปนี้ลงในเว็บไซต์

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## ตัวเลือก

| ตัวเลือก   | ประเภท                                                                                        | ค่าเริ่มต้น | คำอธิบาย                                                                                                |
| ---------- | --------------------------------------------------------------------------------------------- | ----------- | ------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true        | เปิดใช้การบันทึก หากปิด จะแสดงเฉพาะปุ่มออก                                                              |
| editable   | Boolean (true, false)                                                      | true        | เปิดใช้การแก้ไข หากปิด จะอ่านเอกสารได้อย่างเดียว                                                        |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled     | กำหนดการทำงานในโหมดเต็มหน้าจอ แอปที่ฝังจะไม่เข้าสู่โหมดเต็มหน้าจอของเบราว์เซอร์หรือระบบโดยอัตโนมัติ     |
| language   | String (..., system, user) | user        | ภาษาของเอกสาร หากตั้งเป็น system จะตรวจหาภาษาจากเบราว์เซอร์ หากตั้งเป็น user จะใช้ภาษาที่ผู้ใช้เลือกไว้ |
| fileName   | String                                                                                        |             | แสดงชื่อไฟล์นี้ในแถบชื่อของแอปที่ฝัง มีผลเฉพาะการแสดงผล ไม่เปลี่ยนข้อมูลเมตาของเอกสาร                   |

### โหมดเต็มหน้าจอ

| ค่า           | เค้าโครงเริ่มต้น | สลับ | เต็มหน้าจอเบราว์เซอร์/ระบบ |
| ------------- | ---------------- | ---- | -------------------------- |
| enabled       | ปกติ             | ใช่  | เมื่อผู้ใช้เปิดใช้งาน      |
| layoutOnly    | ปกติ             | ใช่  | ไม่เลย                     |
| startInLayout | เต็มหน้าจอ       | ใช่  | ไม่เลย                     |
| forced        | เต็มหน้าจอ       | ไม่  | ไม่เลย                     |
| disabled      | ปกติ             | ไม่  | ไม่เลย                     |

## การรับส่งข้อความ

แอปที่ฝังใช้เหตุการณ์ `postMessage` ของเบราว์เซอร์ เฉพาะหน้าต่างแม่โดยตรงเท่านั้นที่ส่งคำสั่งได้ Butterfly จะยึดต้นทาง HTTP(S) ของหน้าต่างแม่จากข้อมูลผู้อ้างอิง หากไม่มีผู้อ้างอิง HTTP(S) จะใช้ต้นทางจากคำสั่งแรกของหน้าต่างแม่ที่แอปรู้จัก
แอปจะละเว้นข้อความจากหน้าต่างอื่นหรือต้นทางที่เปลี่ยนไป

หากเบราว์เซอร์ไม่ส่งข้อมูลผู้อ้างอิง ให้ส่งคำสั่ง เช่น `getViewState` เมื่อตัวแก้ไขโหลดเสร็จเพื่อเปิดรับการแจ้งเตือน แผง Joplin ที่ทำงานจากไฟล์อาจมีต้นทางแบบทึบแสง ซึ่งรายงานเป็น `"null"` Butterfly จะยอมรับต้นทางดังกล่าวเมื่อยังไม่ได้กำหนดต้นทาง HTTP(S) เท่านั้น ในกรณีนี้ แอปจะส่งคำตอบรวมถึงข้อมูลเอกสารไปยังหน้าต่างแม่โดยตรงโดยระบุปลายทางเป็น `*` เนื่องจากเบราว์เซอร์ไม่สามารถระบุชื่อต้นทางแบบทึบแสงได้

ส่งข้อความไปยัง iframe ด้วย
`iframe.contentWindow.postMessage({ type, message }, origin)` Butterfly ส่งข้อความกลับไปยังหน้าต่างแม่ในรูปแบบเดียวกัน
`{ type: string, message?: unknown }`

ดู[ตัวอย่างการฝัง](/community/embed-example/) เพื่อทดลองใช้หน้าที่ส่งข้อความไปยัง iframe และรับฟังข้อความจาก iframe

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

หากต้องการโหลดข้อมูลเอกสารเข้าแอปที่ฝัง ให้ส่งอาร์เรย์ของค่าไบต์ดังนี้

```javascript
sendToButterfly('setData', documentBytes);
```

มุมมองแยกจากข้อมูลไบต์ของเอกสาร หากต้องการบันทึกและกู้คืนมุมกล้องเดิม ให้เรียก `getViewState` แล้วเก็บคำตอบไว้กับข้อมูลไบต์ ส่งทั้งสองอย่างให้ `setData` เมื่อโหลดเอกสารดังนี้

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

เมื่อส่งทั้งสองอย่างในข้อความ `setData` เดียว แอปจะใช้มุมมองนั้นหลังโหลดเอกสารใหม่เสร็จ หากต้องการเลื่อนมุมมองของแอปที่ฝังโดยไม่เปลี่ยนเอกสาร ให้ใช้ `setViewState` แทน

หากต้องการแทนที่เอกสารปัจจุบันด้วยเอกสารเปล่าใหม่โดยไม่โหลด iframe ซ้ำ ให้ส่งข้อความใดข้อความหนึ่งต่อไปนี้

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## เหตุการณ์

รับฟังเหตุการณ์ด้วย `window.addEventListener('message', ...)`

### save

> เมื่อผู้ใช้คลิกปุ่มบันทึก แอปจะส่งเหตุการณ์ `save`

พารามิเตอร์:

- `message` (ชนิด `List<int>`) คือข้อมูลเอกสาร

### exit

> เมื่อผู้ใช้คลิกปุ่มออก แอปจะส่งเหตุการณ์ `exit`

พารามิเตอร์:

- `message` (ชนิด `List<int>`) คือข้อมูลเอกสาร

### change

> เมื่อผู้ใช้แก้ไขเอกสาร แอปจะส่งเหตุการณ์ `change`

พารามิเตอร์:

- `message` (ชนิด `List<int>`) คือข้อมูลเอกสาร

### viewChange

> แอปจะส่งเหตุการณ์ `viewChange` หลังเปลี่ยนตำแหน่ง ระดับการซูม หรือมุมหมุนของกล้อง ขณะเลื่อนมุมมอง แอปจะหน่วงการส่งเหตุการณ์เพื่อลดการส่งซ้ำ

พารามิเตอร์:

- `message` (ชนิด `Object`) คือ `{ x, y, zoom, rotation }` ของมุมมองปัจจุบัน

## เมธอด

เรียกเมธอดด้วย `iframe.contentWindow.postMessage(...)` เมธอดที่ส่งคืนข้อมูลจะส่งข้อความกลับมาอีกข้อความโดยใช้ `type` เดิม

### getData

> เมธอด `getData` ส่งคืนข้อมูลเอกสาร

ไม่มีพารามิเตอร์
ค่าที่ส่งกลับ: `List<int>`

### getViewState

> เมธอด `getViewState` ส่งคืนมุมกล้องปัจจุบัน

ไม่มีพารามิเตอร์
ค่าที่ส่งกลับ: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> เมธอด `setViewState` ย้ายกล้องปัจจุบันโดยไม่เปลี่ยนแปลงเอกสาร

พารามิเตอร์:

- `viewState` (ชนิด `Object`) คือ `{ x, y, zoom, rotation }` ต้องระบุทุกฟิลด์เป็นจำนวนจำกัด Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> เมธอด `getThumbnail` ส่งคืนภาพขนาดย่อที่จับไว้ของเอกสารโดยไม่เรนเดอร์ผืนผ้าใบ

ส่ง `"png"` หรือ `{ format: "png" }` เพื่อรับภาพ PNG ที่เข้ารหัสแบบ Base64 ส่ง `"svg"` หรือ `{ format: "svg" }` เพื่อรับ SVG ที่มีภาพ PNG ที่จับไว้
SVG นี้ห่อหุ้มภาพแรสเตอร์ไว้ ไม่ได้เรนเดอร์เป็นภาพเวกเตอร์ หากเอกสารไม่มีภาพขนาดย่อที่จับไว้ จะได้รับคำตอบเป็น `null` ใช้ `render` หรือ `renderSVG` หากต้องการส่งออกมุมมองผืนผ้าใบปัจจุบันแทน

ค่าที่ส่งกลับ: `String | null`

### setData

> เมธอด `setData` แทนที่เอกสาร หรือสร้างเอกสารเปล่าใหม่เมื่อส่งค่า `null`

พารามิเตอร์:

- `data` (ชนิด `List<int> | { data: List<int>, viewState?: Object } | null`) คือไบต์ของเอกสาร ออบเจกต์ที่มีไบต์และอาจระบุมุมกล้องด้วย หรือ `null` เพื่อรีเซ็ต หากสถานะมุมมองไม่ถูกต้อง แอปจะส่งข้อความ `error` กลับและคงเอกสารปัจจุบันไว้

### reset

> เมธอด `reset` แทนที่เอกสารปัจจุบันด้วยเอกสารเปล่าใหม่

ไม่มีพารามิเตอร์

### render

> เมธอด `render` เรนเดอร์เอกสารเป็นภาพ PNG

ละพารามิเตอร์ได้ทุกตัว หากไม่ระบุกล้องหรือขนาด Butterfly จะส่งออกส่วนของผืนผ้าใบที่มองเห็นอยู่ หากต้องการส่งออกจากจุดกำเนิดของเอกสาร ให้ตั้งค่า `x: 0`, `y: 0`, `scale: 1` และ `rotation: 0` พร้อมระบุขนาดผลลัพธ์ที่ต้องการ

ระยะขอบจะเพิ่มขนาดผลลัพธ์ โดยความกว้างสุดท้ายคือ `width + left + right` และความสูงสุดท้ายคือ `height + top + bottom`

สำหรับทั้ง `render` และ `renderSVG` ให้ใช้จำนวนจำกัดเป็นค่ากล้อง ขนาด และระยะขอบ ความกว้าง ความสูง และอัตราขยายต้องมากกว่าศูนย์
หากตัวเลือกไม่ถูกต้องหรือเรนเดอร์ไม่สำเร็จ แอปจะส่งคืนเหตุการณ์ `error` `message.method` ระบุคำสั่ง ส่วน `message.message` อธิบายปัญหา

พารามิเตอร์:

| พารามิเตอร์        | ประเภท    | ค่าเริ่มต้น                    | คำอธิบาย                                                                 |
| ------------------ | --------- | ------------------------------ | ------------------------------------------------------------------------ |
| `x`                | `Number`  | พิกัด x ของมุมมองปัจจุบัน      | พิกัด x ในเอกสารของมุมมองที่จะส่งออก                                     |
| `y`                | `Number`  | พิกัด y ของมุมมองปัจจุบัน      | พิกัด y ในเอกสารของมุมมองที่จะส่งออก                                     |
| `width`            | `Number`  | ความกว้างของกรอบมุมมองปัจจุบัน | ความกว้างของผลลัพธ์เป็นพิกเซล                                            |
| `height`           | `Number`  | ความสูงของกรอบมุมมองปัจจุบัน   | ความสูงของผลลัพธ์เป็นพิกเซล                                              |
| `scale`            | `Number`  | ระดับการซูมปัจจุบัน            | ระดับการซูมของกล้องที่ใช้ส่งออก                                          |
| `rotation`         | `Number`  | มุมหมุนปัจจุบัน                | มุมหมุนของกล้องเป็นเรเดียน                                               |
| `padding`          | `Object`  | `0` ทุกด้าน                    | จำนวนพิกเซลที่เพิ่มในผลลัพธ์ตามฟิลด์ `top`, `right`, `bottom` และ `left` |
| `renderBackground` | `Boolean` | `true`                         | กำหนดว่าจะรวมพื้นหลังเอกสารด้วยหรือไม่                                   |

ค่าที่ส่งคืนคือ `String` (ภาพที่เข้ารหัสแบบ Base64)

### renderSVG

> เมธอด `renderSVG` เรนเดอร์เอกสารเป็นภาพ SVG

รับพารามิเตอร์มุมมองแบบไม่บังคับชุดเดียวกับ `render` หากละไว้ จะส่งออกส่วนของผืนผ้าใบที่มองเห็นอยู่ หากกำหนดให้กล้องไม่มีการแปลงพิกัด จะส่งออกจากจุดกำเนิดของเอกสาร

พารามิเตอร์:

| พารามิเตอร์        | ประเภท    | ค่าเริ่มต้น                    | คำอธิบาย                                                                 |
| ------------------ | --------- | ------------------------------ | ------------------------------------------------------------------------ |
| `x`                | `Number`  | พิกัด x ของมุมมองปัจจุบัน      | พิกัด x ในเอกสารของมุมมองที่จะส่งออก                                     |
| `y`                | `Number`  | พิกัด y ของมุมมองปัจจุบัน      | พิกัด y ในเอกสารของมุมมองที่จะส่งออก                                     |
| `width`            | `Number`  | ความกว้างของกรอบมุมมองปัจจุบัน | ความกว้างของผลลัพธ์เป็นพิกเซล                                            |
| `height`           | `Number`  | ความสูงของกรอบมุมมองปัจจุบัน   | ความสูงของผลลัพธ์เป็นพิกเซล                                              |
| `scale`            | `Number`  | ระดับการซูมปัจจุบัน            | ระดับการซูมของกล้องที่ใช้ส่งออก                                          |
| `rotation`         | `Number`  | มุมหมุนปัจจุบัน                | มุมหมุนของกล้องเป็นเรเดียน                                               |
| `padding`          | `Object`  | `0` ทุกด้าน                    | จำนวนพิกเซลที่เพิ่มในผลลัพธ์ตามฟิลด์ `top`, `right`, `bottom` และ `left` |
| `renderBackground` | `Boolean` | `true`                         | กำหนดว่าจะรวมพื้นหลังเอกสารด้วยหรือไม่                                   |

ค่าที่ส่งกลับ: `String` (SVG)

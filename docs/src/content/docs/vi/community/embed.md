---
title: Nhúng
---

Bạn có thể dễ dàng tích hợp ứng dụng vào trang web bằng cách nhúng.
Thêm đoạn mã sau vào trang web của bạn.

```html
<iframe
  id="butterfly"
  src="https://web.butterfly.linwood.dev/embed"
  width="100%"
  height="500px"
  allowtransparency="true"
></iframe>
```

## Tùy chọn

| Tùy chọn   | Loại                                                                                          | Mặc định | Mô tả                                                                                                                                                                           |
| ---------- | --------------------------------------------------------------------------------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| save       | Boolean (true, false)                                                      | true     | Cho phép lưu. Nếu tắt, chỉ nút thoát xuất hiện                                                                                                                  |
| editable   | Boolean (true, false)                                                      | true     | Cho phép chỉnh sửa. Nếu tắt, bạn chỉ có thể đọc tài liệu                                                                                                        |
| fullScreen | String (enabled, layoutOnly, startInLayout, forced, disabled)              | enabled  | Cấu hình chế độ toàn màn hình. Ứng dụng nhúng không bao giờ tự chuyển sang chế độ toàn màn hình của trình duyệt hoặc hệ thống                                   |
| language   | String (..., system, user) | user     | Ngôn ngữ của tài liệu. Nếu chọn system, ứng dụng sẽ nhận diện ngôn ngữ từ trình duyệt. Nếu chọn user, ứng dụng dùng ngôn ngữ người dùng đã chọn |
| fileName   | String                                                                                        |          | Hiển thị tên tệp này trong tiêu đề của ứng dụng nhúng. Tên này chỉ dùng để hiển thị và không thay đổi siêu dữ liệu của tài liệu                                 |

### Chế độ toàn màn hình

| Giá trị       | Bố cục ban đầu | Bật/tắt | Toàn màn hình trình duyệt/hệ thống |
| ------------- | -------------- | ------- | ---------------------------------- |
| enabled       | Thường         | Có      | Khi người dùng bật                 |
| layoutOnly    | Thường         | Có      | Không bao giờ                      |
| startInLayout | Toàn màn hình  | Có      | Không bao giờ                      |
| forced        | Toàn màn hình  | Không   | Không bao giờ                      |
| disabled      | Thường         | Không   | Không bao giờ                      |

## Trao đổi thông điệp

Ứng dụng nhúng sử dụng sự kiện `postMessage` của trình duyệt. Chỉ cửa sổ cha trực tiếp mới có thể gửi lệnh. Butterfly cố định nguồn gốc HTTP(S) của cửa sổ cha dựa trên trang giới thiệu. Nếu không có trang giới thiệu HTTP(S), ứng dụng dùng lệnh đầu tiên nhận diện được từ cửa sổ cha.
Ứng dụng bỏ qua thông điệp từ cửa sổ khác hoặc từ nguồn gốc đã thay đổi.

Nếu trình duyệt bỏ qua thông tin trang giới thiệu, hãy gửi một lệnh như `getViewState` khi trình chỉnh sửa tải xong để bật thông báo. Bảng điều khiển Joplin chạy từ tệp cũng có thể có nguồn gốc không xác định, được báo là `"null"`. Butterfly chỉ chấp nhận nguồn gốc đó khi chưa cố định nguồn gốc HTTP(S) nào. Trong trường hợp này, các phản hồi, bao gồm cả dữ liệu tài liệu, được gửi tới cửa sổ cha trực tiếp với nguồn đích `*` vì trình duyệt không thể chỉ định nguồn gốc không xác định theo tên.

Gửi thông điệp đến iframe bằng
`iframe.contentWindow.postMessage({ type, message }, origin)`. Butterfly gửi thông điệp về cửa sổ cha theo cùng cấu trúc
`{ type: string, message?: unknown }`.

Xem [ví dụ nhúng](/community/embed-example/) để thử một trang gửi thông điệp tới iframe và lắng nghe thông điệp từ đó.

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

Để nạp dữ liệu tài liệu vào ứng dụng nhúng, hãy gửi một mảng giá trị byte như sau.

```javascript
sendToButterfly('setData', documentBytes);
```

Khung nhìn tách biệt với dữ liệu byte của tài liệu. Để lưu và khôi phục cùng một góc máy, hãy gọi `getViewState` rồi lưu phản hồi cùng các byte. Khi tải tài liệu, hãy truyền cả hai cho `setData` như sau.

```javascript
// Use the message from the getViewState response, or a stored viewChange event.
sendToButterfly('setData', {
  data: documentBytes,
  viewState: savedViewState,
});
```

Khi gửi cả hai trong cùng một thông điệp `setData`, ứng dụng sẽ áp dụng khung nhìn sau khi tải xong tài liệu thay thế. Để di chuyển khung nhìn của ứng dụng nhúng mà không thay tài liệu, hãy dùng `setViewState`.

Để thay tài liệu hiện tại bằng tài liệu trống mới mà không tải lại iframe, hãy gửi một trong hai thông điệp sau.

```javascript
sendToButterfly('reset');
// Equivalent:
sendToButterfly('setData', null);
```

## Sự kiện

Lắng nghe sự kiện bằng `window.addEventListener('message', ...)`.

### save

> Ứng dụng phát sự kiện `save` khi người dùng nhấp nút lưu.

Tham số:

- `message` (kiểu `List<int>`) là dữ liệu tài liệu.

### exit

> Ứng dụng phát sự kiện `exit` khi người dùng nhấp nút thoát.

Tham số:

- `message` (kiểu `List<int>`) là dữ liệu tài liệu.

### change

> Ứng dụng phát sự kiện `change` khi người dùng thay đổi tài liệu.

Tham số:

- `message` (kiểu `List<int>`) là dữ liệu tài liệu.

### viewChange

> Ứng dụng phát sự kiện `viewChange` sau khi thay đổi vị trí, mức thu phóng hoặc góc xoay của máy ảnh. Khi khung nhìn di chuyển, ứng dụng trì hoãn việc phát sự kiện để tránh gửi liên tiếp.

Tham số:

- `message` (kiểu `Object`) là `{ x, y, zoom, rotation }` của khung nhìn hiện tại.

## Phương thức

Gọi phương thức bằng `iframe.contentWindow.postMessage(...)`. Các phương thức trả về dữ liệu sẽ gửi lại một thông điệp khác có cùng `type`.

### getData

> Phương thức `getData` trả về dữ liệu tài liệu.

Không có tham số.
Trả về: `List<int>`

### getViewState

> Phương thức `getViewState` trả về góc máy hiện tại.

Không có tham số.
Trả về: `{ x: Number, y: Number, zoom: Number, rotation: Number }`.
`x` and `y` are document coordinates of the view origin and `rotation` is in radians.
The `zoom` scale ranges from `0.1` to `10` by default, or from `1e-8` to `1e12`
when the Infinite Zoom experiment is enabled.

### setViewState

> Phương thức `setViewState` di chuyển máy ảnh hiện tại mà không thay đổi tài liệu.

Tham số:

- `viewState` (kiểu `Object`) có cấu trúc `{ x, y, zoom, rotation }`. Mọi trường đều bắt buộc và phải là số hữu hạn. Both `setViewState` and `setData` require `zoom` to fall within the active range described under [getViewState](#getviewstate).

### getThumbnail

> Phương thức `getThumbnail` trả về hình thu nhỏ đã chụp của tài liệu mà không kết xuất vùng vẽ.

Truyền `"png"` hoặc `{ format: "png" }` để nhận ảnh PNG mã hóa Base64. Truyền `"svg"` hoặc `{ format: "svg" }` để nhận SVG chứa ảnh PNG đã chụp.
SVG này chỉ bao bọc ảnh raster, không phải là bản kết xuất véc-tơ. Nếu tài liệu chưa có hình thu nhỏ, phản hồi là `null`. Để xuất khung nhìn vùng vẽ hiện tại, hãy dùng `render` hoặc `renderSVG`.

Trả về: `String | null`

### setData

> Phương thức `setData` thay thế tài liệu hoặc tạo tài liệu trống mới nếu bạn truyền `null`.

Tham số:

- `data` (kiểu `List<int> | { data: List<int>, viewState?: Object } | null`) là các byte của tài liệu, một đối tượng chứa các byte và có thể kèm góc máy, hoặc `null` để đặt lại. Trạng thái khung nhìn không hợp lệ sẽ trả về thông điệp `error` và giữ nguyên tài liệu hiện tại.

### reset

> Phương thức `reset` thay tài liệu hiện tại bằng tài liệu trống mới.

Không có tham số.

### render

> Phương thức `render` kết xuất tài liệu thành ảnh PNG.

Tất cả tham số đều không bắt buộc. Nếu không có tham số về máy ảnh hay kích thước, Butterfly sẽ xuất phần vùng vẽ đang hiển thị. Để xuất từ gốc tọa độ của tài liệu, hãy đặt `x: 0`, `y: 0`, `scale: 1` và `rotation: 0` cùng kích thước đầu ra mong muốn.

Phần đệm làm tăng kích thước đầu ra. Chiều rộng cuối cùng là `width + left + right` và chiều cao cuối cùng là `height + top + bottom`.

Với cả `render` và `renderSVG`, hãy truyền số hữu hạn cho cài đặt máy ảnh, kích thước và phần đệm. Chiều rộng, chiều cao và tỉ lệ phải lớn hơn 0.
Tùy chọn không hợp lệ hoặc kết xuất thất bại sẽ trả về sự kiện `error`. Trường `message.method` xác định lệnh, còn `message.message` mô tả sự cố.

Tham số:

| Tham số            | Loại      | Mặc định                         | Mô tả                                                                                         |
| ------------------ | --------- | -------------------------------- | --------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Tọa độ x hiện tại của khung nhìn | Tọa độ x trong tài liệu của khung nhìn được xuất.                             |
| `y`                | `Number`  | Tọa độ y hiện tại của khung nhìn | Tọa độ y trong tài liệu của khung nhìn được xuất.                             |
| `width`            | `Number`  | Chiều rộng khung nhìn hiện tại   | Chiều rộng đầu ra tính bằng pixel.                                            |
| `height`           | `Number`  | Chiều cao khung nhìn hiện tại    | Chiều cao đầu ra tính bằng pixel.                                             |
| `scale`            | `Number`  | Mức thu phóng hiện tại           | Mức thu phóng của máy ảnh dùng khi xuất.                                      |
| `rotation`         | `Number`  | Góc xoay hiện tại                | Góc xoay của máy ảnh tính bằng radian.                                        |
| `padding`          | `Object`  | Mọi cạnh đều bằng `0`            | Số pixel bổ sung ở đầu ra theo các trường `top`, `right`, `bottom` và `left`. |
| `renderBackground` | `Boolean` | `true`                           | Có xuất cả nền tài liệu hay không.                                            |

Giá trị trả về là `String` (ảnh mã hóa Base64)

### renderSVG

> Phương thức `renderSVG` kết xuất tài liệu thành ảnh SVG.

Phương thức này nhận các tham số khung nhìn tùy chọn giống `render`. Bỏ qua các tham số này để xuất phần vùng vẽ đang hiển thị. Đặt phép biến đổi máy ảnh thành đồng nhất để xuất từ gốc tọa độ của tài liệu.

Tham số:

| Tham số            | Loại      | Mặc định                         | Mô tả                                                                                         |
| ------------------ | --------- | -------------------------------- | --------------------------------------------------------------------------------------------- |
| `x`                | `Number`  | Tọa độ x hiện tại của khung nhìn | Tọa độ x trong tài liệu của khung nhìn được xuất.                             |
| `y`                | `Number`  | Tọa độ y hiện tại của khung nhìn | Tọa độ y trong tài liệu của khung nhìn được xuất.                             |
| `width`            | `Number`  | Chiều rộng khung nhìn hiện tại   | Chiều rộng đầu ra tính bằng pixel.                                            |
| `height`           | `Number`  | Chiều cao khung nhìn hiện tại    | Chiều cao đầu ra tính bằng pixel.                                             |
| `scale`            | `Number`  | Mức thu phóng hiện tại           | Mức thu phóng của máy ảnh dùng khi xuất.                                      |
| `rotation`         | `Number`  | Góc xoay hiện tại                | Góc xoay của máy ảnh tính bằng radian.                                        |
| `padding`          | `Object`  | Mọi cạnh đều bằng `0`            | Số pixel bổ sung ở đầu ra theo các trường `top`, `right`, `bottom` và `left`. |
| `renderBackground` | `Boolean` | `true`                           | Có xuất cả nền tài liệu hay không.                                            |

Trả về: `String` (SVG)

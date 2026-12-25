---
title: Phím tắt
---

Phím tắt cho phép gán một đầu vào cụ thể cho một thao tác trong trình chỉnh sửa.

## Thiết lập phím tắt {#configure}

Để bắt đầu, vào `Cài đặt` → `Đầu vào` rồi chọn phương thức bạn muốn cấu hình, chẳng hạn như `Chuột`, `Cảm ứng`, `Bàn phím` hoặc `Bút cảm ứng`. Bạn sẽ thấy danh sách các đầu vào có thể cấu hình và các thao tác hiện được gán cho chúng.

Các thao tác này chia thành [kích hoạt công cụ](#tool-activators) và [thao tác trên tài liệu](#document-actions).

**Lưu ý** Khi bạn gán phím tắt chạm hai hoặc ba lần, ứng dụng sẽ tạm giữ tín hiệu con trỏ thông thường từ nút chuột, màn hình cảm ứng hoặc bút tương ứng. Với một lần chạm ngắn, ứng dụng chờ 500 mili giây sau khi bạn thả tay rồi mới chuyển tín hiệu. Nếu di chuyển quá 18 pixel logic từ vị trí ban đầu, ứng dụng chuyển ngay tín hiệu đã giữ để bạn có thể vẽ mà không phải chờ hết thời gian nhận diện lần chạm. Đặt cả hai phím tắt của đầu vào đó thành `Không` để tắt cơ chế tạm giữ này. Phím tắt nhấn giữ trên bàn phím và thao tác chạm bằng hai hoặc ba ngón tay không kích hoạt cơ chế này.

## Kích hoạt công cụ {#tool-activators}

Bạn có thể tùy chỉnh cách điều khiển bằng cách thay đổi công cụ gán cho từng đầu vào.

**Lưu ý** Các lệnh kích hoạt công cụ sẽ không có hiệu lực khi bạn đang chọn một số công cụ như Chọn, Nhãn hay Khu vực.

- `Không` – Đầu vào này không thực hiện thao tác nào.
- `Công cụ đang dùng` – Đầu vào hoạt động như công cụ đang chọn trên thanh công cụ.
- `Công cụ Tay` – Dùng công cụ Tay làm [công cụ tạm thời](../tools#temporary-tools) để di chuyển trong vùng vẽ.
- `Thiết lập sẵn` – Chọn một thiết lập công cụ từ gói cơ bản hoặc gói người dùng làm [công cụ tạm thời](../tools#temporary-tools), độc lập với thanh công cụ. Nhãn phím tắt hiển thị tên công cụ, tiếp theo là tên gói. Cài đặt chỉ lưu đường dẫn đến gói và thiết lập sẵn nên mọi cập nhật của thiết lập cũng áp dụng cho đầu vào.
- `Công cụ tại vị trí trên thanh công cụ` – Dùng công cụ ở vị trí bạn chỉ định trên thanh công cụ làm [công cụ tạm thời](../tools#temporary-tools). Vị trí được đếm từ trái sang phải. Nếu chỉ định vị trí `1`, ứng dụng sẽ chọn công cụ đầu tiên bên trái. Xem ví dụ về cách đánh số vị trí trong ảnh chụp màn hình bên dưới. Xem cách sắp xếp lại các công cụ trong [Tùy chỉnh thanh công cụ](../intro/#customizing-the-toolbar).

![Thanh công cụ đánh số](toolbar_numbered.png)

## Thao tác tài liệu {#document-actions}

- `Không` – Không có thao tác nào
- `Nhấn giữ` – Mở [menu ngữ cảnh](../context_menu)
- `Tìm kiếm` – Tìm trang và công cụ trong tài liệu
- `Hoàn tác` – Kích hoạt [công cụ Hoàn tác](../tools/undo)
- `Làm lại` – Kích hoạt [công cụ Làm lại](../tools/redo)
- `Nền` – Mở [hộp thoại Nền](../background)
- `Lưu` – Lưu trạng thái tài liệu
- `Đổi đường dẫn` – Đổi vị trí lưu tài liệu so với thư mục `Documents` trong [Thư mục dữ liệu](../storage/#data-directory).
- `Phóng to` – Phóng to vùng vẽ tại vị trí hiện tại. Xem [Máy ảnh](../utilities/#camera).
- `Thu nhỏ` – Thu nhỏ vùng vẽ tại vị trí hiện tại. Xem [Máy ảnh](../utilities/#camera).
- `Xoay trái` – Xoay vùng vẽ ngược chiều kim đồng hồ. Xem [Máy ảnh](../utilities/#camera).
- `Xoay phải` – Xoay vùng vẽ theo chiều kim đồng hồ. Xem [Máy ảnh](../utilities/#camera).
- `Toàn màn hình` – Bật hoặc tắt [chế độ toàn màn hình](../tools/full_screen)
- `Ẩn giao diện` – Ẩn mọi thứ trừ vùng vẽ. Để thoát chế độ này, nhấp nút `Thoát` ở góc dưới bên phải.
- `Trang tiếp theo` – Chuyển đến [trang](../pages) tiếp theo
- `Trang trước` – Chuyển đến [trang](../pages) trước
- `Chọn tất cả` – Chọn mọi phần tử trên vùng vẽ
- `Dán` – Dán nội dung từ bộ nhớ tạm
- `Công cụ 1–10` – Chuyển sang công cụ ở vị trí chỉ định trên thanh công cụ

Bạn có thể thay đổi bước xoay và thu phóng vùng vẽ trong `Cài đặt` → `Hành vi`.

---

## Chuột

### Cài đặt chuột

|        Thuộc tính | Mặc định | Mô tả                                                        |
| ----------------: | :------: | :----------------------------------------------------------- |
| Ẩn con trỏ khi vẽ |   true   | Ẩn con trỏ chuột khi vẽ để không che nét vẽ. |

### Phím tắt chuột

**Kích hoạt công cụ**:

- `Trái` – Khi giữ nút chuột trái. Mặc định là `Công cụ đang dùng`
- `Giữa` – Khi nhấn giữ con lăn chuột. Mặc định là `Công cụ Tay`
- `Phải` – Khi giữ nút chuột phải. Mặc định là `Vị trí thanh công cụ 2`
- `Quay lại` – Khi nhấp nút thứ tư ở cạnh bên trên một số loại chuột.
- `Tiến` – Khi nhấp nút thứ năm ở cạnh bên trên một số loại chuột.

**Thao tác tài liệu**:

_Theo mặc định, mọi thao tác trên tài liệu bằng chuột đều được đặt thành `Không`._

- `2× Trái`: Nhấp hai lần vào nút chuột trái
- `3× Trái`: Nhấp ba lần vào nút chuột trái
- `2× Giữa`: Nhấp hai lần vào con lăn chuột
- `3× Giữa`: Nhấp ba lần vào con lăn chuột
- `2× Phải`: Nhấp hai lần vào nút chuột phải
- `3× Phải`: Nhấp ba lần vào nút chuột phải
- `2× Quay lại`: Nhấp hai lần vào nút thứ tư ở cạnh chuột, nếu có
- `3× Quay lại`: Nhấp ba lần vào nút thứ tư ở cạnh chuột, nếu có
- `2× Tiến`: Nhấp hai lần vào nút thứ năm ở cạnh chuột, nếu có
- `3× Tiến`: Nhấp ba lần vào nút thứ năm ở cạnh chuột, nếu có

## Cảm ứng

### Cài đặt cảm ứng

|            Thuộc tính | Mặc định | Mô tả                                                                                                         |
| --------------------: | :------: | :------------------------------------------------------------------------------------------------------------ |
|        Cử chỉ cảm ứng |   true   | Cho phép di chuyển và thu phóng vùng vẽ bằng cử chỉ cảm ứng ngay cả khi đang chọn công cụ vẽ. |
| Di chuyển bằng cử chỉ |   true   | Dùng cử chỉ nhiều ngón tay để di chuyển vùng vẽ thay vì tương tác với nội dung ghi chú.       |

### Thao tác nhanh bằng cảm ứng

**Kích hoạt công cụ**:

- `Cảm ứng` – Khi chạm vào màn hình. Mặc định là `Công cụ đang dùng`

**Thao tác tài liệu**:

_Theo mặc định, mọi thao tác trên tài liệu bằng cảm ứng đều được đặt thành `Không`._

- `Thao tác khi nhấn hai lần`: Chạm hai lần
- `Thao tác khi nhấn ba lần`: Chạm ba lần
- `Chạm bằng hai ngón tay`: Chạm đồng thời bằng hai ngón tay
- `Chạm bằng ba ngón tay`: Chạm đồng thời bằng ba ngón tay

## Bàn phím {#keyboard}

Trong **Cài đặt → Đầu vào → Bàn phím**, dùng **Phím tắt nhấn giữ** để kích hoạt công cụ, **Chung** và **Dự án** để thao tác trên tài liệu, và **Nhãn** để [định dạng nhãn](#editing-a-label).

Chọn một thao tác rồi nhấn tổ hợp phím mới. Nếu một thao tác khác đã dùng tổ hợp đó, hãy đổi phím gán cho thao tác ấy trước. Dùng nút đặt lại để khôi phục giá trị mặc định.
Nếu sau khi cập nhật, phím tắt mặc định mới xung đột với phím tắt tùy chỉnh đã lưu thì phím tắt tùy chỉnh vẫn hoạt động. Cài đặt bàn phím hiển thị cả hai thao tác xung đột.

### Phím tắt khi nhấn giữ

_Không có cấu hình mặc định. Bạn có thể gán phím tùy ý cho các lệnh **kích hoạt công cụ**._

### Chung

- `Ctrl` + `N`: Tệp mới
- `Ctrl` + `Shift` + `N`: Tạo mới từ mẫu
- `Ctrl` + `Shift` + `S`: Xuất dữ liệu
- `Ctrl` + `Shift` + `E`: Xuất dưới dạng văn bản
- `Ctrl` + `Alt` + `Shift` + `E`: Xuất dưới dạng hình ảnh
- `Ctrl` + `Shift` + `P`: Xuất dưới dạng PDF
- `Ctrl` + `Alt` + `E`: Xuất dưới dạng SVG
- `Ctrl` + `Alt` + `P`: Mở gói
- `Ctrl` + `Alt` + `S`: Mở cài đặt
- `Escape` – Thoát

### Dự án

- `Ctrl` + `K`: Mở tìm kiếm
- `Ctrl` + `Z`: Hoàn tác
- `Ctrl` + `Y`: Làm lại
- `Ctrl` + `Shift` + `B`: Mở hộp thoại nền
- `Ctrl` + `S`: Lưu
- `Alt` + `S`: Đổi đường dẫn
- `Ctrl` + `+`: Phóng to
- `Ctrl` + `-`: Thu nhỏ
- `Ctrl` + `Shift` + `Left`: Xoay trái
- `Ctrl` + `Shift` + `Right`: Xoay phải
- Giữ `Shift` + `Space` rồi kéo bằng chuột hoặc bút cảm ứng để xoay quanh tâm vùng vẽ (có thể cấu hình trong Cài đặt → Đầu vào → Bàn phím → Dự án).
- `F11`: Toàn màn hình
- `F12`: Ẩn giao diện
- `Arrow Right`: Trang chiếu tiếp theo
- `Arrow Left`: Trang chiếu trước
- `Page Down`: Trang tiếp theo
- `Page Up`: Trang trước
- `Ctrl` + `Space`: Tạm dừng trình chiếu
- `Ctrl` + `A`: Chọn tất cả
- `Ctrl` + `V`: Dán
- `Ctrl` + (`1` - `0`): Chuyển sang công cụ

### Chỉnh sửa nhãn

Các phím tắt này có hiệu lực khi chỉnh sửa nhãn. Trên macOS và iOS, bạn cũng có thể dùng `Command` thay cho `Ctrl` trong các phím tắt mặc định của nhãn.

| Phím tắt                 | Văn bản có định dạng | Markdown       |
| ------------------------ | -------------------- | -------------- |
| `Ctrl` + `B`             | In đậm               | In đậm         |
| `Ctrl` + `I`             | In nghiêng           | In nghiêng     |
| `Ctrl` + `U`             | Gạch chân            | —              |
| `Ctrl` + `Shift` + `X`   | Gạch ngang chữ       | Gạch ngang chữ |
| `Ctrl` + dấu huyền ngược | —                    | Mã trong dòng  |
| `Ctrl` + `L`             | Căn trái             | —              |
| `Ctrl` + `E`             | Giữa                 | —              |
| `Ctrl` + `R`             | Căn phải             | —              |
| `Ctrl` + `J`             | Căn đều              | —              |

Chọn văn bản để định dạng hoặc dùng phím tắt trước khi nhập. Trong Markdown, phím tắt đặt dấu định dạng quanh phần đã chọn hoặc đặt con trỏ giữa các dấu.

## Bút cảm ứng

### Cài đặt bút cảm ứng

|                           Thuộc tính |             Các giá trị            | Mô tả                                                                                                                                             |
| -----------------------------------: | :--------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------ |
|                 Chỉ dùng bút cảm ứng |     Tự động, Luôn bật, Luôn tắt    | Tránh để lại nét ngoài ý muốn do tay hoặc chuột khi chỉ cho phép vẽ bằng bút cảm ứng.                                             |
| Hiện nút bật tắt chế độ chỉ dùng bút |             true, false            | Hiện nút bật tắt nhanh chế độ chỉ dùng bút trong trình chỉnh sửa khi Butterfly phát hiện bút cảm ứng.                             |
|                      Bỏ qua lực nhấn | Không bao giờ, Đầu tiên, Luôn luôn | Kiểm soát việc lực nhấn của bút có làm thay đổi nét vẽ hay không và giúp khắc phục số đo lực nhấn không chính xác của một số bút. |

### Thao tác nhanh bằng bút cảm ứng

Theo mặc định, bút cảm ứng được cấu hình với các lệnh **kích hoạt công cụ** sau.

- `Bút cảm ứng` – Dùng bút theo cách thông thường. Mặc định là `Công cụ đang dùng`
- `Bút cảm ứng đảo đầu` – Dùng bút ở chế độ đảo đầu. Mặc định dùng thiết lập tẩy đường dẫn của gói cơ bản (giữ nguyên các phím đã gán và lưu)
- `Nút thứ nhất` – Khi giữ nút chính của bút, nếu được hỗ trợ. Mặc định là `Vị trí thanh công cụ 3` (thường là tẩy đường dẫn)
- `Nút thứ hai` – Khi giữ nút phụ của bút, nếu được hỗ trợ. Mặc định là `Vị trí thanh công cụ 2`

_Theo mặc định, mọi **thao tác trên tài liệu** bằng bút cảm ứng đều được đặt thành `Không`._

- `2× Bút cảm ứng`: Chạm hai lần bằng bút cảm ứng
- `3× Bút cảm ứng`: Chạm ba lần bằng bút cảm ứng
- `2× Đầu ngược của bút cảm ứng`: Chạm hai lần bằng đầu ngược của bút cảm ứng
- `3× Đầu ngược của bút cảm ứng`: Chạm ba lần bằng đầu ngược của bút cảm ứng
- `2× Đầu tiên`: Chạm hai lần bằng bút cảm ứng trong khi giữ nút thứ nhất
- `3× Đầu tiên`: Chạm ba lần bằng bút cảm ứng trong khi giữ nút thứ nhất
- `2× Thứ hai`: Chạm hai lần bằng bút cảm ứng trong khi giữ nút thứ hai
- `3× Thứ hai`: Chạm ba lần bằng bút cảm ứng trong khi giữ nút thứ hai

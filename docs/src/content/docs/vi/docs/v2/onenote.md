---
title: Nhập từ Microsoft OneNote
---

:::note
Tính năng này chỉ có trong Butterfly 2.6.0-beta.1 trở lên.
:::

Butterfly có thể chuyển các phần và sổ tay đã đóng gói của Microsoft OneNote thành tài liệu Butterfly.

## Các loại tệp được hỗ trợ

Butterfly hỗ trợ các định dạng OneNote sau.

- `.one` — một phần riêng của OneNote
- `.onepkg` — sổ tay OneNote đã đóng gói chứa nhiều phần và nhóm phần

Để chuyển toàn bộ sổ tay, `.onepkg` thường là định dạng thuận tiện nhất. Dùng `.one` nếu bạn chỉ muốn chuyển một phần.

Hiện tại, Butterfly chưa thể nhập trực tiếp tệp `.onetoc2` riêng lẻ hoặc tệp ZIP tải từ OneNote trên web.

:::note
Giữ lại các tệp OneNote gốc cho đến khi bạn đã kiểm tra tài liệu nhập vào.
Quá trình nhập bao gồm chuyển đổi dữ liệu và một số tính năng OneNote không thể được thể hiện chính xác trong Butterfly.
:::

## Xuất từ ứng dụng OneNote trên máy tính

Hướng dẫn dưới đây áp dụng cho ứng dụng OneNote trên Windows đi kèm Microsoft 365 và các phiên bản Microsoft Office gần đây dành cho máy tính.

Trước khi xuất, hãy đợi OneNote đồng bộ xong sổ tay. Điều này đặc biệt quan trọng với sổ tay lưu trong OneDrive hoặc SharePoint.

### Xuất toàn bộ sổ tay

1. Mở sổ tay trong ứng dụng OneNote trên máy tính.
2. Chọn **Tệp** ở góc trên bên trái.
3. Chọn **Xuất dữ liệu**.
4. Trong **Xuất nội dung hiện tại**, chọn **Sổ tay**.
5. Trong **Chọn định dạng**, chọn **Gói OneNote (`*.onepkg`)**.
6. Chọn **Xuất dữ liệu**.
7. Chọn thư mục trên máy rồi nhập tên cho tệp xuất.
8. Chọn **Lưu**.

Bây giờ bạn có thể nhập tệp `.onepkg` vừa tạo vào Butterfly.

Gói này chứa các phần và nhóm phần của sổ tay. Butterfly dựa vào cấu trúc này để đặt tên và sắp xếp các trang đã nhập.

:::note
Các định dạng có sẵn có thể khác nhau giữa các phiên bản OneNote. Nếu không thấy **Gói OneNote (`*.onepkg`)**, hãy xuất riêng từng phần thành tệp `.one` theo hướng dẫn bên dưới.
:::

### Xuất một phần riêng lẻ

1. Mở sổ tay trong ứng dụng OneNote trên máy tính.

2. Chọn phần bạn muốn xuất.

3. Chọn **Tệp tin**.

4. Chọn **Xuất dữ liệu**.

5. Trong **Xuất nội dung hiện tại**, chọn **Phần**.

6. Trong **Chọn định dạng**, chọn **Phần OneNote (`*.one`)**.

   Tùy phiên bản OneNote, tùy chọn này có thể tên là **Phần OneNote 2010–2016 (`*.one`)**.

7. Chọn **Xuất dữ liệu**.

8. Chọn thư mục trên máy rồi nhập tên cho phần đó.

9. Chọn **Lưu**.

Lặp lại các bước này cho từng phần bạn muốn chuyển sang Butterfly.

Khi xuất từng phần riêng lẻ, toàn bộ cấu trúc phân cấp của sổ tay không được giữ trong cùng một tệp. Mỗi tệp `.one` được nhập riêng.

### Không xuất thành PDF nếu muốn nhập dưới dạng OneNote

Màn hình xuất của OneNote cũng có các định dạng như PDF và XPS. Các định dạng này chứa bản sao đã kết xuất của các trang và không giữ cấu trúc OneNote gốc.

Chọn `.one` hoặc `.onepkg` nếu bạn muốn Butterfly chuyển đổi nội dung có thể chỉnh sửa như văn bản, chữ viết tay, hình ảnh, bảng và tệp đính kèm.

Chỉ dùng tính năng nhập PDF khi bạn chỉ cần bản hiển thị của các trang OneNote mà không cần chỉnh sửa.

## Cách khác là tải sổ tay từ OneNote trên web

Microsoft cũng cho phép tải sổ tay xuống qua OneNote trên web.

Hiện tại, cách này chỉ áp dụng cho sổ tay lưu trong tài khoản OneDrive cá nhân. Bạn không thể dùng cách này cho sổ tay trong tài khoản OneDrive của cơ quan, trường học hoặc trong SharePoint.

1. Mở OneNote trên web bằng trình duyệt.
2. Tìm sổ tay trong danh sách sổ tay.
3. Nhấp chuột phải vào sổ tay.
4. Chọn **Xuất sổ tay**.
5. Xác nhận xuất.
6. Đợi tải sổ tay xuống hoàn tất.
7. Giải nén tệp ZIP đã tải.

Sổ tay sau khi giải nén thường chứa các tệp `.one` riêng cho từng phần và một tệp mục lục `.onetoc2`.

Butterfly hiện chưa thể nhập trực tiếp tệp ZIP đã tải xuống hoặc tệp `.onetoc2`. Hãy nhập lần lượt từng tệp `.one` tương ứng với các phần bên trong.

Để nhập toàn bộ sổ tay và giữ được nhiều hơn cấu trúc phân cấp, hãy ưu tiên xuất dạng `.onepkg` từ ứng dụng trên Windows nếu có tùy chọn này.

## Nhập tệp vào Butterfly

1. Mở Butterfly.
2. Mở tài liệu Butterfly hiện có hoặc tạo một tài liệu mới.
3. Mở hộp thoại **Thêm**.
4. Chọn **OneNote**.
5. Chọn tệp `.one` hoặc `.onepkg` đã xuất.
6. Đợi Butterfly đọc và chuyển đổi tệp.
7. Hoàn tất các hộp thoại liên quan đến bản in XPS được nhúng.
8. Kiểm tra các trang đã nhập.

Một tệp `.one` nhập một phần. Một tệp `.onepkg` có thể chứa nhiều phần và nhóm phần.

Butterfly tạo một trang cho mỗi trang OneNote được hỗ trợ và cố gắng giữ lại nội dung được hỗ trợ, bao gồm

- Văn bản và các định dạng văn bản cơ bản
- Chữ viết tay và nét mực
- Hình ảnh
- Bảng
- Tệp đính kèm
- Các trang tài liệu in nếu dữ liệu XPS có thể chuyển sang PDF

Tên phần và nhóm phần được dùng trong đường dẫn đến các trang đã nhập vào Butterfly.

## Giới hạn khi nhập

OneNote và Butterfly sử dụng các mô hình tài liệu khác nhau. Vì thế, trình nhập không thể bảo đảm mọi trang đều giống bản gốc đến từng pixel hoặc toàn bộ nội dung đều chỉnh sửa được.

Sau khi nhập, hãy đặc biệt kiểm tra các mục sau.

- Vị trí văn bản và cách ngắt dòng
- Phông chữ chưa được cài trên thiết bị hiện tại
- Định dạng phức tạp
- Bảng và nội dung lồng nhau
- Phương trình và các đối tượng OneNote ít gặp
- Tệp nhúng
- Nền trang
- Tài liệu đã in
- Liên kết nội bộ giữa các trang OneNote
- Các phần được bảo vệ bằng mật khẩu hoặc mã hóa

Ứng dụng có thể bỏ qua những đối tượng OneNote không được hỗ trợ hoặc không nhận dạng được. Cảnh báo của trình phân tích cũng có thể được lưu cùng tài liệu hoặc trang đã nhập.

Việc nhập sổ tay lớn có thể mất một lúc. Sổ tay chứa nhiều hình ảnh, tệp đính kèm hoặc tài liệu in cũng cần thêm bộ nhớ và dung lượng đĩa.

## Tài liệu in và tệp XPS

OneNote có thể lưu bản in của tệp đã chèn dưới dạng tệp XPS. Butterfly hiển thị các bản in này dưới dạng phần tử PDF nên trước tiên cần chuyển dữ liệu XPS thành PDF.

### Chuyển đổi tự động

Trên ứng dụng cài trực tiếp trên máy tính, Butterfly trước hết thử chạy lệnh sau.

```text
xpstopdf
```

Chỉ có thể chuyển đổi tự động khi đã cài `xpstopdf` và có thể gọi lệnh qua `PATH` của hệ thống.

Khi không tìm thấy lệnh hoặc chuyển đổi không thành công, Butterfly mở quy trình chuyển đổi thủ công.

Bản web của Butterfly không hỗ trợ tự động chuyển đổi XPS.

### Chuyển đổi thủ công

Khi Butterfly yêu cầu bạn chuyển đổi bản in XPS theo cách thủ công, hãy làm như sau.

1. Chọn **Chuyển đổi thủ công**.
2. Chọn **Xuất XPS**.
3. Lưu tệp `.xps` đã xuất ở nơi bạn dễ tìm.
4. Dùng ứng dụng bên ngoài để chuyển tệp XPS thành PDF.
5. Quay lại Butterfly.
6. Chọn **Chọn PDF đã chuyển đổi**.
7. Chọn tệp PDF tương ứng.

Butterfly kiểm tra xem tệp đã chọn có vẻ là PDF hợp lệ hay không trước khi tiếp tục nhập.

Hủy chọn tệp sẽ đưa bạn về hộp thoại chuyển đổi mà không hủy toàn bộ quá trình nhập OneNote.

Bạn cũng có thể chọn các tùy chọn sau.

- **Bỏ qua tệp này** — chỉ bỏ qua bản in hiện tại
- **Bỏ qua mọi tệp XPS** — bỏ qua tất cả bản in XPS còn lại và tiếp tục nhập phần còn lại của sổ tay
- **Xuất lại XPS** — lưu thêm một bản sao của tệp XPS hiện tại

Bỏ qua bản in XPS không làm bỏ qua trang OneNote hoặc hủy việc nhập phần còn lại của sổ tay. Chỉ tài liệu in liên quan bị bỏ qua.

:::caution[MuPDF và các tệp XPS của OneNote]
MuPDF không xử lý đúng các tệp XPS do OneNote tạo hoặc nhúng.

Không dùng các công cụ dựa trên MuPDF, kể cả `mutool`, để chuyển đổi những tệp này.
Hãy dùng công cụ chuyển XPS sang PDF khác.
:::

Khi nhiều trang bản in OneNote cùng tham chiếu một tài liệu XPS, Butterfly dùng lại PDF đã chuyển đổi để bạn không phải chuyển đổi nhiều lần.

## Khắc phục sự cố

### Không có tùy chọn OneNote trong Butterfly

Hãy bảo đảm bạn đang dùng phiên bản Butterfly hỗ trợ nhập OneNote. Trình nhập chấp nhận tệp có đuôi `.one` và `.onepkg`.

### OneNote không có định dạng `.onepkg`

Các định dạng xuất có sẵn phụ thuộc vào phiên bản OneNote và cấu hình tài khoản.

Thay vào đó, hãy xuất từng phần thành một tệp `.one`. Với sổ tay OneDrive cá nhân, bạn cũng có thể tải sổ tay qua OneNote trên web, giải nén rồi nhập riêng từng tệp `.one`.

### Butterfly yêu cầu `xpstopdf`

Sổ tay chứa ít nhất một tài liệu in được lưu dưới dạng XPS.

Cài `xpstopdf` và bảo đảm có thể gọi lệnh qua `PATH`, hoặc dùng quy trình chuyển đổi thủ công.

### Tệp PDF đã chuyển đổi bị từ chối

Hãy bảo đảm bạn chọn đúng tệp PDF đã chuyển đổi, tránh chọn tệp XPS gốc hoặc tệp chỉ được đổi tên.

Đổi đuôi tệp từ `.xps` thành `.pdf` không chuyển đổi tài liệu.

### Thiếu bản in sau khi nhập

Quá trình chuyển đổi XPS có thể đã thất bại hoặc tệp đã bị bỏ qua. Nhập lại sổ tay và cung cấp PDF đã chuyển đổi khi Butterfly hiển thị hộp thoại chuyển đổi.

### Một số nội dung bị thiếu hoặc có định dạng khác

Trình phân tích OneNote hoặc mô hình tài liệu của Butterfly có thể chưa hỗ trợ đối tượng đó. Giữ sổ tay OneNote gốc để so sánh với kết quả nhập.

## Lời cảm ơn

Tính năng nhập OneNote của Butterfly dùng các giao diện liên kết Dart và Flutter dựa trên [onenote.rs](https://github.com/msiemens/onenote.rs), trình phân tích tệp Microsoft OneNote mã nguồn mở viết bằng Rust.

Xin đặc biệt cảm ơn Matthias Siemens và tất cả những người đóng góp cho `onenote.rs` vì công sức tìm hiểu và triển khai các định dạng tệp OneNote.
Nếu không có dự án này, Butterfly sẽ không thể nhập trực tiếp tệp OneNote.

`onenote.rs` là dự án mã nguồn mở độc lập, không liên kết với Microsoft và không được Microsoft bảo trợ.

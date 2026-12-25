---
title: Hỗ trợ bút cảm ứng
---

Trang này tổng hợp cách Butterfly hiện xử lý đầu vào từ bút cảm ứng.

## Nền tảng được hỗ trợ

- **Android / thiết bị di động** là nền tảng bút cảm ứng hoạt động tốt nhất và được hỗ trợ chính hiện nay.
- **Máy tính (Linux)** hiện bị giới hạn bởi khả năng hỗ trợ đầu vào của Flutter đối với bút cảm ứng.
- **Web** thường là lựa chọn dự phòng tốt khi bút cảm ứng hoạt động không ổn định trên máy tính.

## Cài đặt liên quan đến bút cảm ứng

Bạn có thể tìm các tùy chọn cho bút cảm ứng trong **Cài đặt → Đầu vào → Bút cảm ứng**.

Xem [Cài đặt](../settings/#inputs-and-view) để biết các tùy chọn khác về đầu vào và hiển thị.

- **Chỉ nhập bằng bút cảm ứng** (thay đổi trong 2.5) giúp tránh vô tình vẽ bằng ngón tay hoặc chạm màn hình khi dùng bút.
- **Bật chế độ chỉ dùng bút khi phát hiện bút cảm ứng** kích hoạt nút chuyển nhanh sang chế độ chỉ dùng bút khi phát hiện bút. Bạn vẫn có thể tắt tùy chọn này trong **Cài đặt → Đầu vào → Bút cảm ứng**.
- **Bỏ qua lực nhấn** hữu ích khi dữ liệu lực nhấn không đáng tin cậy. Cài đặt này giúp xử lý trường hợp Firefox báo sai lực nhấn ở lần nhập đầu tiên.
- **Kiểm tra đầu vào** cho phép xem các sự kiện con trỏ hoặc bút cảm ứng mà thiết bị đang báo.

## Phím tắt bút cảm ứng và kiểm tra con trỏ

Butterfly hỗ trợ phím tắt bút cảm ứng (cách gán nút có thể khác nhau tùy thiết bị và hệ điều hành). Nếu phím tắt không hoạt động như mong đợi, trước hết hãy mở **Kiểm tra đầu vào** và xem giá trị các nút.

Bạn có thể gán các nút để [kích hoạt công cụ và thao tác trên tài liệu](../shortcuts/#tool-activators).

- **Nút chính** thường hiển thị là `10` (`2`)
- **Nút phụ** thường hiển thị là `100` (`4`) hoặc `100000` (`32`)

Đây là các giá trị ánh xạ bit từ cờ nút của con trỏ.

## Giới hạn đã biết của bộ khung phát triển

Một số sự cố bút cảm ứng bắt nguồn từ cách Flutter xử lý đầu vào, không trực tiếp từ Butterfly.

- Theo dõi sự cố S Pen trên Android tại [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Sự cố bút cảm ứng trên Linux được ghi nhận tại [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Nếu bạn gặp sự cố, hãy báo trong mục vấn đề của Butterfly kèm nền tảng, mẫu thiết bị và phiên bản ứng dụng.

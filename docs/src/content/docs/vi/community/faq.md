---
title: Câu hỏi thường gặp
---

Dưới đây là một số câu hỏi thường gặp.

## Web

### Làm sao để cài đặt phiên bản web?

Bạn có thể cài bản web bằng cách nhấp nút cài đặt trên thanh tiêu đề.
Sau đó, bạn có thể dùng ứng dụng ngoại tuyến.

### Butterfly không tải được trong Brave

Nếu dùng Brave và đã đặt tùy chọn “Block Fingerprinting” trong Shields thành “Aggressive”, bạn cần đổi sang “Standard” hoặc chỉ chọn “Block Fingerprinting”.
Nhấp biểu tượng khiên trên thanh địa chỉ để thay đổi cài đặt.
Hãy thử cập nhật trình duyệt lên phiên bản mới nhất.

## Di động

### Không nhận diện được S Pen

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Xem [Hỗ trợ bút cảm ứng](/docs/v2/stylus-support/) để biết cách hoạt động hiện tại và giải pháp tạm thời.

Tôi dùng cơ chế nhập liệu do Flutter cung cấp.
Theo dõi sự cố này tại [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly chạy chậm

Butterfly được tối ưu hóa sau mỗi lần cập nhật, nhưng đôi khi sự cố có thể bắt nguồn từ thiết bị của bạn.

1. Trước hết, hãy tắt chế độ tiết kiệm pin của thiết bị.
2. Sau đó, đặt tần số quét màn hình ở mức cao nhất có thể (nếu thiết bị hỗ trợ).

Nhờ đó Butterfly có thể làm mới nhanh hơn và phản hồi tốt hơn.

Nếu các bước trên không giúp ích, hãy phản ánh qua Matrix (khuyên dùng), Discord hoặc GitHub.

### Butterfly khởi động lại trong nền

Tắt tính năng tối ưu hóa pin cho Butterfly.  
Để tiết kiệm điện, tính năng tối ưu hóa pin hạn chế hoạt động bình thường của ứng dụng chạy nền.

Samsung và một số hãng khác thường hạn chế mạnh mức dùng pin của các ứng dụng hay gặp sự cố hoặc làm thiết bị quá nóng.

Nếu chưa biết cách tắt tính năng tối ưu hóa pin cho Butterfly, bạn có thể tham khảo [Dont kill my app!](https://dontkillmyapp.com/)

### Hỗ trợ iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly có bản xem trước trên iOS. Nhấp [vào đây](https://butterfly.linwood.dev/downloads/ios) để tải xuống. Xem lý do ứng dụng chưa có trên App Store [tại đây](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878).

## Máy tính

### Không nhận diện được thao tác bút cảm ứng

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Xem [Hỗ trợ bút cảm ứng](/docs/v2/stylus-support/) để biết cách hoạt động hiện tại, cài đặt và liên kết tới báo cáo sự cố.

Tôi dùng cơ chế nhập liệu do Flutter cung cấp.
Đã có báo cáo để theo dõi sự cố này.
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Những sự cố này đã có từ khá lâu. Hiện tại, bản web có thể hoạt động bình thường.

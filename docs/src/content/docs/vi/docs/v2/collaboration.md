---
title: Cộng tác
---

:::caution[🧪 Thử nghiệm]

Bạn cần bật tùy chọn thử nghiệm để dùng tính năng này. Đọc thêm [tại đây](/community/nightly#experiments).
Mọi nội dung trong phần này đều có thể thay đổi.

:::

## Giới thiệu

Butterfly hỗ trợ cộng tác từ phiên bản 2.0 beta. Điều này có nghĩa là bạn có thể cùng nhiều người chỉnh sửa một tệp cùng lúc. Tính năng này hữu ích khi bạn muốn cùng người khác làm việc trên một tài liệu.

## Tùy chọn cộng tác

Mở **Tùy chọn cộng tác** trong **Cài đặt → Hành vi** hoặc dùng nút bánh răng khi bắt đầu, tham gia hay xem phiên cộng tác. Chọn **Lưu làm mặc định** để dùng các lựa chọn này trong những phiên sau, hoặc **Lưu cho phiên này** để áp dụng riêng cho kết nối hiện tại.

- **Đồng bộ thanh công cụ** chia sẻ các thay đổi trên thanh công cụ. Theo mặc định, tùy chọn này tắt.
- **Đồng bộ trang hiện tại** giúp mọi người cùng chuyển trang. Theo mặc định, tùy chọn này tắt để người tham gia có thể làm việc trên các trang khác nhau. Mọi chỉnh sửa vẫn được cập nhật trên trang nơi bạn thực hiện.
- **Đồng bộ khu vực hiện tại** giúp mọi người chuyển khu vực cùng nhau khi đã bật **Đồng bộ trang hiện tại**. Theo mặc định, tùy chọn này tắt.
- **Hiện con trỏ của người cộng tác** và **Hiện bản xem trước trực tiếp** xác định hoạt động của người khác mà bạn thấy trên trang hiện tại. Cả hai đều bật theo mặc định. Ẩn bản xem trước trực tiếp có thể cải thiện hiệu suất trên thiết bị chậm.

Để đồng bộ thanh công cụ, trang hay khu vực, cả người gửi và người nhận đều phải bật tùy chọn tương ứng. Cài đặt riêng của phiên sẽ hết hiệu lực khi bạn ngắt kết nối.

## Swamp

Swamp là giao thức cho phép bạn chia sẻ tài liệu với người khác qua máy chủ từ xa. Cách này hữu ích khi người kia không ở cùng mạng với bạn. Máy chủ chỉ làm trung gian kết nối và không thể đọc dữ liệu vì tất cả dữ liệu đều được mã hóa đầu cuối.

### Thiết lập Swamp

Truy cập [trang web Swamp](https://swamp.linwood.dev) để tạo máy chủ Swamp.
Nhập URL máy chủ vào màn hình cộng tác. URL cần có dạng `wss://example.com` hoặc `ws://example.com`. Lưu ý rằng bản web chỉ cho phép kết nối bảo mật. Hãy bảo đảm bạn có thể truy cập máy chủ từ Internet.

Bây giờ, chỉ cần nhấp `Bắt đầu` để khởi động máy chủ. Bạn có thể dùng liên kết được cung cấp để chia sẻ tài liệu với người khác. Họ chỉ cần nhập liên kết vào hộp thoại kết nối rồi nhấp `Kết nối`. Sau khi kết nối với máy chủ, họ có thể chỉnh sửa tài liệu.

Butterfly thử tham gia với tư cách khách khi bạn nhấp **Kết nối** hoặc mở liên kết mời. Nếu máy chủ yêu cầu xác thực, Butterfly mở hộp thoại để bạn nhập mã truy cập.

Để tổ chức phiên, bạn có thể cần mã có quyền tạo phòng. Để yêu cầu mã khi tạo phòng nhưng vẫn cho khách tham gia, hãy cấu hình nguồn xác thực rồi đặt `SWAMP_AUTH_REQUIRE_CONNECTION=false` và `SWAMP_AUTH_REQUIRE_CREATE=true`. Xem [cài đặt xác thực Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Dùng **Ghi nhớ mã cho máy chủ này** để lưu mã trong kho bảo mật sau khi kết nối thành công. Butterfly ghi nhớ riêng mã tạo phòng và mã tham gia. Để quên một mã, hãy bỏ chọn ô này vào lần kết nối tiếp theo bằng mã đó. Liên kết mời không chứa mã truy cập.

## WebSocket

Butterfly sử dụng máy chủ WebSocket chạy trên máy tính của bạn. Máy chủ này phải truy cập được từ Internet hoặc mạng cục bộ. Máy khách sẽ kết nối với máy chủ này. Máy chủ đồng bộ mọi thay đổi và sự kiện với tất cả máy khách.

### Thiết lập máy chủ

:::note

Bản web không hỗ trợ tính năng máy chủ này.

:::

Trước hết, bật tính năng cộng tác thử nghiệm trong phần cài đặt. Sau đó, mở tài liệu bạn muốn chia sẻ. Nhấp nút chia sẻ ở góc trên bên trái, ngay bên phải tiêu đề. Một hộp thoại sẽ mở ra. Nhấp `Khởi động máy chủ`.

Theo mặc định, máy chủ lắng nghe trên tất cả giao diện mạng ở cổng `28005`. Bạn có thể thay đổi thiết lập này trong hộp thoại. Hãy bảo đảm máy khách có thể truy cập máy chủ này.
Trong mạng cục bộ, tính năng này thường hoạt động ngay. Nếu muốn truy cập máy chủ từ Internet, bạn cần chuyển tiếp cổng trên bộ định tuyến. Xem thêm thông tin [tại đây](https://en.wikipedia.org/wiki/Port_forwarding/).

Nếu không thể chuyển tiếp cổng, bạn có thể dùng một dịch vụ như [ngrok](https://ngrok.com/). Dịch vụ này tạo đường hầm đến máy chủ cục bộ. Cách này hữu ích khi bạn muốn chia sẻ tài liệu với người khác.

Với ngrok, câu lệnh có dạng như sau.

```bash
ngrok http 28005
```

### Kết nối với máy chủ

Bây giờ bạn cần kết nối với máy chủ. Vào trang chủ và nhấp nút dấu cộng như khi tạo tài liệu mới. Bạn sẽ thấy mục mới có tên `Kết nối`.

Nhấp vào đó để mở hộp thoại. Nhập URL kết nối tại đây.
Nếu ở cùng mạng, bạn có thể dùng địa chỉ IP cục bộ của máy tính đang chạy máy chủ.
URL cần có dạng `ws://{ip}:28005`. Thay `{ip}` bằng địa chỉ IP của máy tính. Bạn có thể tìm địa chỉ IP bằng lệnh `ipconfig` trên Windows hoặc `ifconfig` trên Linux. Trên Android, bạn có thể tìm địa chỉ IP trong cài đặt Wi-Fi.

Nếu không ở cùng mạng, bạn cần dùng địa chỉ IP công cộng của máy tính. Bạn có thể tìm địa chỉ này bằng cách tra `what is my IP` trên công cụ tìm kiếm yêu thích. URL có dạng như trên, nhưng dùng địa chỉ IP công cộng.

Nếu dùng ngrok, cách thiết lập hơi khác. Thay `https` bằng `wss` rồi thêm cổng `:28005` ở cuối. URL cần có dạng `wss://{random}:28005`. Thay phần ngẫu nhiên bằng giá trị ngrok cung cấp.

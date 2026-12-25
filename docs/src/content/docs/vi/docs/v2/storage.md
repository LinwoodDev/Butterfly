---
title: Lưu trữ
sidebar_position: 2
---

Butterfly có nhiều cách lưu ghi chú.
Bạn có thể dùng bộ nhớ thiết bị hoặc bộ nhớ đám mây (WebDAV).

## Thư mục dữ liệu {#data-directory}

Thư mục dữ liệu là nơi lưu tài liệu, mẫu và gói.
Trên máy tính, bạn có thể tìm thư mục này ở `~/Documents/Linwood/Butterfly`.
Trên thiết bị di động, thư mục nằm ở `getExternalFilesDir(null)/Linwood/Butterfly`.
Bạn cũng có thể thay đổi trong [Cài đặt → Dữ liệu](../settings/#data-and-connections).

Trong đó có các thư mục `Documents`, `Templates` và `Packs`.

Thay đổi **Cài đặt → Dữ liệu → Thư mục dữ liệu** sẽ di chuyển dữ liệu ứng dụng hiện có sang thư mục mới. Để duyệt thêm thư mục mà vẫn giữ thư mục này, hãy thêm kết nối cục bộ.

## Kết nối cục bộ {#local}

Trên ứng dụng cài đặt trực tiếp, mở **Cài đặt → Kết nối → Thêm kết nối → Cục bộ**.
Chọn tên và thư mục cơ sở rồi chọn **Tạo**. Thêm một kết nối cho mỗi vị trí lưu trữ bạn muốn duyệt. Dùng **Nguồn** trong màn hình tệp để chuyển giữa bộ nhớ mặc định và các kết nối của bạn. Bạn cũng có thể chọn kết nối mặc định trong Cài đặt.

Theo mặc định, kết nối có thư mục cơ sở `/mnt/data/notes` lưu ghi chú ở `/mnt/data/notes/Documents`, mẫu ở `/mnt/data/notes/Templates` và gói ở `/mnt/data/notes/Packs`. Mở **Nâng cao** để thay đổi các thư mục này.

| Thư mục tài liệu                                            | Nơi lưu ghi chú                         |
| ----------------------------------------------------------- | --------------------------------------- |
| Trống                                                       | Đã tắt thư mục tài liệu cho kết nối này |
| `Documents` (Mặc định)                   | `/mnt/data/notes/Documents`             |
| `myfolder`                                                  | `/mnt/data/notes/myfolder`              |
| `.`                                                         | Trực tiếp trong `/mnt/data/notes`       |
| `/mnt/other/notes` (đường dẫn tuyệt đối) | `/mnt/other/notes`                      |

Các trường thư mục Mẫu và Gói cũng áp dụng quy tắc tương tự. Để trống trường sẽ tắt loại thư mục này cho kết nối hiện tại mà không tạo thư mục thay thế. Dùng `.` để lưu tệp trực tiếp trong thư mục cơ sở.
Nếu để trống thư mục cơ sở, mọi thư mục đang bật đều phải dùng đường dẫn tuyệt đối.
Chọn thư mục cho phép bạn truy cập thư mục đó mà không nhập hoặc di chuyển các tệp hiện có. Các kết nối hiện có vẫn giữ nguyên cấu trúc thư mục đã cấu hình.

Đường dẫn **trong màn hình tệp** là đường dẫn tương đối so với thư mục Documents của nguồn đã chọn. Ví dụ, `/myfolder/note.bfly` trong một kết nối có thư mục Documents là `/mnt/data/notes` tương ứng với `/mnt/data/notes/myfolder/note.bfly` trên đĩa.
Đừng nhập đường dẫn đầy đủ trên thiết bị vào màn hình tệp hoặc thư mục ghi chú của một mẫu.
Hãy nhập đường dẫn trên thiết bị trong cài đặt thư mục của kết nối.

### Mở và xóa kết nối

Ghi chú mở từ một kết nối sẽ hiển thị `@connection_name` sau đường dẫn để xác định nguồn. Ghi chú `.bfly` hoặc `.tbfly` mở từ trình quản lý tệp của thiết bị dùng đường dẫn trên thiết bị và lưu trở lại chính tệp đó. Trường hợp này không cần tên kết nối. Khi bạn nhập định dạng khác, ứng dụng sẽ tạo ghi chú Butterfly mới lúc lưu.

Xóa kết nối chỉ xóa cấu hình kết nối đó khỏi Butterfly. Thao tác này không xóa hoặc di chuyển ghi chú, mẫu hay gói trong các thư mục đã kết nối. Thêm lại kết nối để duyệt chúng. Nếu đã xóa kết nối của tài liệu đang mở, bạn không thể lưu vào kết nối đó nữa. Hãy kết nối lại hoặc xuất ghi chú sang thư mục khác.

## Web {#web}

Dữ liệu ứng dụng được lưu trong trình duyệt của bạn. Dữ liệu nằm trong bộ nhớ cục bộ.
Mở công cụ dành cho nhà phát triển trong trình duyệt để xem dữ liệu.

## Nền tảng gốc

Theo mặc định, ứng dụng lưu dữ liệu trong thư mục con “Linwood/Butterfly” của thư mục tài liệu. Ứng dụng tạo thư mục này khi bạn lưu dữ liệu lần đầu. Bạn có thể thay đổi thư mục này trong phần cài đặt.

## Lưu trữ từ xa {#remote}

:::note

Bản web không có tính năng này.

:::

Bạn có thể lưu dữ liệu ứng dụng trên máy chủ từ xa. Tính năng này hữu ích khi bạn muốn chia sẻ dữ liệu với người khác hoặc dùng nhiều máy tính. Hiện tại chỉ hỗ trợ giao thức `WebDAV`.

Để thêm máy chủ từ xa, mở [Cài đặt → Kết nối](../settings/#data-and-connections) rồi thêm kết nối.
Thêm URL máy chủ từ xa, tên người dùng và mật khẩu. Sau đó, bạn có thể chỉ định thư mục lưu dữ liệu.

Để lấy URL WebDAV, hãy xem tài liệu sau.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (URL có dạng `https://nextcloud.example.com/remote.php/dav/files/username/`, thay `username` và `nextcloud.example.com` bằng các giá trị phù hợp)

### Hướng dẫn cho Nextcloud

#### Cách lấy URL

1. Vào `Files`
  ![](@assets/img/webDAV/URLstep1.png)
2. Nhấn nút `Files settings` ở cuối thanh bên
  ![](@assets/img/webDAV/URLstep2.png)
3. Cuộn xuống mục `WebDAV` rồi sao chép toàn bộ URL hiển thị trong đó
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Chuyển sang Butterfly và dán URL vào ô nhập URL
  ![](@assets/img/webDAV/URLstep5.png)

#### Cách lấy mật khẩu và tên người dùng

1. Nhấn ảnh hồ sơ ở góc màn hình để mở thông tin tài khoản Nextcloud
2. Sau đó, nhấn `Settings`
  ![](@assets/img/webDAV/Name1.png)
3. Trong thẻ Bảo mật, cuộn xuống `Devices & sessions`
4. Nhập tên tùy ý vào ô tên ứng dụng
   - “Butterfly Connection” là một tên rõ ràng và dễ nhận biết.
5. Nhấn nút `Create new app password`
  ![](@assets/img/webDAV/Name2.png)
6. Sau khi xác thực, sao chép tên người dùng đi kèm mật khẩu ứng dụng trên trang rồi dán vào ô tên người dùng trong Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Cuối cùng, sao chép mật khẩu và dán vào ô mật khẩu trong Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Hoàn tất thiết lập kết nối

Sau khi hoàn tất các bước trên, nhấn nút `Kết nối`.

Nếu làm đúng, bạn sẽ thấy các mục mới phía dưới trong cửa sổ bật lên.
![Hai ô nhập mới xuất hiện ở cuối danh sách trong cửa sổ bật lên](@assets/img/webDAV/Directory1.jpg)

Đặt tên tùy ý cho kết nối này trong ô `Tên`.

Trong ô `Thư mục`, nhập vị trí bạn muốn Butterfly lưu dữ liệu trên đám mây này.

Ví dụ,
nếu nhập `ButterflyDocs` vào ô `Thư mục`, Butterfly sẽ lưu tất cả các tệp của bạn trong thư mục `ButterflyDocs` trên đám mây.

:::note

- Để tránh sự cố, không dùng ký tự đặc biệt trong tên thư mục
- Butterfly sẽ tạo thư mục nếu chưa có
:::

Sau khi nhập tên thư mục mà bạn muốn Butterfly lưu ghi chú, nhấn `Tạo`.

Vậy là xong. Bây giờ bạn có thể đồng bộ với đám mây. 🎉

### Đồng bộ ngoại tuyến {#offline}

Tính năng này cho phép chỉnh sửa tệp trên máy chủ từ xa ngay cả khi bạn ngoại tuyến.
Mở menu bật lên của tệp hoặc thư mục rồi nhấp `Đồng bộ`. Ứng dụng sẽ tải tệp hoặc thư mục đó xuống và lưu cục bộ. Để đồng bộ toàn bộ thư mục gốc, nhấp dấu kiểm trong hộp thoại tạo, hoặc nhấp kết nối từ xa trong phần cài đặt rồi nhấp dấu kiểm ở mục quản lý.

Có một số hạn chế sau.

- Bạn không thể xóa tệp hoặc thư mục khi ngoại tuyến.
- Bạn không thể thêm, chỉnh sửa hoặc xóa mẫu khi ngoại tuyến.

## Cách lưu trữ khác

Nếu dùng ứng dụng cài trên thiết bị, bạn cũng có thể đồng bộ thư mục ứng dụng với nền tảng yêu thích.
Google Drive có [ứng dụng chính thức](https://www.google.com/drive/download/) cho Windows và các ứng dụng không chính thức trên Play Store.
Trên Linux, bạn cũng có thể dùng hệ thống lưu trữ từ xa tích hợp sẵn rồi chuyển thư mục dữ liệu đến đó hoặc nhấp nút thêm kết nối để thêm bộ nhớ ngoài.

## Các loại tệp được hỗ trợ {#supported-file-types}

Butterfly hỗ trợ nhập SVG, Butterfly Note (.bfly) và Butterfly Raw Note (.tbfly).

Xem [Nhập dữ liệu](../importing/) và [Xuất dữ liệu](../exporting/) để biết cách đưa tệp vào tài liệu hoặc tạo tệp đầu ra.

### Ghi chú Butterfly (.bfly)

Đây là định dạng được khuyên dùng để lưu ghi chú.

Đây là tệp nén ZIP chứa thông tin về ghi chú, chủ yếu ở dạng tệp JSON.
Các tệp JSON bên trong không được tối ưu để người dùng đọc trực tiếp ở dạng thô.

### Ghi chú Butterfly dạng thô (.tbfly)

Nên dùng loại tệp này với phần mềm quản lý phiên bản như Git.

Đây là tệp _JSON_, **không** phải tệp nén ZIP.
Toàn bộ thông tin của ghi chú nằm trong một tệp JSON duy nhất được trình bày gọn gàng, dễ đọc. Tệp này tải chậm hơn tệp Butterfly Note thông thường.

### SVG

Loại tệp này không lưu thông tin về ghi chú!
Khi nhập tệp này, Butterfly coi toàn bộ tệp là một hình ảnh.

_CHỈ_ dùng khi bạn không muốn chỉnh sửa ghi chú bằng Butterfly.

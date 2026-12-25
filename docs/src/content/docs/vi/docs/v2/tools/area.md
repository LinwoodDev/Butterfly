---
title: Công cụ «Khu vực»
---

Công cụ Khu vực cho phép tạo, chỉnh sửa và xóa khu vực.

Xem [Khu vực](../../areas) để biết tổng quan về cách sử dụng.

## Hành động

| Chuột                     | Chạm                  | Thao tác                                  |
| :------------------------ | :-------------------- | :---------------------------------------- |
| Kéo từ chỗ trống          | Kéo từ chỗ trống      | Tạo khu vực mới                           |
| Kéo bên trong khu vực     | Kéo bên trong khu vực | Di chuyển khu vực cùng nội dung bên trong |
| Nhấp vào khu vực          | Chạm vào khu vực      | Hiện các tay nắm để đổi kích thước        |
| Kéo một tay nắm           | Kéo một tay nắm       | Thay đổi kích thước khu vực               |
| Giữ nút chuột giữa và kéo | Hai ngón tay          | Di chuyển vùng vẽ                         |
| Giữ **Ctrl** và kéo       | Nhấn giữ rồi kéo      | Tạo khu vực bên trong một khu vực khác    |
| Nhấp chuột phải           | Nhấn giữ rồi thả      | Chỉnh sửa khu vực                         |

## Cài đặt {#configuration}

|       Thuộc tính | Mặc định | Mô tả                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| ---------------: | :------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|      Yêu cầu tên |   false  | Có hỏi tên trước khi tạo hay không.                                                                                                                                                                                                                                                                                                                                                                                           |
|          Màu sắc | Chưa đặt | Màu hiển thị khu vực, nếu có.                                                                                                                                                                                                                                                                                                                                                                                                 |
|    Cài đặt trước | không có | Các thiết lập sẵn về kích thước và tỉ lệ trong phần điều chỉnh kích thước khu vực.                                                                                                                                                                                                                                                                                                                                            |
|       Chiều rộng |    `0`   | Chiều rộng cố định của khu vực mới. Nếu đặt thành `0`, ứng dụng sẽ bỏ qua cài đặt này.                                                                                                                                                                                                                                                                                                                        |
|        Chiều cao |    `0`   | Chiều cao cố định của khu vực mới. Nếu đặt thành `0`, ứng dụng sẽ bỏ qua cài đặt này.                                                                                                                                                                                                                                                                                                                         |
| Tỷ lệ khung hình |    `0`   | Tỉ lệ khung hình cố định của khu vực mới. Chọn một giá trị có sẵn từ nhóm nút lựa chọn hoặc nhập giá trị tùy chỉnh vào ô. Tỉ lệ khung hình bằng chiều rộng chia cho chiều cao. Nếu giá trị nhỏ hơn `1`, chiều cao sẽ lớn hơn chiều rộng. Nếu lớn hơn `1`, chiều rộng sẽ lớn hơn chiều cao. Nếu đặt thành `0`, ứng dụng sẽ bỏ qua cài đặt này. |

Có ba thiết lập tỉ lệ khung hình sẵn có.

- Vuông (1:1)
- Trang dọc (1/sqrt(2)) - Tỉ lệ mặc định của trang A4 theo chiều dọc.
- Trang ngang (sqrt(2)) - Tỉ lệ mặc định của trang A4 theo chiều ngang.

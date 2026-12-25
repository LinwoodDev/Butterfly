---
title: Công cụ «Chọn»
---

Dùng công cụ Chọn để chọn một hoặc nhiều phần tử trên vùng vẽ rồi di chuyển, đổi kích thước hoặc mở [menu ngữ cảnh](../../context_menu) của chúng. Chọn chế độ **Hình chữ nhật** để kéo một vùng chọn hình chữ nhật hoặc **Thòng lọng** để vẽ quanh nội dung có hình dạng bất quy tắc.

Sau khi chọn phần tử, mở thuộc tính để chỉnh sửa các giá trị như vị trí và góc xoay. Menu ngữ cảnh cung cấp các thao tác với bộ nhớ tạm, thứ tự sắp xếp, lớp, bộ sưu tập và xuất dữ liệu. Nhấn giữ một chỗ trống trên vùng vẽ để dán nội dung từ bộ nhớ tạm vào đó.

## Cài đặt

| Thuộc tính                 |         Mặc định         | Mô tả                                                                                           |
| -------------------------- | :----------------------: | ----------------------------------------------------------------------------------------------- |
| Chế độ                     |       Hình chữ nhật      | Chế độ chọn. Có thể chọn Hình chữ nhật hoặc Thòng lọng                          |
| Chế độ nhận diện điểm chạm | Chạm vào bất kỳ phần nào | [Chế độ chạm vào hình](#hit-mode)                                                               |
| Đổi kích thước theo tỷ lệ  |             —            | Mở rộng phần này để chọn những phần của phần tử đã chọn cần co giãn theo tỉ lệ. |

Mục **Đổi kích thước theo tỉ lệ** có hai tùy chọn độc lập.

| Tùy chọn             | Mặc định | Mô tả                                                                                                                                          |
| -------------------- | :------: | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| Giữ tỷ lệ khung hình |    Tắt   | Giữ nguyên tỉ lệ của các phần tử đã chọn khi đổi kích thước. Khi tùy chọn này tắt, giữ Shift để cố định tỉ lệ. |
| Co giãn độ rộng nét  |    Tắt   | Điều chỉnh chiều rộng nét của phần tử theo tỉ lệ khi đổi kích thước.                                                           |

Nút khóa trên đường viền vùng chọn chỉ giới hạn di chuyển. Nút này không ảnh hưởng đến việc giữ tỉ lệ khung hình.

### Chế độ nhận diện điểm chạm {#hit-mode}

Xác định phần bạn cần chạm vào để chọn phần tử.

Lưu ý rằng Chạm vào cạnh và Chạm vào bất kỳ phần nào chỉ áp dụng cho [hình](../shape) và [đa giác](../polygon).

|                            Chế độ | Mô tả                                                                                   |
| --------------------------------: | :-------------------------------------------------------------------------------------- |
|                      Chọn toàn bộ | Vùng chọn phải bao trọn phần tử.                                        |
|            Chọn khi chạm vào cạnh | Ứng dụng chọn hình khi vùng chọn cắt bất kỳ cạnh nào của hình.          |
| Chọn khi chạm vào bất kỳ phần nào | Ứng dụng chọn hình khi có bất kỳ phần nào của hình nằm trong vùng chọn. |

---
title: Công cụ «Bút vẽ»
---

Công cụ này cho phép bạn vẽ nét trên vùng vẽ vô hạn!

Nét vẽ là các đường bạn tạo ra bằng bút.

Trong thuộc tính công cụ, chọn màu đơn, chuyển sắc, hình ảnh hoặc SVG cho nét vẽ và phần tô. Xem [Cách tô](../../paints/) để biết cài đặt của từng loại.

Công cụ Bút vẽ có nhiều thuộc tính đến mức bạn có thể biến nó thành bút đánh dấu!

## Cách dùng ~~bút~~ bút đánh dấu

Bạn có thể dùng công cụ Bút vẽ làm bút đánh dấu nếu muốn!

### Làm theo các bước sau hoặc xem video bên dưới

Trước hết, thêm một bút mới vào thanh công cụ

1. Nhấn nút + trên thanh công cụ!
2. Thêm bút
3. Nhấn giữ biểu tượng bút mới để di chuyển
   - Lưu ý khi di chuyển công cụ, hãy điều chỉnh cài đặt trong thẻ Hành vi để từng đầu vào kích hoạt đúng công cụ.

Sau đó, điều chỉnh bút mới

1. Nhấn lại bút mới để mở bảng thuộc tính
2. Nhấn đúp vào tên công cụ để đổi tên bút.
3. Sau khi đổi tên bút thành bút đánh dấu, nhấn biểu tượng để đổi sang hình bút đánh dấu.

Cuối cùng, sau khi chỉnh sửa hình thức của công cụ, đã đến lúc điều chỉnh các thuộc tính!

1. Đặt chiều rộng nét thành một giá trị lớn, chẳng hạn như 50.
   Bút đánh dấu vốn có nét to
2. Đặt độ thu nhỏ nét thành 0.  
   Nét bút đánh dấu có chiều rộng cố định.
3. Đặt độ làm mịn thành 0.  
   Bút đánh dấu không cần làm mịn nét.
4. Đặt độ ổn định nét ở mức tối đa (1)  
   để nét bút đánh dấu trông thẳng hơn :]
5. Đặt [độ mờ đục của màu tô](../../paints/#solid-color) thành 50 hoặc gần mức đó.
   Nhờ vậy, các nét bên dưới phần đánh dấu vẫn hiện rõ.

### Video này minh họa các bước ở trên

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Trình duyệt của bạn không hỗ trợ thẻ video.
</video>

**Chúc mừng, bạn đã có bút đánh dấu!**

## Cài đặt

|          Thuộc tính |                 Mặc định                 | Mô tả                                                                                                                                  |
| ------------------: | :--------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------- |
| Phụ thuộc thu phóng |                   false                  | Thay đổi chiều rộng nét theo mức thu phóng.                                                                            |
|       Gộp đường dẫn |                   false                  | Gộp mọi nét chạm vào thành một đường dẫn duy nhất                                                                                      |
| Phát hiện hình dạng | Tắt (độ trễ 0,5 giây) | Ứng dụng sẽ cố gắng nhận dạng hình khi bạn vẽ. Nếu nhận ra hình, ứng dụng sẽ thay nét vẽ bằng hình đó. |
|          Độ dày nét |                     5                    | Độ dày nét                                                                                                                             |
|            Làm mảnh |            0.4           | Ảnh hưởng của lực nhấn lên kích thước nét vẽ                                                                                           |
|            Làm mượt |            0.5           | Làm mịn các cạnh của nét vẽ.                                                                                           |
|      Ổn định nét vẽ |            0.3           | Mức độ bút bám theo chuyển động của chuột.                                                                             |
|              Nét vẽ |     Màu đơn (đen)     | [Cách tô](../../paints/) dọc theo đường đi của bút.                                                                    |
|                  Tô |  Màu đơn (trong suốt) | [Cách tô](../../paints/) bên trong đường khép kín.                                                                     |

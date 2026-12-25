---
title: Màu và kiểu tô
---

Cách tô quyết định hình thức của nét vẽ hoặc phần tô. Các công cụ [Bút vẽ](../tools/pen/), [Hình dạng](../tools/shape/) và [Đa giác](../tools/polygon/) cho phép cài đặt cách tô cho nét vẽ và cả phần bên trong nếu có. Mở thuộc tính công cụ rồi chọn Màu đơn, Chuyển sắc, Hình ảnh hoặc SVG trong phần điều chỉnh cách tô.

## Màu đơn {#solid-color}

Dùng một màu duy nhất cho toàn bộ nét vẽ hoặc phần tô. Chọn màu bằng [bộ chọn màu](../colors/). Màu đơn trong suốt là màu tô ban đầu của những công cụ có thể tạo vùng khép kín.

| Thuộc tính | Mặc định                                   | Mô tả                                                                                                          |
| ---------- | ------------------------------------------ | -------------------------------------------------------------------------------------------------------------- |
| Màu sắc    | Màu đen cho nét vẽ, trong suốt cho phần tô | Màu của vùng được tô.                                                                          |
| Độ mờ đục  | 255 cho nét vẽ, 0 cho phần tô              | Độ mờ đục từ trong suốt (`0`) đến đục hoàn toàn (`255`). |
| Làm mờ     | 0                                          | Làm mềm cạnh của vùng được tô.                                                                 |

## Chuyển màu

Pha trộn các màu giữa các điểm dừng theo đường thẳng hoặc hướng tâm. Khi bạn chuyển kiểu tô hiện có sang chuyển sắc, điểm dừng đầu tiên dùng màu và độ mờ đục hiện tại. Thanh trượt **Độ mờ đục** chung thay đổi giá trị alpha của mọi điểm dừng. Bạn cũng có thể sửa riêng từng điểm.

| Thuộc tính    | Mặc định                                                          | Mô tả                                                                                                                  |
| ------------- | ----------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| Điểm dừng màu | Đen tại `0`, trắng tại `1`                                        | Mỗi điểm dừng có độ lệch, màu và giá trị alpha. Độ lệch xác định vị trí màu xuất hiện. |
| Độ mờ đục     | 255 cho nét mới đục hoàn toàn, 0 khi chuyển từ phần tô trong suốt | Thay đổi độ mờ đục của tất cả điểm dừng, từ `0` đến `255`.                                             |
| Làm mờ        | `0`                                                               | Làm mềm cạnh vùng tô.                                                                                  |

### Chuyển màu tuyến tính

Vị trí bắt đầu và kết thúc xác định trục chuyển sắc. Tọa độ được tính tương đối so với phần tử được tô. `(0, 0)` là góc trên bên trái và `(1, 1)` là góc dưới bên phải.

| Thuộc tính | Mặc định | Mô tả                                          |
| ---------- | -------- | ---------------------------------------------- |
| Bắt đầu    | `(0, 0)` | Điểm đầu của trục chuyển sắc.  |
| Kết thúc   | `(1, 0)` | Điểm cuối của trục chuyển sắc. |

### Chuyển màu tỏa tròn

Chuyển sắc hướng tâm lan từ một điểm bên trong ra vòng tròn bên ngoài. Vị trí tính theo phần tử được tô, còn bán kính tính theo một nửa đường chéo của khung bao phần tử.

| Thuộc tính         | Mặc định      | Mô tả                                                                |
| ------------------ | ------------- | -------------------------------------------------------------------- |
| Giữa               | `(0.5, 0.5)`  | Tâm vòng tròn ngoài tính theo khung bao phần tử.     |
| Bán kính           | `0.5`         | Bán kính vòng tròn ngoài.                            |
| Tiêu điểm          | Tắt, dùng tâm | Bật để di chuyển điểm bắt đầu bên trong ra khỏi tâm. |
| Bán kính tiêu điểm | `0`           | Bán kính vòng tròn trong khi bật tiêu điểm.          |

## Tô bằng hình ảnh và SVG

Dùng ảnh raster hoặc SVG đã nhập làm nguồn tô. Chọn **Hình ảnh** hoặc **SVG** rồi dùng **Nhập** trong phần điều chỉnh cách tô để chọn tệp. Nguồn được lưu cùng tài liệu.

| Thuộc tính | Mặc định | Mô tả                                                                                                  |
| ---------- | -------- | ------------------------------------------------------------------------------------------------------ |
| Nguồn      | Không có | Hình ảnh hoặc SVG dùng trong vùng tô.                                                  |
| Sắc màu    | Trắng    | Bộ lọc màu. Màu trắng với giá trị alpha tối đa giữ nguyên các màu gốc. |
| Độ mờ đục  | 255      | Độ mờ đục của nguồn đã nhuộm màu, từ `0` đến `255`.                                    |
| Tỷ lệ      | `0.25`   | Kích thước họa tiết nguồn trong vùng tô.                                               |
| Làm mờ     | `0`      | Làm mềm cạnh vùng tô.                                                                  |

Để đặt ảnh hoặc SVG như một phần tử riêng trên vùng vẽ, xem [Nhập dữ liệu](../importing/). Để phủ họa tiết kẻ dòng hoặc chấm lên khu vực hình chữ nhật, dùng [công cụ Kết cấu](../tools/texture/). Cấu hình họa tiết cho cả trang trong mục [Nền](../background/).

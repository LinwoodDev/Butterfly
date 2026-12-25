---
title: Công cụ «Nhãn»
---

Công cụ này cho phép thêm văn bản, Markdown hoặc công thức toán học vào vùng vẽ vô hạn.

## Các chế độ

Công cụ Nhãn có nhiều chế độ sử dụng.

|   Chế độ | Mô tả                                              |
| -------: | :------------------------------------------------- |
|  Văn bản | Thêm nhãn văn bản có định dạng.    |
| Markdown | Thêm nhãn định dạng bằng Markdown. |

## Phím tắt

Dùng `Ctrl+B` để in đậm, `Ctrl+I` để in nghiêng và `Ctrl+Shift+X` để gạch ngang.
Trong chế độ Văn bản, dùng `Ctrl+U` để gạch chân. Xem [phím tắt cho nhãn](../../shortcuts/#editing-a-label) để biết cách căn chỉnh, dùng Markdown và đổi phím đã gán.

## Toán học

Bạn có thể dùng công cụ nhãn văn bản để nhập công thức toán học thay vì vẽ tay.

Công cụ nhãn văn bản hỗ trợ **LaTeX** để định nghĩa công thức toán học.

## LaTeX là gì?

LaTeX là ngôn ngữ đánh dấu có nhiều tính năng. Bạn có thể dùng nó để **viết** công thức toán học trong Butterfly.

### Tại sao phải gõ phương trình khi có thể vẽ?

Bạn có thể tùy chọn, nhưng đôi khi một biểu thức toán học được định dạng chuẩn sẽ phù hợp hơn chữ viết tay.

## Cách áp dụng LaTeX?

Để áp dụng LaTeX cho văn bản đã nhập, chọn văn bản rồi nhấn biểu tượng toán học trên thanh công cụ.

Văn bản phải tuân theo cú pháp LaTeX thì tính năng này mới hoạt động.

## Cú pháp LaTeX

Để bắt đầu dùng LaTeX, bạn cần biết cú pháp của nó.

Mỗi lệnh LaTeX phải bắt đầu bằng dấu gạch chéo ngược (`\`) để phân biệt với văn bản thông thường.

Ví dụ, lệnh `\int_{7}^{6}` hiển thị ký hiệu tích phân như sau.

$$
\int_{7}^{6}
$$

### Lệnh hữu ích

| Lệnh                                        | Mô tả                                                                                             | Ví dụ                                                               | Lệnh ví dụ                                |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                            | Ký hiệu căn bậc hai hoặc căn bậc n                                                                | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                          | Phân số có tử số và mẫu số                                                                        | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                          | Đặt một đối tượng (`a`) phía trên đối tượng khác (`b`)      | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` và `\right<delimiter>` | Dấu phân cách tự điều chỉnh kích thước. Phải dùng `\left` theo cặp với `\right` | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                     | Ký hiệu tổng có cận                                                                               | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                     | Dấu gạch đứng biểu thị quan hệ như “là ước của” hoặc điều kiện                                    | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                    | Ký hiệu tích có cận                                                                               | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                             | Tích phân có cận                                                                                  | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` và `\rangle`                    | Dấu ngoặc nhọn dạng góc cho tích trong hoặc bộ giá trị                                            | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` và `\notin`                         | Thuộc hoặc không thuộc tập hợp                                                                    | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` và `\exists`                    | Lượng từ phổ quát hoặc tồn tại                                                                    | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                      | Mũi tên sang phải cho hàm số hoặc giới hạn                                                        | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Cài đặt

|          Thuộc tính | Mặc định | Mô tả                                                                                  |
| ------------------: | :------: | :------------------------------------------------------------------------------------- |
|              Chế độ |  Văn bản | Chế độ của nhãn. Có hai chế độ là Văn bản và Markdown. |
|           Tiền cảnh |    Đen   | Màu văn bản.                                                           |
|           Độ mờ đục |    255   | Độ mờ đục của màu tiền cảnh.                                           |
|               Tỷ lệ |     2    | Tỉ lệ của nhãn.                                                        |
| Phụ thuộc thu phóng |   false  | Thay đổi kích thước nhãn theo mức thu phóng.                           |
|           Bảng kiểu | Không có | Bảng kiểu áp dụng cho nhãn.                                            |

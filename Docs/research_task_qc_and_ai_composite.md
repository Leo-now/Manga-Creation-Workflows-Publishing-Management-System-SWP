# NGHIÊN CỨU: DANH SÁCH CHI TIẾT CÁC TASK GIAO CHO ASSISTANT & QUY TRÌNH KIỂM TRA ĐÁNH GIÁ TRONG HỆ THỐNG

Tài liệu này định nghĩa chi tiết danh mục các công việc cụ thể giao cho Trợ lý (Assistant) và quy trình kiểm tra, chấm điểm, đánh giá hiệu suất của họ trong Manga Publishing System.

---

## PHẦN 1: DANH SÁCH CHI TIẾT CÁC LOẠI TASK GIAO CHO ASSISTANT

Trong quy trình sản xuất truyện tranh chuyên nghiệp, Tác giả (Mangaka) giữ vai trò vẽ phác thảo (Name/Sketch) và thiết kế nhân vật chính, các công việc vẽ chi tiết phân mảnh (Region) sẽ được giao cho Assistant theo danh sách chi tiết dưới đây:

### 1. Nhóm Vẽ nền & Bối cảnh (Background - BG)
* **Vẽ phối cảnh kiến trúc (Perspective BG)**: Vẽ các tòa nhà, đường phố, nội thất phòng học, văn phòng... tuân thủ điểm tụ phối cảnh của khung truyện.
* **Vẽ bối cảnh thiên nhiên (Natural BG)**: Vẽ cây cối, núi đồi, bầu trời, rừng rậm hoặc phong cảnh tự nhiên.
* **Dựng/Render bối cảnh 3D**: Sử dụng các phần mềm bổ trợ (Sketchup, Blender) để xuất góc máy nền, chuyển thành nét vẽ Lineart đưa vào trang truyện.

### 2. Nhóm Đi nét & Hoàn thiện nhân vật (Lineart & Props)
* **Kẻ nét nhân vật phụ (Crowd/Extra Lineart)**: Đi nét hoàn chỉnh cho các nhân vật quần chúng hoặc nhân vật phụ xuất hiện trong khung nền.
* **Vẽ đồ vật & Vũ khí (Props Art)**: Vẽ chi tiết các vật dụng cầm tay như kiếm, súng, điện thoại, sách vở, phương tiện giao thông.
* **Kẻ nét chi tiết trang phục (Fashion Lineart)**: Đi nét các nếp gấp quần áo phức tạp, giáp trụ hoặc trang sức nhân vật.

### 3. Nhóm Đổ bóng & Lên tone (Tone & Shading)
* **Dán Screentone cơ bản (Tone Placement)**: Áp dụng các hạt chấm (tone hạt), vân vải, hoa văn lên trang truyện Manga đen trắng.
* **Đổ bóng tạo khối (Manga Shading)**: Vẽ các mảng bóng đổ (shadows), tạo khối sáng tối cho bối cảnh hoặc nhân vật bằng nét gạch chéo (hatching) hoặc đổ mảng đen (solid black).

### 4. Nhóm Tô màu & Hiệu ứng màu (Coloring & SFX)
* **Tô màu phẳng (Flat Coloring / Base Color)**: Lên màu cơ bản (màu nền ban đầu) cho nhân vật và bối cảnh (Webtoon/Color Manga).
* **Tô bóng màu chi tiết (Rendered Coloring)**: Đổ bóng màu 2D (Cel-shading) hoặc tả thực 3D (Soft-shading), vẽ highlight tóc, mắt và chiều sâu da.
* **Vẽ hiệu ứng kỹ năng & Ánh sáng (VFX)**: Vẽ hào quang phép thuật, hiệu ứng cháy nổ, các vệt sáng tốc độ, bụi bặm hoặc thời tiết (mưa, sương mù).

### 5. Nhóm Hậu kỳ & Thoại (Typesetting & Formatting)
* **Vẽ chữ hiệu ứng âm thanh (SFX Lettering)**: Vẽ các từ tượng thanh trực quan (ví dụ: *Rầm*, *Bùm*, *Kịch*...) lồng ghép vào khung tranh.
* **Kẻ khung thoại & Điền thoại (Speech Bubble & Typesetting)**: Vẽ các bong bóng thoại phù hợp với ngữ cảnh (tức giận, thì thầm...) và căn chỉnh font chữ nội dung.

---

## PHẦN 2: QUY TRÌNH KIỂM TRA VÀ ĐÁNH GIÁ TASK TRONG HỆ THỐNG

Hệ thống Manga Publishing System quản lý việc kiểm tra và đánh giá công việc của Assistant thông qua một quy trình khép kín, kết hợp giữa đánh giá định tính của tác giả và tính toán định lượng tự động của hệ thống.

```mermaid
graph TD
    A[Assistant nộp TaskVersion] --> B[Mangaka kiểm tra bản vẽ]
    B -->|Bắt lỗi trực quan| C[Canvas Annotation ghim đỏ]
    C -->|Đánh giá Từ chối| D[Trạng thái: Revision - Yêu cầu sửa]
    B -->|Đánh giá Đạt| E[Đánh giá Sao 1-5 & Nhận xét]
    E --> F[Trạng thái: Approved - Giải phóng tiền]
    F --> G[Hệ thống tự động tính toán lại chỉ số năng lực của Assistant]
```

### Bước 1: Assistant nộp bài & Lưu trữ phiên bản (TaskVersion)
* Khi Assistant hoàn thành bản vẽ, họ gửi tệp lên hệ thống thông qua API `SubmitTaskAsync`.
* Hệ thống tự động tạo một bản ghi **`TaskVersion`** (đánh số phiên bản tăng dần: v1, v2, v3...). Việc lưu trữ này giúp Mangaka có thể so sánh giữa các phiên bản cũ và mới để đánh giá xem Assistant đã sửa bài tốt hay chưa.

### Bước 2: Mangaka kiểm tra trực quan & Bắt lỗi bằng Canvas Annotation
* Mangaka mở trang truyện chứa phân vùng nhiệm vụ và xem file vẽ của Assistant đè lên.
* Sử dụng công cụ **Canvas Annotation** để đánh dấu các lỗi vẽ trực tiếp trên hình ảnh bằng tọa độ ghim (`CoordinatesJson`).
* Với mỗi điểm ghim lỗi, Mangaka nhập nội dung phản hồi cụ thể (ví dụ: *"Nét vẽ chỗ này bị lem"*, *"Phối cảnh cửa sổ bị lệch"*). Các ghi chú này được đánh dấu loại là **`Revision`** để Assistant dễ dàng theo dõi và sửa chữa.

### Bước 3: Đánh giá chấp thuận hoặc từ chối
Mangaka đưa ra quyết định đánh giá thông qua hai luồng xử lý:

* **Trường hợp CHƯA ĐẠT (Từ chối - Reject Submission):**
  * Mangaka chuyển trạng thái Task thành **`Revision`**.
  * Thiết lập thời gian gia hạn thêm (`RevisionExtensionHours`) để Assistant sửa bài.
  * Bản ghi `TaskVersion` hiện tại được đánh dấu trạng thái là `Rejected`.

* **Trường hợp ĐẠT CHUẨN (Nghiệm thu - Approve Submission):**
  * Mangaka chuyển trạng thái Task thành **`Approved`**.
  * Bản ghi `TaskVersion` tương ứng được cập nhật thành `Approved`.
  * Hệ thống tự động thực hiện **gộp ảnh (Composite)** đè lớp vẽ của Assistant lên trang truyện gốc.
  * **Giải phóng ví ký quỹ (Escrow Release)**: Tiền thù lao bị khóa trong ví Mangaka sẽ tự động chuyển sang ví của Assistant.

### Bước 4: Đánh giá xếp hạng & Nhận xét chất lượng
* Khi nghiệm thu (`Approve`), Mangaka bắt buộc phải gửi đánh giá chất lượng bao gồm:
  * **Điểm xếp hạng (Rating)**: Cho điểm từ **1 đến 5 sao** đại diện cho độ hài lòng về chất lượng bản vẽ.
  * **Nhận xét (FeedbackComment)**: Viết đánh giá bằng văn bản về thái độ làm việc, kỹ năng mỹ thuật của Assistant trong task đó.

### Bước 5: Hệ thống tự động cập nhật chỉ số hiệu suất (Performance Metrics)
Sau khi task chuyển sang trạng thái `Approved` hoặc bị hủy/trễ hạn, hệ thống tự động tính toán lại hồ sơ năng lực của Assistant trong bảng **`AssistantProfile`**:
* **Tổng số task đã làm (`TotalCompletedTasks`)**: Tăng thêm 1 đơn vị.
* **Tỉ lệ đúng hạn (`OnTimeRate`)**: 
  $$\text{OnTimeRate} = \left( \frac{\text{Số task nộp trước deadline}}{\text{Tổng số task đã hoàn thành}} \right) \times 100\%$$
  Hệ thống so sánh thời gian nộp bài của bản `TaskVersion` được duyệt cuối cùng so với deadline quy định để tính toán.
* **Điểm đánh giá trung bình (`AverageRating`)**: Tính trung bình cộng của tất cả các điểm xếp hạng (1-5 sao) từ các Mangaka đã đánh giá.
* **Số lượng task đang làm (`CurrentActiveTasks`)**: Tự động giảm đi 1 đơn vị khi task hoàn thành.

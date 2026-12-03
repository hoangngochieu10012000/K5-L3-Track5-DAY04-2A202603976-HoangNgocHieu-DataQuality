# Quy tắc chất lượng cho CDE · Cá nhân · hoangngochieu10012000

> **Cuối buổi (phần capstone 2:25–2:45):** dùng skill `caseco-dq-rule` nháp ít nhất hai quy tắc cho mỗi CDE
> `chuyen_di.gia_cuoc_vnd`, `chuyen_di.trang_thai`, `chuyen_di.tai_xe_id`. Nhóm quyết ngưỡng và owner.
>
> **Trước buổi Ngày 5:** thêm thẻ tới ít nhất 12 quy tắc (DQ-R07 trở đi), phủ đủ sáu chiều, có `chuyen_di.kenh`
> và `thanh_toan.so_tien`/`thanh_toan.don_vi`, ít nhất một quy tắc đối chiếu hai bảng.

### DQ-R01 · Giá cước không âm

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi dòng trong `chuyen_di` có `gia_cuoc_vnd` khác NULL |
| Ngưỡng | 0 dòng vi phạm (`gia_cuoc_vnd < 0`) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R01 · chạy lúc 06:00 mỗi ngày trước bước 1 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Giám đốc Kinh doanh |
| Phục vụ quyết định | Báo cáo doanh thu theo kênh và tính giá cước trung bình tài xế (tránh kéo giảm doanh thu và giá trung bình) |

**Nguồn:** Antigravity, chủ repo rà soát ngưỡng và owner từ `owners.md` · **Hành động khi trượt:** chặn

### DQ-R02 · Giá cước bất thường nghi sai đơn vị nghìn đồng hoặc bằng 0 không có mã khuyến mãi

| Trường | Giá trị |
|---|---|
| Chiều | Chính xác |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · chuyến `hoan_thanh` có giá trị `gia_cuoc_vnd` khác NULL (loại trừ ngoại lệ hợp lệ giá `0` có `ma_khuyen_mai`) |
| Ngưỡng | 0 dòng có `0 < gia_cuoc_vnd < 5000` hoặc `gia_cuoc_vnd = 0` thiếu mã khuyến mãi mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R02 · chạy lúc 06:00 mỗi ngày trước bước 1 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và nhóm tích hợp đối tác |
| Phục vụ quyết định | Đối soát giá cước với đối tác và huấn luyện đặc trưng `gia_tb_vnd` của mô hình tài xế |

**Nguồn:** Antigravity, chủ repo chỉnh điều kiện loại trừ ngoại lệ `ma_khuyen_mai` (`FREE100`) · **Hành động khi trượt:** cách ly

### DQ-R03 · Chuyến hoàn thành phải có giá cước

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.gia_cuoc_vnd` · mọi chuyến có `trang_thai = 'hoan_thanh'` |
| Ngưỡng | 0 dòng hoàn thành bị trống `gia_cuoc_vnd` (100% chuyến hoàn thành có giá cước) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R03 · chạy lúc 06:00 mỗi ngày trước bước 1 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Kế toán |
| Phục vụ quyết định | Tính giá cước trung bình `dac_trung_tai_xe.gia_tb_vnd` và đối chiếu tổng doanh thu hoàn thành |

**Nguồn:** Antigravity, chủ repo xác nhận ngưỡng và lọc theo trạng thái `hoan_thanh` · **Hành động khi trượt:** cách ly

### DQ-R04 · Trạng thái chuyến đi thuộc danh mục chuẩn

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.trang_thai` · toàn bộ các dòng trong bảng `chuyen_di` |
| Ngưỡng | 0 dòng ngoài tập `{'hoan_thanh', 'huy'}` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R04 · chạy lúc 06:00 mỗi ngày trước bước 1 và bước 4 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và Data Science |
| Phục vụ quyết định | Điều kiện lọc `WHERE trang_thai = 'hoan_thanh'` ở bước 1 (`stg_chuyen_di`) và `CASE WHEN` tính `ty_le_huy`, `gia_tb_vnd` ở bước 4 |

**Nguồn:** Antigravity, chủ repo rà soát phạm vi và owner · **Hành động khi trượt:** cảnh báo

### DQ-R05 · Thứ tự thời gian đặt xe và kết thúc nhất quán với trạng thái chuyến

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `chuyen_di.trang_thai` · mọi chuyến có đủ `dat_luc` và `ket_thuc_luc`, hoặc chuyến `hoan_thanh` thiếu `ket_thuc_luc` |
| Ngưỡng | 0 dòng có `ket_thuc_luc < dat_luc` hoặc `hoan_thanh` thiếu `ket_thuc_luc` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R05 · chạy lúc 06:00 mỗi ngày trước bước 1 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và đội phát triển ứng dụng |
| Phục vụ quyết định | Tính thời gian chuyến đi và phân tách doanh thu đúng ngày theo `ket_thuc_luc` |

**Nguồn:** Chủ repo tự viết và đối chiếu tuần 48 · **Hành động khi trượt:** cảnh báo

### DQ-R06 · Chuyến hoàn thành phải có mã tài xế

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi chuyến có `trang_thai = 'hoan_thanh'` |
| Ngưỡng | 0 dòng `hoan_thanh` để trống `tai_xe_id` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R06 · chạy lúc 06:00 mỗi ngày trước bước 4 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và nhóm Khoa học dữ liệu |
| Phục vụ quyết định | Tính thưởng tuần và chấm điểm ưu tiên tài xế trong bảng `dac_trung_tai_xe` |

**Nguồn:** Antigravity, chủ repo duyệt ngưỡng và hành động cách ly · **Hành động khi trượt:** cách ly

### DQ-R07 · Định dạng mã tài xế chuẩn `TX` + 4 chữ số

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.tai_xe_id` · mọi dòng có `tai_xe_id` khác NULL |
| Ngưỡng | 0 dòng sai mẫu `TX[0-9]{4}` (loại bỏ hậu tố trùng như `-B`) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R07 · chạy lúc 06:00 mỗi ngày trước bước 4 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và bộ phận Quản lý đối tác tài xế |
| Phục vụ quyết định | Gom nhóm `GROUP BY tai_xe_id` trong `dac_trung_tai_xe` (tránh tách một tài xế thành hai hồ sơ điểm) |

**Nguồn:** Chủ repo viết từ kết quả săn lỗi 10 dòng và tuần 48 · **Hành động khi trượt:** cảnh báo

### DQ-R08 · Mã chuyến đi duy nhất trong bảng chuyến đi

| Trường | Giá trị |
|---|---|
| Chiều | Duy nhất |
| CDE và phạm vi | `chuyen_di.chuyen_id` · toàn bộ bảng `chuyen_di` theo lô tuần/ngày |
| Ngưỡng | 0 dòng `chuyen_id` bị lặp (tổng số dòng thừa `SUM(n - 1) = 0`) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R08 · chạy lúc 06:00 mỗi ngày trước bước 1 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Custodian Data Engineering |
| Phục vụ quyết định | Đếm `so_chuyen` trong `doanh_thu_theo_kenh` và tránh nhân đôi doanh thu khi `LEFT JOIN stg_thanh_toan` |

**Nguồn:** Chủ repo viết theo mẫu quy tắc Duy nhất · **Hành động khi trượt:** chặn

### DQ-R09 · Kênh đặt xe thuộc danh mục chuẩn

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `chuyen_di.kenh` · toàn bộ bảng `chuyen_di` |
| Ngưỡng | 0 dòng `kenh` ngoài tập `{'ung_dung', 'doi_tac', 'doanh_nghiep'}` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R09 · chạy lúc 06:00 mỗi ngày trước bước 3 |
| Owner | Trưởng Marketing (`buiquyanh9-ai`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng Marketing và Giám đốc Kinh doanh |
| Phục vụ quyết định | Báo cáo `doanh_thu_theo_kenh` (`GROUP BY kenh`), tránh tách sai nhóm `Doi tac` hoặc `app` |

**Nguồn:** Antigravity, chủ repo rà soát owner `Trưởng Marketing` từ `owners.md` · **Hành động khi trượt:** cảnh báo

### DQ-R10 · Độ trễ ghi nhận chuyến đi vào kho không quá 2 giờ

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `chuyen_di.ghi_nhan_luc` · mọi dòng có `ghi_nhan_luc` và mốc phát sinh (`ket_thuc_luc` hoặc `dat_luc`) không vượt quá `:ngay_trich` |
| Ngưỡng | ≤ 2 giờ cho mỗi bản ghi (0 dòng trễ > 2 giờ) khi kiểm tra lúc 06:00 mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R10 · chạy lúc 06:00 mỗi ngày |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 2, báo Trưởng khối Vận hành và Custodian Data Engineering |
| Phục vụ quyết định | Bảo đảm báo cáo doanh thu ngày chạy lúc 06:00 phản ánh đủ giao dịch ngày hôm trước |

**Nguồn:** Chủ repo viết từ sự cố `DQ-1` trong Lab 4 · **Hành động khi trượt:** cảnh báo

### DQ-R11 · Thời điểm kết thúc chuyến không nằm ở tương lai so với lúc trích

| Trường | Giá trị |
|---|---|
| Chiều | Kịp thời |
| CDE và phạm vi | `chuyen_di.ket_thuc_luc` · mọi dòng có `ket_thuc_luc` khác NULL |
| Ngưỡng | 0 dòng có `ket_thuc_luc > :ngay_trich` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R11 · chạy lúc 06:00 theo tham số `:ngay_trich` |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 3, báo Trưởng khối Vận hành và đội ứng dụng |
| Phục vụ quyết định | Chia nhóm `date(ket_thuc_luc)` trong `doanh_thu_theo_kenh` và tính `chuyen_cuoi_luc` trong `dac_trung_tai_xe` |

**Nguồn:** Antigravity, chủ repo thay mốc ngày cứng bằng `:ngay_trich` · **Hành động khi trượt:** cảnh báo

### DQ-R12 · Đơn vị thanh toán bắt buộc là VND

| Trường | Giá trị |
|---|---|
| Chiều | Hợp lệ |
| CDE và phạm vi | `thanh_toan.don_vi` · mọi giao dịch trong bảng `thanh_toan` |
| Ngưỡng | 0 dòng có `don_vi <> 'VND'` (hoặc NULL) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R12 · chạy lúc 06:00 mỗi ngày trước bước 2 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành, Kế toán và Giám đốc Kinh doanh |
| Phục vụ quyết định | Tính tổng `doanh_thu_vnd = SUM(so_tien)` ở bước 3 (`doanh_thu_theo_kenh`) |

**Nguồn:** Chủ repo viết từ sự cố `DQ-2` (`nghin_VND`) · **Hành động khi trượt:** chặn

### DQ-R13 · Đối chiếu số tiền thanh toán với giá cước chuyến đi (liên bảng)

| Trường | Giá trị |
|---|---|
| Chiều | Nhất quán |
| CDE và phạm vi | `thanh_toan.so_tien` · giao dịch `trang_thai = 'thanh_cong'` đối chiếu với `chuyen_di` |
| Ngưỡng | 0 giao dịch không có `chuyen_id` tương ứng hoặc lệch `|so_tien - gia_cuoc_vnd| > 1000` (khi cùng `VND`) mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R13 · chạy lúc 06:00 mỗi ngày trước bước 3 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| Khi trượt | Mở sự cố mức 1, báo Trưởng khối Vận hành và Kế toán đối soát |
| Phục vụ quyết định | Bảo vệ tính nhất quán giữa bảng doanh thu (`doanh_thu_theo_kenh`) và cước vận hành (`stg_chuyen_di`) |

**Nguồn:** Antigravity, chủ repo chỉnh thành truy vấn `EXISTS`/`NOT EXISTS` tránh đếm trùng · **Hành động khi trượt:** chặn

### DQ-R14 · Chuyến qua kênh đối tác phải có mã đối tác

| Trường | Giá trị |
|---|---|
| Chiều | Đầy đủ |
| CDE và phạm vi | `chuyen_di.doi_tac_id` · mọi chuyến có `kenh` thuộc nhóm đối tác (`doi_tac` hoặc `Doi tac`) |
| Ngưỡng | 0 dòng kênh đối tác bị trống `doi_tac_id` mỗi ngày |
| Đo bằng | `capstone/chat-luong/dq_rules.sql` DQ-R14 · chạy lúc 06:00 mỗi ngày |
| Owner | Trưởng Marketing (`buiquyanh9-ai`) |
| Khi trượt | Mở sự cố mức 3, báo Trưởng Marketing và nhóm hợp tác đối tác |
| Phục vụ quyết định | Đối soát sản lượng và hoa hồng theo từng đối tác (`HK02`, `KS01`, `TT03`) |

**Nguồn:** Chủ repo bổ sung sau khi kiểm tra tuần 48 · **Hành động khi trượt:** cảnh báo

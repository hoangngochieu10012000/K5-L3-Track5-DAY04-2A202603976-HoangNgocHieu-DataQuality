# Lineage cấp cột · pipeline doanh thu và đặc trưng tài xế · Cá nhân · hoangngochieu10012000

> Mốc: trước buổi Ngày 5. Đọc bốn file `du-lieu/sql/01…04_*.sql` và chạy `python3 scripts/chay_pipeline.py` để xem các bảng phía sau.
> Mỗi dòng là **một cạnh**: cột đích lấy giá trị (hoặc bị ảnh hưởng) từ một cột nguồn. Viết cột dạng `bang.cot`, đúng tên trong pipeline.

| Cột đích | Cột nguồn | Loại | Kiểu con | Bước SQL |
|---|---|---|---|---|
| stg_chuyen_di.chuyen_id | chuyen_di.chuyen_id | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.tai_xe_id | chuyen_di.tai_xe_id | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.kenh | chuyen_di.kenh | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.doi_tac_id | chuyen_di.doi_tac_id | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.dat_luc | chuyen_di.dat_luc | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.ket_thuc_luc | chuyen_di.ket_thuc_luc | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.gia_cuoc_vnd | chuyen_di.gia_cuoc_vnd | DIRECT | IDENTITY | 01_stg_chuyen_di.sql |
| stg_chuyen_di.gia_cuoc_vnd | chuyen_di.trang_thai | INDIRECT | FILTER | 01_stg_chuyen_di.sql |
| stg_chuyen_di.chuyen_id | chuyen_di.trang_thai | INDIRECT | FILTER | 01_stg_chuyen_di.sql |
| stg_thanh_toan.thanh_toan_id | thanh_toan.thanh_toan_id | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.chuyen_id | thanh_toan.chuyen_id | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.so_tien | thanh_toan.so_tien | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.don_vi | thanh_toan.don_vi | DIRECT | IDENTITY | 02_stg_thanh_toan.sql |
| stg_thanh_toan.so_tien | thanh_toan.trang_thai | INDIRECT | FILTER | 02_stg_thanh_toan.sql |
| doanh_thu_theo_kenh.ngay | stg_chuyen_di.ket_thuc_luc | DIRECT | TRANSFORMATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.kenh | stg_chuyen_di.kenh | DIRECT | IDENTITY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.so_chuyen | stg_chuyen_di.chuyen_id | DIRECT | AGGREGATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.so_tien | DIRECT | AGGREGATION | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_thanh_toan.chuyen_id | INDIRECT | JOIN | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.ket_thuc_luc | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| doanh_thu_theo_kenh.doanh_thu_vnd | stg_chuyen_di.kenh | INDIRECT | GROUP_BY | 03_doanh_thu_theo_kenh.sql |
| dac_trung_tai_xe.tai_xe_id | chuyen_di.tai_xe_id | DIRECT | IDENTITY | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.so_chuyen_dat | chuyen_di.chuyen_id | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.ty_le_huy | chuyen_di.trang_thai | INDIRECT | CONDITIONAL | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.gia_cuoc_vnd | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.trang_thai | INDIRECT | CONDITIONAL | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.chuyen_cuoi_luc | chuyen_di.ket_thuc_luc | DIRECT | AGGREGATION | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.tai_xe_id | chuyen_di.tai_xe_id | INDIRECT | FILTER | 04_dac_trung_tai_xe.sql |
| dac_trung_tai_xe.gia_tb_vnd | chuyen_di.tai_xe_id | INDIRECT | GROUP_BY | 04_dac_trung_tai_xe.sql |

## Phân tích tác động

> Chọn một thay đổi có thật ở nguồn (ví dụ hệ thống thanh toán bắt đầu ghi một phần `so_tien` theo nghìn đồng,
> hoặc ứng dụng thêm giá trị mới cho `trang_thai`). Lần theo bảng lineage ở trên tới các cột cuối cùng.

**Thay đổi:** Hệ thống thanh toán của đối tác `HK02` ghi `thanh_toan.so_tien` theo đơn vị nghìn đồng (`don_vi = 'nghin_VND'`) kèm 4 chuyến tương ứng bị ghi `chuyen_di.gia_cuoc_vnd` theo nghìn đồng (`26–107`).
**Cột hạ nguồn bị ảnh hưởng:** `stg_thanh_toan.so_tien` -> `doanh_thu_theo_kenh.doanh_thu_vnd` (bước 2 & 3), và `stg_chuyen_di.gia_cuoc_vnd` -> `dac_trung_tai_xe.gia_tb_vnd` (bước 4). Ngoài ra nếu `chuyen_di.trang_thai` bị đổi thành `'hoan thanh'` (dạng chữ khác chuẩn), cạnh `INDIRECT/FILTER` làm rơi dòng khỏi `stg_chuyen_di.chuyen_id` -> `doanh_thu_theo_kenh.so_chuyen`, `doanh_thu_theo_kenh.doanh_thu_vnd`, và cạnh `INDIRECT/CONDITIONAL` làm `dac_trung_tai_xe.gia_tb_vnd` bỏ qua các chuyến đó.
**Báo cho:** Trưởng khối Vận hành (`emvuthosan` - Owner), Trưởng Marketing (`buiquyanh9-ai`), Giám đốc Kinh doanh (người dùng `doanh_thu_theo_kenh`), Kế toán, và nhóm Khoa học dữ liệu (người dùng `dac_trung_tai_xe`).
**Chặn, cảnh báo hay cách ly:** Chặn
**Vì sao:** Vì cột `doanh_thu_theo_kenh.doanh_thu_vnd` tính bằng `COALESCE(SUM(t.so_tien), 0)` mà không kiểm tra `don_vi`. Chỉ riêng 15 dòng `nghin_VND` ở tuần 48 đã làm thất thoát hơn 1,51 triệu đồng trên dashboard doanh thu kênh đối tác (1.512 đồng thay vì 1.512.000 đồng), làm sai quyết định tài chính/đối soát đối tác và kéo giảm `dac_trung_tai_xe.gia_tb_vnd`, nên phải chặn trước khi xuất bảng báo cáo (`DQ-R12`, `DQ-R13`).

## Chất lượng cho mô hình

> Bước 4 do nhóm Khoa học dữ liệu chạy mỗi thứ Hai để chấm điểm tài xế (xếp chuyến ưu tiên, thưởng tuần).

**Đặc trưng nào bị lỗi tuần 48 làm sai, và sai theo hướng nào:** `dac_trung_tai_xe.gia_tb_vnd` bị kéo giảm mạnh do 2 giá cước âm (`-103000`, `-145000`) và 4 giá cước nghìn đồng (`26–107`), đồng thời bỏ sót 3 chuyến `'hoan thanh'` (lọt qua `CASE WHEN trang_thai = 'hoan_thanh'`) và 6 chuyến thiếu `gia_cuoc_vnd`; `dac_trung_tai_xe.ty_le_huy` bị sai mẫu số/tử số do các chuyến `'hoan thanh'` không được tính đúng và 3 mã `chuyen_id` bị trùng làm tăng `so_chuyen_dat`; `dac_trung_tai_xe.chuyen_cuoi_luc` bị đẩy vống lên tương lai (`2026-12-29`) ở 2 chuyến có `ket_thuc_luc > :ngay_trich`; và các tài xế có mã `-B` (`TX0023-B`, `TX0041-B`) bị tách thành 2 dòng riêng thay vì gộp chung lịch sử.
**Lệch giữa lúc huấn luyện và lúc chạy:** Lệch giữa lúc huấn luyện và lúc chạy (train-serve skew) xảy ra khi dữ liệu hoặc logic biến đổi đặc trưng lúc huấn luyện khác với lúc suy luận thực tế (serving). Ở CaseCo, bước 4 (`04_dac_trung_tai_xe.sql`) đọc thẳng bảng gốc `chuyen_di` thay vì qua `stg_chuyen_di` (bước 1). Nếu Data Engineering chuẩn hóa hoặc sửa lỗi `trang_thai` (`'hoan thanh'` -> `'hoan_thanh'`), lọc giá âm hay gộp mã `TX...-B` ở bước 1 mà mô hình được huấn luyện từ `stg_chuyen_di` (hoặc ngược lại) thì lúc chạy bước 4 từ bảng gốc, `ty_le_huy`, `gia_tb_vnd` và `so_chuyen_dat` sẽ cho giá trị khác hoàn toàn so với tập huấn luyện.
**Quy tắc nào của nhóm nên chạy trước bước 4:** Cần chạy ít nhất `DQ-R01` (giá âm), `DQ-R02` (giá nhỏ nghi nghìn đồng), `DQ-R04` (trạng thái hợp lệ), `DQ-R05` (thứ tự thời gian), `DQ-R06` (thiếu `tai_xe_id`), `DQ-R07` (mã `TXxxxx` không có `-B`), `DQ-R08` (trùng `chuyen_id`) và `DQ-R11` (`ket_thuc_luc` ở tương lai) trên bảng `chuyen_di` trước khi bước 4 tạo `dac_trung_tai_xe`.

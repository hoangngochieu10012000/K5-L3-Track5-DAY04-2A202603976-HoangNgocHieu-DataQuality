# Phiếu săn lỗi · 10 dòng · Chu trình 1 · Cá nhân

> File: `du-lieu/chuyen_di_10_dong.csv`. Làm theo cặp trong 8 phút, rồi đổi phiếu với cặp bên cạnh để chấm chéo.
> Mỗi dòng ghi đúng một trong ba chữ: **Lỗi** (chắc chắn sai theo một quy tắc đã biết), **Nghi vấn** (bất thường, cần nghiệp vụ xác nhận), **Sạch**.
> Dòng Lỗi hoặc Nghi vấn ghi một trong sáu chiều: Chính xác, Đầy đủ, Nhất quán, Kịp thời, Duy nhất, Hợp lệ. Bằng chứng là cột và giá trị cụ thể, không viết "trông lạ".
> Cột "Phe thấy đau nhất" ghi Marketing, Tài chính hoặc Data Science: lỗi này làm hỏng quyết định của ai.

| Dòng | Chuyến | Lỗi hay nghi vấn | Chiều | Bằng chứng | Phe thấy đau nhất |
|---|---|---|---|---|---|
| 1 | CX1001 | Sạch |  |  | |
| 2 | CX1002 | Lỗi | Đầy đủ | `trang_thai = hoan_thanh` nhưng `gia_cuoc_vnd = (trống)` | Tài chính |
| 3 | CX1003 | Lỗi | Hợp lệ | `kenh = Doi tac` nằm ngoài danh mục chuẩn `{ung_dung, doi_tac, doanh_nghiep}` (lệch với `doi_tac` ở dòng 2 và dòng 7) | Marketing |
| 4 | CX1004 | Lỗi | Nhất quán | `ket_thuc_luc = 2026-11-22 08:05` xảy ra trước `dat_luc = 2026-11-22 08:20` | Data Science |
| 5 | CX1005 | Lỗi | Kịp thời | `ket_thuc_luc = 2026-11-22 09:01` nhưng `ghi_nhan_luc = 2026-11-25 10:15` (trễ hơn 3 ngày) | Tài chính |
| 6 | CX1005 | Lỗi | Duy nhất | Trùng `chuyen_id = CX1005` và toàn bộ thông tin chuyến đi với dòng 5 (`tai_xe_id = TX0044`, `dat_luc = 2026-11-22 08:22`, `gia_cuoc_vnd = 112000`), chỉ khác `ghi_nhan_luc = 2026-11-22 09:02` | Tài chính |
| 7 | CX1007 | Nghi vấn | Chính xác | `gia_cuoc_vnd = 47` quá nhỏ so với đơn vị VNĐ (`39000`–`112000`), nghi thiếu 3 số 0 hoặc sai đơn vị nghìn đồng — cần nghiệp vụ xác nhận | Tài chính |
| 8 | CX1008 | Lỗi | Duy nhất | `tai_xe_id = TX0023-B` có hậu tố `-B`, sai định dạng chuẩn `TXxxxx` của các dòng còn lại và nghi tài xế đăng ký hai mã | Data Science |
| 9 | CX1009 | Lỗi | Hợp lệ | `ket_thuc_luc = 2026-12-22 09:05` lệch 1 tháng sang tương lai so với `dat_luc = 2026-11-22 08:41` và `ghi_nhan_luc = 2026-11-22 09:06` | Data Science |
| 10 | CX1010 | Lỗi | Hợp lệ | `gia_cuoc_vnd = -45000` mang giá trị âm, vi phạm miền giá trị tiền cước (`>= 0`) của chuyến `hoan_thanh` | Tài chính |

**Cặp chấm chéo là:** Hoàng Ngọc Hiệu (chủ repo) và Nguyễn Văn Hùng

**Một dòng hai cặp ghi khác nhau, và nhóm chốt thế nào:** CX1008 ở cột Lỗi hay nghi vấn: Hiệu ghi nghi vấn, Hùng ghi lỗi, chốt là lỗi (do vi phạm định dạng `TXxxxx` và nghi tài xế tạo tài khoản trùng)


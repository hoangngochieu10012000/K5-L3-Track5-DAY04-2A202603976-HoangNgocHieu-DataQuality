# Nhật ký sự cố chất lượng dữ liệu · Cá nhân · hoangngochieu10012000

> Mỗi sự cố một mục, đánh mã DQ-1, DQ-2… theo thứ tự. Lab 4 cần ít nhất một mục cho lỗi nặng nhất của tuần 48.
> Skill 3 nháp, nhóm duyệt. Mỗi lần "vì sao" dẫn một dữ kiện trong danh sách, ví dụ "(D2)". Thiếu dữ kiện thì dừng và ghi **Cần hỏi thêm:**, không bịa.
> Nhánh xương cá chọn một trong: con người, quy trình, hệ thống, dữ liệu đầu vào, đo lường, môi trường.
> Owner là chức danh nghiệp vụ trong `references/owners.md`, không phải Data Engineering hay IT.

### DQ-1 · 18 chuyến đi ngày 25/11/2026 ghi nhận vào kho trễ 26–48 giờ

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | DQ-R10 · Độ trễ ghi nhận vào kho `chuyen_di.ghi_nhan_luc` (chưa có quy tắc tự động trước Lab 4) |
| Phát hiện lúc, bởi | 2026-12-03 · `scripts/profile.py` (Chặng 2 Lab 4, `@hoangngochieu10012000`) |
| Mức độ | 2 · Làm báo cáo doanh thu ngày 25/11/2026 chạy lúc 06:00 ngày 26/11 bị thiếu 18 chuyến của cả ba kênh, sau đó dữ liệu mới đổ bù vào 26–27/11 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| SLA | 24 giờ |
| Ảnh hưởng | Báo cáo doanh thu ngày 25/11/2026 của Marketing/Kinh doanh và đặc trưng tài xế chạy đầu ngày bị thiếu tạm thời |
| Trạng thái | đang xử lý |

**Dữ kiện:** D1: `du-lieu/chuyen_di_tuan48.csv` (dòng 106–154) ghi nhận đúng 18 chuyến đi có `dat_luc`/`ket_thuc_luc` trong ngày `2026-11-25` nhưng `ghi_nhan_luc` rơi vào tối `2026-11-26` và ngày `2026-11-27`, trễ từ `26,0` đến `48,0` giờ (vượt ngưỡng kiểm tra 2 giờ). D2: Cả 18 chuyến trễ phân bố trên tất cả các kênh (`ung_dung`, `doanh_nghiep`, `doi_tac` TT03 và KS01), không riêng một đối tác hay tài xế nào. D3: Tất cả các ngày còn lại trong tuần 48 (23, 24, 26, 27, 28, 29/11/2026) đều có `ghi_nhan_luc` cách `ket_thuc_luc` từ 1 đến 30 phút. D4: Pipeline `du-lieu/sql/01_stg_chuyen_di.sql` chạy lúc 06:00 hằng ngày nhưng không kiểm tra hoặc lọc theo `ghi_nhan_luc`, nên chạy xanh bình thường dù dữ liệu ngày 25/11 về kho muộn.

**5 lần vì sao**

1. Vì sao báo cáo doanh thu ngày 25/11/2026 lúc 06:00 ngày 26/11 không có đủ số chuyến phát sinh trong ngày 25/11? Vì 18 chuyến hoàn thành ngày 25/11 mới được ghi nhận vào kho (`ghi_nhan_luc`) từ tối 26/11 đến 27/11, trễ 26–48 giờ (D1).
2. Vì sao độ trễ chỉ xảy ra đồng loạt với một cụm chuyến trong ngày 25/11 trên cả ba kênh thay vì riêng lẻ ở một ứng dụng hay đối tác? Vì sự cố ảnh hưởng đồng thời đến `ung_dung`, `doanh_nghiep` và `doi_tac` trong đúng khung ngày 25/11, trong khi các ngày khác vẫn ghi nhận bình thường trong 1–30 phút (D2, D3).
3. Vì sao pipeline sáng 26/11 vẫn hoàn thành ("chạy xanh") mà không cảnh báo dữ liệu ngày 25/11 bị trễ? Vì `01_stg_chuyen_di.sql` chỉ lọc `trang_thai = 'hoan_thanh'` mà không có bước đối chiếu độ trễ `ghi_nhan_luc - ket_thuc_luc` hay cảnh báo sản lượng bất thường (D4).
4. Vì sao 18 chuyến ngày 25/11 lại bị giữ lại tới 26–48 giờ mới ghi nhận vào kho? Dừng tại đây vì thiếu log hệ thống nạp dữ liệu (ingestion/CDC/batch job) ngày 25–27/11/2026 để xác nhận nguyên nhân kỹ thuật cụ thể (D1, D2).

**Nguyên nhân gốc:** Giả thuyết chờ xác nhận: gián đoạn/tồn đọng ở luồng nạp dữ liệu vào kho ngày 25/11/2026 kết hợp với việc pipeline chưa có quy tắc kiểm tra kịp thời trên `ghi_nhan_luc` · **Nhánh xương cá:** hệ thống

**Sửa ở nguồn:** Kiểm tra và bổ sung cơ chế retry/cảnh báo trễ cho job nạp dữ liệu từ hệ thống giao dịch về kho, đồng thời bổ sung thông báo khi độ trễ ghi nhận vượt SLA · **Quy tắc mới:** DQ-R10 (Kịp thời, `chuyen_di.ghi_nhan_luc`, trễ so với `COALESCE(ket_thuc_luc, dat_luc)` > 2 giờ = 0 dòng khi ngưỡng SLA cho phép, mở cảnh báo cho Custodian và Owner) · **Cần hỏi thêm:** Hỏi Trưởng Data Engineering (`LETHESHIYING` - Custodian) log job nạp/CDC từ 2026-11-25 06:00 đến 2026-11-27 18:00 (có nghẽn hàng đợi, lỗi cron hay bảo trì không?) và hỏi Trưởng khối Vận hành (`emvuthosan` - Owner) ngưỡng trễ tối đa nghiệp vụ chấp nhận được trước khi chạy báo cáo 06:00.

---

### DQ-2 · Thanh toán đối tác HK02 ghi đơn vị `nghin_VND` làm sai doanh thu kênh đối tác

| Trường | Giá trị |
|---|---|
| Quy tắc trượt | DQ-R12 (`thanh_toan.don_vi`), DQ-R02 (`chuyen_di.gia_cuoc_vnd`) |
| Phát hiện lúc, bởi | 2026-12-03 · `scripts/profile.py` & `scripts/chay_pipeline.py` (`@hoangngochieu10012000`) |
| Mức độ | 1 · Làm sai trực tiếp cột `doanh_thu_vnd` trên dashboard doanh thu theo kênh (quyết định tài chính/kinh doanh), thất thoát hơn 1,5 triệu đồng chỉ riêng tuần 48 |
| Owner | Trưởng khối Vận hành (`emvuthosan`) |
| SLA | 4 giờ |
| Ảnh hưởng | Dashboard `doanh_thu_theo_kenh` của Giám đốc Kinh doanh và Marketing; đối soát công nợ với đối tác HK02; đặc trưng `gia_tb_vnd` trong `dac_trung_tai_xe` |
| Trạng thái | đang xử lý |

**Dữ kiện:** D1: `du-lieu/thanh_toan_tuan48.csv` (15 dòng: `TT480010`, `TT480036`, ..., `TT480271`) có `don_vi = 'nghin_VND'` và `so_tien` nằm trong khoảng `26–160` (thay vì `26.000–160.000` VND). D2: Đối chiếu `chuyen_di_tuan48.csv` cho thấy toàn bộ 15 giao dịch này thuộc `doi_tac_id = 'HK02'`; trong đó 4 chuyến (`CX48150`, `CX48192`, `CX48230`, `CX48306`) bị ghi `gia_cuoc_vnd` nhỏ tương tự (`105`, `26`, `90`, `107`), còn 11 chuyến kia ghi đúng VND (`35000–160000`). D3: `du-lieu/sql/02_stg_thanh_toan.sql` chọn thẳng `so_tien, don_vi` với điều kiện duy nhất `WHERE trang_thai = 'thanh_cong'`, không kiểm tra `don_vi = 'VND'` và không quy đổi đơn vị. D4: `du-lieu/sql/03_doanh_thu_theo_kenh.sql` tính `COALESCE(SUM(t.so_tien), 0)` trực tiếp nên cộng gộp `160` (nghìn đồng) với `160000` (đồng). D5: Kiểu cột `so_tien` và `gia_cuoc_vnd` là `INTEGER`, nên việc đổi đơn vị từ VND sang nghìn đồng không gây lỗi kiểu dữ liệu khi nạp hoặc chạy SQL.

**5 lần vì sao**

1. Vì sao báo cáo `doanh_thu_theo_kenh` bị thiếu hụt doanh thu kênh `doi_tac` trong tuần 48? Vì `03_doanh_thu_theo_kenh.sql` cộng gộp 15 giao dịch `so_tien` chỉ có giá trị `26–160` (tổng hơn 1.512 đồng thay vì 1.512.000 đồng) vào tổng doanh thu VND (D1, D4).
2. Vì sao 15 giao dịch này có `so_tien` nhỏ gấp 1.000 lần thực tế mà vẫn vào tới bảng báo cáo cuối cùng? Vì hệ thống thanh toán gửi bản ghi với `don_vi = 'nghin_VND'`, còn `02_stg_thanh_toan.sql` không lọc hay chặn các bản ghi khác `VND` (D1, D3).
3. Vì sao cả bước kiểm tra kiểu dữ liệu khi nạp bảng (`INTEGER`) lẫn pipeline SQL đều "chạy xanh" dù sai đơn vị tiền tệ? Vì giá trị theo nghìn đồng vẫn là số nguyên hợp lệ nên kiểm kiểu `INTEGER` không bắt được thay đổi đơn vị (D5).
4. Vì sao cùng một đối tác `HK02` lại xuất hiện cả ở bảng `thanh_toan` (`15/15` chuyến ghi `nghin_VND`) lẫn 4 dòng `chuyen_di.gia_cuoc_vnd` (`26–107`)? Vì tích hợp dữ liệu từ phía đối tác `HK02` chưa có hợp đồng chất lượng bắt buộc đơn vị `VND` và chưa có quy tắc kiểm tra miền giá trị tối thiểu trước khi vào staging (D2, D3).
5. Vì sao thay đổi đơn vị từ đối tác lại không được phát hiện trước khi chạy báo cáo tuần? Vì chưa có data contract ràng buộc thời hạn báo trước và chưa có quy tắc DQ chặn pipeline khi `don_vi <> 'VND'` hoặc `gia_cuoc_vnd < 5000` (D3, D5).

**Nguyên nhân gốc:** Thiếu hợp đồng chất lượng ràng buộc đơn vị `VND` với đối tác tích hợp (`HK02`) và thiếu quy tắc chặn/quy đổi ở bước staging (`02_stg_thanh_toan.sql`), khiến thay đổi đơn vị trên cột `INTEGER` vượt qua kiểm tra kiểu dữ liệu · **Nhánh xương cá:** quy trình

**Sửa ở nguồn:** Yêu cầu hệ thống thanh toán và cổng tích hợp đối tác `HK02` chuẩn hóa đơn vị gửi sang `VND` trước khi phát hành sự kiện, kèm thông báo tối thiểu theo hợp đồng chất lượng trước khi đổi định dạng/đơn vị · **Quy tắc mới:** DQ-R12 (`thanh_toan.don_vi = 'VND'`, 0 dòng vi phạm, mức 1, chặn pipeline) và DQ-R02 (`chuyen_di.gia_cuoc_vnd >= 5000` với chuyến hoàn thành không có mã khuyến mãi, 0 dòng vi phạm, mức 2, cách ly) · **Cần hỏi thêm:** Hỏi Trưởng khối Vận hành (`emvuthosan`) và đại diện kỹ thuật đối tác `HK02` thời điểm chính xác hệ thống của `HK02` đổi đơn vị trên API chuyến đi (4 chuyến) và cổng thanh toán (15 giao dịch) để khoanh vùng và đối soát hoàn/bù dữ liệu lịch sử.

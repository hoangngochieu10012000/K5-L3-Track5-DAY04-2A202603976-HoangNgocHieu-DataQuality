# Charter quản trị dữ liệu CaseCo · v0 · Cá nhân · hoangngochieu10012000

> Charter này lớn dần qua 13 ngày. Ngày 4 bắt buộc mục "Lineage và chất lượng dữ liệu" (mốc trước buổi Ngày 5). Mục "Glossary & catalog" chép từ repo Ngày 3. Các mục khác để nguyên dòng "Điền ở Ngày …".

## Phạm vi và mục tiêu

Điền ở Ngày 12.

## Vai trò

Chép bảng RACI nhóm làm ở Ngày 2 vào đây ở Ngày 12.

## Glossary & catalog

- Ai sở hữu chương trình catalog (chức danh): …
- Baseline độ phủ "đủ cả ba" (owner, mô tả đã duyệt, dữ liệu cá nhân) trên các dòng catalog, ngày đo (lấy từ `python3 -m labkit`): …
- Mục tiêu sau 90 ngày (số, hạn và một chỉ số chất lượng đi kèm): …
- Quy tắc mô tả do AI viết: …
- Luồng duyệt thuật ngữ (ai đề xuất, ai duyệt, trạng thái nào): …
- Nhịp rà lại catalog và glossary: …
- Chỉ số này có thể bị "làm đẹp" thế nào, và nhóm chặn bằng cách nào: …

## Lineage và chất lượng dữ liệu

- Owner chương trình chất lượng dữ liệu (chức danh): Trưởng khối Vận hành (`emvuthosan`)
- CDE trọng yếu và số quy tắc của mỗi CDE: Tổng 14 quy tắc trong [`capstone/chat-luong/quy-tac-cde.md`](../chat-luong/quy-tac-cde.md), gồm `chuyen_di.gia_cuoc_vnd` (3 quy tắc: DQ-R01, DQ-R02, DQ-R03), `chuyen_di.trang_thai` (2 quy tắc: DQ-R04, DQ-R05), `chuyen_di.tai_xe_id` (2 quy tắc: DQ-R06, DQ-R07), cùng `chuyen_di.chuyen_id` (1), `chuyen_di.kenh` (1), `chuyen_di.ghi_nhan_luc` (1), `chuyen_di.ket_thuc_luc` (1), `chuyen_di.doi_tac_id` (1), `thanh_toan.don_vi` (1) và `thanh_toan.so_tien` (1).
- Mức sự cố 1/2/3 và SLA khoanh vùng: Theo [`capstone/chat-luong/sla.csv`](../chat-luong/sla.csv), Mức 1 (sai lệch tiền bạc/quyết định lớn) có SLA khoanh vùng 4 giờ; Mức 2 (lệch báo cáo/đặc trưng có thể xử lý trong ngày) có SLA 24 giờ; Mức 3 (lỗi định dạng/ngoại lệ nhỏ) có SLA 72 giờ.
- Quy tắc nào chặn pipeline, quy tắc nào chỉ cảnh báo, và vì sao: Chặn pipeline (`chan`) với các lỗi làm sai trực tiếp doanh thu và đối soát tiền (`DQ-R01` giá âm, `DQ-R08` trùng mã chuyến, `DQ-R12` đơn vị `nghin_VND`, `DQ-R13` lệch tiền thanh toán); cách ly (`cach_ly`) các dòng lỗi đơn lẻ (`DQ-R02`, `DQ-R03`, `DQ-R06`) để phần dữ liệu sạch đi tiếp; chỉ cảnh báo (`canh_bao`) các lỗi định dạng/trễ lô (`DQ-R04`, `DQ-R05`, `DQ-R07`, `DQ-R09`, `DQ-R10`, `DQ-R11`, `DQ-R14`) nhằm không làm tê liệt pipeline mỗi ngày.
- Lineage cột và thay đổi nguồn nguy hiểm nhất: Xem [`capstone/chat-luong/lineage-cot.md`](../chat-luong/lineage-cot.md). Thay đổi nguy hiểm nhất là đối tác (`HK02`) đổi đơn vị `thanh_toan.so_tien` từ `VND` sang `nghin_VND` (lọt qua kiểm tra kiểu `INTEGER` và làm lệch `doanh_thu_theo_kenh.doanh_thu_vnd`) hoặc thay đổi `chuyen_di.trang_thai` (đi qua cạnh `INDIRECT/FILTER` và `INDIRECT/CONDITIONAL` làm mất chuyến khỏi doanh thu và gây lệch huấn luyện/chạy ở bước 4).
- Hợp đồng với bên cung cấp: số ngày báo trước khi đổi kiểu hoặc đơn vị: 14 ngày theo [`capstone/chat-luong/hop-dong-chat-luong.md`](../chat-luong/hop-dong-chat-luong.md), kèm ràng buộc đơn vị `VND` và miền giá trị.
- Chi phí một lỗi theo quy tắc 1-10-100 (phòng ngừa, sửa, để lọt): Ví dụ lỗi đổi đơn vị `nghin_VND` ở 15 giao dịch đối tác `HK02`: chặn tại nguồn khi tích hợp API/hợp đồng chỉ tốn khoảng 1 đơn vị công kiểm tra tự động (~200.000đ); để vào kho mới khoanh vùng, viết truy vấn đối soát và sửa bảng staging tốn gấp 10 lần (~2.000.000đ giờ công DE/Steward); để lọt tới báo cáo doanh thu tuần gây thất thoát 1.512.000đ tiền mặt trên báo cáo, sai quyết định chi hoa hồng/thưởng tài xế và phải đính chính toàn bộ báo cáo tài chính tốn gấp ~100 lần (~20.000.000đ).
- Kết quả do trợ lý AI nháp được duyệt thế nào (skill `caseco-dq-rule`, `caseco-dq-incident`): Mọi thẻ quy tắc và mục nhật ký sự cố do AI nháp đều chỉ là `ĐỀ XUẤT`, bắt buộc ghi rõ dòng `Nguồn:`, đối chiếu owner từ `capstone/skills/caseco-dq-rule/references/owners.md` (không chấp nhận DE/IT làm owner), chạy kiểm chứng SQL thực tế bằng `python3 -m labkit --chay-luat`, và chỉ chính thức áp dụng sau khi Owner nghiệp vụ phê duyệt.
- Nhịp rà quy tắc và ngưỡng: Rà soát định kỳ hàng tháng (hoặc ngay khi phát sinh sự cố Mức 1/thay đổi hợp đồng nguồn từ đối tác) để cập nhật ngưỡng, ngoại lệ hợp lệ (như `FREE100`) và lineage SQL tương ứng.

## Bảo vệ dữ liệu cá nhân

Điền ở Ngày 6.

## Vòng đời và lưu giữ

Điền ở Ngày 8.

# Hợp đồng chất lượng dữ liệu · nguồn chuyến đi và thanh toán · Cá nhân · hoangngochieu10012000

> Mốc: trước buổi Ngày 5. Hợp đồng là cam kết giữa bên sinh dữ liệu (ứng dụng, hệ thống thanh toán) và bên dùng
> (Data Engineering, báo cáo doanh thu, mô hình tài xế).

**Bên cung cấp:** Hệ thống Ứng dụng đặt xe CaseCo, cổng tích hợp đối tác (`HK02`, `KS01`, `TT03`) và Hệ thống Thanh toán CaseCo
**Bên sử dụng:** Data Engineering (Custodian), Khối Vận hành, Marketing / Kinh doanh (`doanh_thu_theo_kenh`), Khoa học dữ liệu (`dac_trung_tai_xe`), Kế toán
**Owner hợp đồng (chức danh):** Trưởng khối Vận hành (`emvuthosan`)

| Cột | Kiểu | Đơn vị hoặc định dạng | Miền giá trị hợp lệ | Quy tắc (mã) | Chiều ODCS |
|---|---|---|---|---|---|
| chuyen_di.gia_cuoc_vnd | INTEGER | VND (đồng Việt Nam, số nguyên) | `>= 5000` với chuyến `hoan_thanh` không có `ma_khuyen_mai`; `0` chỉ hợp lệ khi có `ma_khuyen_mai`; không âm; không NULL khi `hoan_thanh` | DQ-R01, DQ-R02, DQ-R03 | accuracy, completeness, conformity |
| chuyen_di.trang_thai | TEXT | Chuỗi ASCII chữ thường có gạch dưới | Thuộc `{'hoan_thanh', 'huy'}`, không NULL | DQ-R04, DQ-R05 | conformity, consistency |
| chuyen_di.tai_xe_id | TEXT | Định dạng `TX` + 4 chữ số (`TX0001`–`TX9999`) | Khớp `^TX\d{4}$` (không có hậu tố `-B`), không NULL khi `hoan_thanh` | DQ-R06, DQ-R07 | completeness, conformity, uniqueness |
| chuyen_di.kenh | TEXT | Chuỗi ASCII chữ thường không dấu | Thuộc `{'ung_dung', 'doi_tac', 'doanh_nghiep'}`, không NULL | DQ-R09 | conformity |
| thanh_toan.so_tien | INTEGER | VND (đồng Việt Nam, số nguyên) | `>= 0` và khớp `chuyen_di.gia_cuoc_vnd` (sai số `<= 1000` VND) khi giao dịch `thanh_cong` | DQ-R13 | accuracy, consistency |
| thanh_toan.don_vi | TEXT | Mã tiền tệ chuẩn nội bộ | Bắt buộc `'VND'`, không NULL (không chấp nhận `'nghin_VND'`) | DQ-R12 | conformity |

## Thay đổi và vi phạm

**Số ngày báo trước khi đổi kiểu hoặc đơn vị:** 14
**Khi bên cung cấp vi phạm hợp đồng, ai quyết định chặn pipeline:** Trưởng khối Vận hành (`emvuthosan`) cho các cột vận hành và thanh toán; Trưởng Marketing (`buiquyanh9-ai`) phối hợp quyết định với các lỗi kênh/đối tác
**dbt contract có bắt được đổi đơn vị không:** Không. dbt model contract chỉ kiểm tra tên cột và kiểu dữ liệu lúc build (ví dụ `so_tien` là `INTEGER`). Nếu bên thanh toán gửi `74` (nghìn đồng) thay cho `74000` (VND), `74` vẫn là `INTEGER` hợp lệ nên dbt contract vẫn xanh. Chỉ các quy tắc ở phần miền giá trị (`>= 5000`, đối chiếu chéo với `gia_cuoc_vnd` ở DQ-R13) và kiểm tra cột đơn vị (`don_vi = 'VND'` ở DQ-R12) trong hợp đồng mới bắt được lỗi đổi đơn vị này.

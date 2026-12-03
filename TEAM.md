# TEAM · Track 5 · Day 04

- **Tên nhóm:** Cá nhân · hoangngochieu10012000
- **Lớp:** K5 · L3 · Track 5
- **Nhóm red-team của chúng tôi trong Lab 4 (nhóm bên cạnh):** Red team cá nhân, Nguyễn Văn Hùng

## Thành viên

Điền một dòng cho mỗi thành viên. Cột "Phần việc trước Ngày 5" chia bốn mảng: quy tắc SQL, SLA, lineage cột, hợp đồng và charter.

| STT | Tên GitHub | Họ và tên (bản riêng) | MSSV (bản riêng) | Phần việc trước Ngày 5 |
|---:|---|---|---|---|
| 1 | hoangngochieu10012000 | | | Tự thực hiện |
| 2 | | | | |

## Vai trong ba chu trình và Lab 4

Vai đổi sau mỗi chu trình: **Người gõ** (gõ SKILL.md và nạp bản mới), **Người đọc slide** (đọc to yêu cầu, giữ giờ), **Người thử** (chạy câu lệnh kiểm thử trong cuộc trò chuyện mới, ghi kết quả và bằng chứng vào `capstone/skills/kiem-thu.md`).

| Phần | Người gõ | Người đọc slide | Người thử |
|---|---|---|---|
| Chu trình 1 · skill hồ sơ | hoangngochieu10012000 | hoangngochieu10012000 | hoangngochieu10012000 |
| Chu trình 2 · skill quy tắc | hoangngochieu10012000 | hoangngochieu10012000 | hoangngochieu10012000 |
| Chu trình 3 · skill sự cố | hoangngochieu10012000 | hoangngochieu10012000 | hoangngochieu10012000 |
| Lab 4 · skill-off | hoangngochieu10012000 | hoangngochieu10012000 | hoangngochieu10012000 |

## INDIVIDUAL

Mỗi bạn sao chép mục dưới đây và ghi một việc cụ thể mình đã làm cùng một điều mình học được. Bài viết cá nhân nộp riêng trên LMS.

### @hoangngochieu10012000

- **Phần tôi đã đóng góp:** Thiết kế và kiểm thử cả ba skill (`caseco-dq-profile`, `caseco-dq-rule`, `caseco-dq-incident`), hoàn thành phiếu săn lỗi 10 dòng, chạy Lab 4 (trước và sau khi tích hợp `scripts/profile.py`, sửa SKILL.md sau red-team), lập nhật ký sự cố DQ-1/DQ-2, viết 14 quy tắc CDE kèm `dq_rules.sql`, `sla.csv`, `lineage-cot.md`, `hop-dong-chat-luong.md`, `charter-v0.md` và cập nhật `muc-truong-thanh.md`.
- **Điều tôi học được:** Biết cách tách phần kiểm tra đếm số chính xác bằng script Python/SQL ra khỏi phần suy luận nghiệp vụ và ranh giới trong `SKILL.md`; hiểu vì sao dữ liệu "chạy xanh" vẫn có thể làm hỏng doanh thu (lỗi đơn vị `nghin_VND` không làm đổi kiểu `INTEGER`, cạnh `INDIRECT` `FILTER`/`JOIN`/`CONDITIONAL` trong lineage, và nguy cơ train-serve skew khi bước 4 đọc thẳng bảng gốc).

Fork của bài lab hiển thị công khai. Dùng tên GitHub và để trống hai cột họ tên, MSSV trong bản đẩy lên fork. Nếu lớp cần các thông tin này, điền vào bản riêng và gửi qua kênh do giảng viên chỉ định.

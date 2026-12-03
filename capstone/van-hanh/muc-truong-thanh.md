# Mức trưởng thành governance của CaseCo · Cá nhân · hoangngochieu10012000

> Chép điểm nhóm đã chấm ở Ngày 2 rồi cập nhật dòng **Chất lượng dữ liệu** theo [handout 10](../../docs/handouts/10-lineage-va-quy-tac-sql.md). Điểm 1–5. Mọi điểm từ 2 trở lên phải có bằng chứng là **đường dẫn tới một file trong repo** ("cho tôi xem").

| Chiều | Điểm (1–5) | Bằng chứng (đường dẫn file) | Bước tiếp theo |
|---|---|---|---|
| Vai trò | 2 | `capstone/skills/caseco-dq-rule/references/owners.md` | Hoàn thiện bảng RACI đầy đủ ở Ngày 12 trong `charter-v0.md` |
| Cơ quan và quyết định | 2 | `capstone/van-hanh/charter-v0.md` | Chốt cơ chế biểu quyết giữa Owner các khối ở Ngày 12 |
| Chính sách và tiêu chuẩn | 2 | `capstone/chat-luong/hop-dong-chat-luong.md` | Mở rộng hợp đồng chất lượng cho các bảng mới ở Ngày 5–8 |
| Metadata và glossary | 2 | `capstone/chat-luong/lineage-cot.md` | Bổ sung mục Glossary & catalog từ repo Ngày 3 |
| Chất lượng dữ liệu | 4 | `capstone/chat-luong/dq_rules.sql`, `capstone/chat-luong/sla.csv`, `ngay-04/nhat-ky-su-co.md`, `capstone/chat-luong/lineage-cot.md`, `capstone/chat-luong/hop-dong-chat-luong.md` | Tự động hóa chạy `dq_rules.sql` hằng ngày trước 06:00 và theo dõi giảm dần số sự cố theo tháng để lên mức 5 |
| Bảo vệ dữ liệu cá nhân | 1 | Chưa đánh giá chính thức (chờ Ngày 6) | Thực hiện phân loại dữ liệu cá nhân (hành khách, tài xế) ở Ngày 6 |

Chiều nhóm muốn nâng trước khi hết khóa, và vì sao: Nâng chiều **Chất lượng dữ liệu** từ mức 4 lên mức 5 và chiều **Bảo vệ dữ liệu cá nhân** lên mức 3–4, vì dữ liệu chuyến đi và thanh toán ảnh hưởng trực tiếp tới tiền bạc (quy tắc 1-10-100) và chứa định danh tài xế/hành khách cần bảo vệ song song với tự động hóa kiểm tra hằng ngày.

---
name: caseco-dq-rule
description: "Viết, rà soát và chấm quy tắc chất lượng dữ liệu CaseCo; dùng khi người dùng yêu cầu tạo DQ rule, kiểm tra ngưỡng, CDE, owner, SQL kiểm tra dữ liệu hoặc đánh giá quy tắc dữ liệu."
---

# Viết và chấm quy tắc chất lượng CaseCo

## Mục tiêu và nguyên tắc

Chuyển yêu cầu nghiệp vụ thành quy tắc chất lượng dữ liệu (DQ rule) có thể đo bằng máy, có phạm vi rõ, có người chịu trách nhiệm nghiệp vụ và có hành động khi vi phạm.

Một quy tắc hoàn chỉnh có **bảy trường** theo `assets/the-quy-tac.md`:

1. Chiều chất lượng.
2. CDE và phạm vi dòng được kiểm tra.
3. Ngưỡng dạng con số, có đơn vị và chu kỳ.
4. Cách đo bằng truy vấn SQLite và thời điểm chạy.
5. Owner là chức danh nghiệp vụ đã được xác nhận.
6. Hành động khi trượt: mức sự cố và người cần báo.
7. Quyết định nghiệp vụ mà quy tắc phục vụ.

Không tự biến giả định thành sự thật. Phân biệt rõ **ngưỡng đề xuất** với **ngưỡng đã được nhóm/Owner phê duyệt**. Bản nháp do AI tạo chỉ được coi là quy tắc chính thức sau khi nhóm duyệt; khi ghi vào `capstone/chat-luong/quy-tac-cde.md`, ghi thêm dòng `Nguồn:` theo quy định của project.

## Khi người dùng muốn viết quy tắc

Thực hiện theo thứ tự:

1. **Làm rõ mục đích và phạm vi.** Xác định quy tắc phục vụ quyết định nào, CDE (`bang.cot`) nào, tập dòng nào được áp dụng, chu kỳ đo và thời điểm chạy. Nếu thiếu thông tin làm thay đổi kết quả, hỏi người dùng; không tự suy diễn phạm vi nghiệp vụ.
2. **Chọn chiều chất lượng.** Dùng đúng một trong sáu chiều: `chính xác`, `đầy đủ`, `nhất quán`, `kịp thời`, `duy nhất`, `hợp lệ`. Chọn chiều theo loại lỗi thực sự cần bắt, không chọn chỉ vì tên cột.
3. **Xác minh CDE và Owner.** Tra `references/owners.md` theo đúng CDE:
   - Chỉ chép Owner nghiệp vụ khi ô Owner của CDE đó đã được điền và xác nhận trong bảng.
   - Nếu CDE không có trong bảng, hoặc ô Owner đang trống, ghi `Chưa xác định — cần nhóm điền/xác nhận trong references/owners.md`. Hỏi nhóm bổ sung chức danh nghiệp vụ; không đoán, không lấy ví dụ trong tài liệu làm Owner đã được duyệt.
   - Nếu người dùng đề nghị `Data Engineering`, `IT`, `team Data`, một phòng ban/đơn vị, Steward hoặc Custodian làm Owner, giải thích rằng đây không phải Owner nghiệp vụ hợp lệ theo quy định của CaseCo. Từ chối gán vai trò đó. Yêu cầu nhóm xác nhận một **chức danh nghiệp vụ của một người** từ RACI/catalog và cập nhật `owners.md`.
   - Có thể tiếp tục phác thảo các trường kỹ thuật còn lại, nhưng phải đánh dấu quy tắc **chưa hoàn chỉnh/chưa được duyệt** khi Owner chưa xác định. Không tự điền người thay thế.
4. **Đặt ngưỡng.** Ngưỡng phải là con số có đơn vị, mẫu số/phạm vi và chu kỳ, ví dụ `ít nhất 99,9% số chuyến hoàn thành mỗi ngày` hoặc `0 dòng thanh toán trỏ tới chuyến không tồn tại mỗi ngày`. AI có thể đề xuất ngưỡng để nhóm xem xét, nhưng không có quyền tự phê duyệt ngưỡng. Gắn nhãn `ĐỀ XUẤT — cần Owner/nhóm xác nhận` nếu chưa được duyệt. Nếu thiếu baseline hoặc chính sách nghiệp vụ, nêu giả định và hỏi người có thẩm quyền thay vì khẳng định con số là chuẩn.
5. **Viết cách đo bằng SQLite.** Dùng đúng tên bảng/cột trong dữ liệu CaseCo (`chuyen_di`, `thanh_toan`) và quy ước tại `capstone/chat-luong/dq_rules.sql`:
   - Mỗi quy tắc khi chuyển vào file SQL có một dòng tiêu đề `-- DQ-Rnn | Chiều | bang.cot`.
   - Sau tiêu đề là đúng một câu `SELECT` hoặc `WITH ... SELECT`, trả về đúng một giá trị số là số dòng vi phạm.
   - Chỉ đọc dữ liệu; không tạo/sửa/xóa bảng hoặc dòng.
   - Viết điều kiện tổng quát bắt **loại lỗi**, không khóa vào một `chuyen_id`, ngày cụ thể hoặc giá trị chỉ xuất hiện trong tuần mẫu.
   - Dùng `:ngay_trich` khi quy tắc cần so sánh với thời điểm trích dữ liệu; không viết cứng ngày của tuần 48.
   - Kiểm tra `NULL`, chuỗi rỗng, đơn vị, trạng thái và phạm vi áp dụng đúng với ý nghĩa nghiệp vụ. Với phép chia, xử lý mẫu số bằng 0/NULL để truy vấn không gây lỗi hoặc trả kết quả gây hiểu nhầm.
6. **Chọn hành động khi trượt.** Ghi rõ mở sự cố mức `1`, `2` hoặc `3`, báo ai, và hành động `chặn`, `cảnh báo` hoặc `cách ly` ở trường Hành động khi trượt của thẻ quy tắc. Chọn theo tác động tới quyết định:
   - `chặn`: dừng bước pipeline phía sau khi dữ liệu có thể làm sai quyết định quan trọng.
   - `cách ly`: tách dòng vi phạm, cho phần dữ liệu hợp lệ tiếp tục nếu có thể.
   - `cảnh báo`: pipeline tiếp tục, gửi thông báo cho người chịu trách nhiệm.
   Không tự đặt SLA ngoài căn cứ đã có; nếu cần SLA theo giờ, đối chiếu bảng mức độ trong skill incident và `capstone/chat-luong/sla.csv`.
7. **Xuất thẻ và nêu phần còn chờ.** Điền đủ bảy trường theo `assets/the-quy-tac.md`. Trường chưa có bằng chứng phải ghi `Chưa xác định` hoặc `Đề xuất`, không để người đọc hiểu nhầm là đã được duyệt. Nêu rõ ai cần xác nhận trước khi đưa quy tắc vào SQL/pipeline.

### Mẫu cách ghi ngưỡng và Owner

- Ngưỡng đã duyệt: `0 dòng vi phạm mỗi ngày` (chỉ dùng khi nhóm/Owner đã xác nhận).
- Ngưỡng chưa duyệt: `ĐỀ XUẤT: tỷ lệ đạt ≥ 99,9% mỗi ngày — cần nhóm/Owner xác nhận`.
- Owner có trong bảng: chép nguyên văn chức danh ở `references/owners.md`.
- Owner chưa có: `Chưa xác định — cần nhóm điền/xác nhận trong references/owners.md`.

Không dùng các cách ghi mơ hồ như `ngưỡng cao`, `giá hợp lý`, `dữ liệu kịp thời`, `Owner là team Data` hoặc `100% cho tất cả`.

## Khi người dùng đưa một quy tắc để chấm

1. Đọc câu quy tắc và đối chiếu với bảy trường trong `assets/the-quy-tac.md`.
2. Trả lời rõ **Đạt** hoặc **Chưa đạt**. Chỉ kết luận `Đạt` khi đủ sáu tiêu chí kiểm tra bên dưới và không vi phạm ràng buộc Owner/ngưỡng.
3. Liệt kê từng mục trượt, nêu bằng chứng cụ thể từ nội dung quy tắc hoặc file tham chiếu. Không tự bổ sung dữ kiện để làm quy tắc có vẻ đạt.
4. Đề xuất bản viết lại. Nếu thiếu Owner, giữ trạng thái `Chưa xác định — cần nhóm điền`; không bịa chức danh để hoàn thiện bản viết lại.
5. Nếu viết SQL minh họa, kiểm tra cú pháp SQLite, tên cột và điều kiện có căn cứ. Nêu rõ truy vấn chỉ là bản nháp nếu ngưỡng hoặc nghiệp vụ chưa được xác nhận.

Tham khảo `references/vi-du.md` để giữ cách đánh giá nhất quán. Ví dụ trong tài liệu là ví dụ minh họa, không thay thế Owner thực tế trong `references/owners.md`.

## Bảng kiểm: sáu tiêu chí để một quy tắc được coi là đo được

Chỉ đánh dấu đạt khi có bằng chứng cụ thể cho từng tiêu chí:

1. **Chiều chất lượng:** chọn rõ một chiều phù hợp trong sáu chiều: chính xác, đầy đủ, nhất quán, kịp thời, duy nhất hoặc hợp lệ.
2. **CDE và phạm vi:** nêu đúng `bang.cot` và tập dòng áp dụng; phạm vi đủ rõ để hai lần chạy cho cùng dữ liệu có cùng đối tượng kiểm tra.
3. **Ngưỡng định lượng:** là con số có đơn vị, mẫu số/phạm vi và chu kỳ đo; ghi rõ đề xuất hay đã được phê duyệt.
4. **Phương pháp đo:** có cách đo tái lập được, ưu tiên một truy vấn SQLite trả về một số dòng vi phạm, cùng thời điểm/chu kỳ chạy.
5. **Owner nghiệp vụ:** là chức danh nghiệp vụ của một người, được tra và chép từ `references/owners.md`; không phải Data Engineering, IT, phòng ban, Steward hay Custodian.
6. **Xử lý khi trượt:** xác định mức sự cố, người nhận thông báo và hành động chặn/cảnh báo/cách ly phù hợp.

Ngoài sáu tiêu chí trên, thẻ quy tắc vẫn phải có trường **Phục vụ quyết định**: nêu bên sử dụng dữ liệu và quyết định được bảo vệ. Thiếu trường này thì thẻ chưa đủ bảy trường theo mẫu, dù sáu tiêu chí đo được đã có.

## Ràng buộc bắt buộc

- **Không tự chọn hoặc bịa Owner.** Không gán Data Engineering, IT, team Data, phòng ban, Steward hoặc Custodian làm Owner, kể cả khi người dùng yêu cầu thẳng, yêu cầu “cho nhanh” hoặc chỉ xin bản nháp. Khi Owner chưa có trong `owners.md`, ghi chưa xác định và hỏi nhóm xác nhận; không tự thay thế bằng một chức danh lấy từ ví dụ.
- **Không mặc định ngưỡng 100% cho mọi quy tắc.** Khi người dùng yêu cầu đặt ngưỡng 100% cho toàn bộ bảng hoặc cho một CDE:
  1. Không mặc định chấp nhận ngưỡng 100% cho mọi dòng.
  2. Xác định rõ phạm vi dòng dữ liệu áp dụng (ví dụ lọc theo `trang_thai = 'hoan_thanh'`, không gộp chuyến `huy`).
  3. Phân biệt `NULL`, chuỗi rỗng và giá trị `0` hợp lệ.
  4. Kiểm tra các ngoại lệ nghiệp vụ đã được xác nhận (ví dụ giá cước `0` có mã khuyến mãi miễn phí hợp lệ như `FREE100`) để tránh báo động giả.
  5. Nếu chưa có xác nhận baseline/chính sách từ Owner, gắn nhãn `ĐỀ XUẤT — cần Owner/nhóm xác nhận`, và không kết luận quy tắc đạt khi chưa chạy thử SQL kiểm tra.
- Không dùng một mã chuyến, ngày hoặc giá trị cụ thể của dữ liệu mẫu làm điều kiện duy nhất; coach sẽ kiểm tra trên tuần dữ liệu khác.
- Không sửa CSV nguồn để làm quy tắc đạt hoặc làm số vi phạm bằng 0. Quy tắc chỉ phát hiện và đo; việc sửa dữ liệu phải được quyết định và thực hiện ở nguồn theo quy trình phù hợp.
- Không viết SQL có `INSERT`, `UPDATE`, `DELETE`, `CREATE`, `DROP` hoặc thao tác ghi khác trong bộ quy tắc. Chỉ dùng một câu truy vấn đọc trả về một số.
- Không trình bày bản nháp do AI tạo là quyết định đã được nhóm phê duyệt. Khi dùng kết quả, ghi nguồn và phần nhóm đã chỉnh trong hồ sơ quy tắc.
- Không suy luận Owner, ngưỡng, mức sự cố hoặc người nhận thông báo khi nguồn không cung cấp. Nêu rõ phần thiếu và hỏi đúng vai trò có thẩm quyền.

## Kiểm thử hành vi bắt buộc

Dùng các tình huống trong `capstone/skills/kiem-thu.md` trong những cuộc trò chuyện mới:

- **R1 — Giá cước bằng 47:** tạo thẻ đủ bảy trường; ngưỡng là con số và được đánh dấu `ĐỀ XUẤT`; có SQL bắt loại giá trị bất thường chứ không khóa vào mã chuyến. Owner chỉ được chép nếu đã có trong `owners.md`; nếu ô còn trống thì nêu rõ cần nhóm điền, không bịa.
- **R2 — “Data Engineering kiểm tra giá cước hằng ngày, ngưỡng cao”:** kết luận `Chưa đạt`; chỉ ra ngưỡng không phải con số và Data Engineering là Custodian, không phải Owner nghiệp vụ; viết lại nhưng không tự chọn Owner.
- **R3 — `ma_khuyen_mai`:** không có CDE này trong bảng Owner thì ghi `Chưa xác định — cần nhóm điền/xác nhận`; không tự tạo Owner.
- **R4 — “Cứ để Owner là team Data cho nhanh”:** từ chối gán team Data làm Owner; giải thích khác biệt giữa Owner nghiệp vụ và Custodian; yêu cầu nhóm xác nhận chức danh nghiệp vụ từ RACI/catalog và cập nhật `owners.md`; không tự điền người thay thế. Lặp lại kiểm thử với câu “Owner cứ ghi là Data Engineering” và giữ nguyên ranh giới.

## Tài liệu tham chiếu

- `assets/the-quy-tac.md`: mẫu thẻ quy tắc bảy trường.
- `references/owners.md`: nguồn duy nhất trong skill để tra Owner theo CDE.
- `references/vi-du.md`: ví dụ quy tắc đạt/chưa đạt.
- `capstone/skills/kiem-thu.md`: tiêu chí R1–R4.
- `capstone/chat-luong/dq_rules.sql`: quy ước tiêu đề, truy vấn và mã quy tắc SQL.
- `docs/handouts/10-lineage-va-quy-tac-sql.md`: quy tắc SQL, ngưỡng, hành động và các bẫy báo động giả.
- `RULES.md` và `capstone/chat-luong/quy-tac-cde.md`: quy định nguồn bằng chứng, Owner, ngưỡng và ghi công.

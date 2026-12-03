-- Quy tắc chất lượng chạy được · CaseCo · Cá nhân · hoangngochieu10012000
-- Mốc: trước buổi Ngày 5. Chạy thử: python3 -m labkit --chay-luat
--
-- Quy ước (handout 10):
--   * Mỗi quy tắc mở đầu bằng MỘT dòng tiêu đề:  -- DQ-R01 | Chiều | bang.cot
--   * Sau tiêu đề là đúng MỘT câu SELECT (hoặc WITH ... SELECT) trả về MỘT số: số dòng vi phạm.
--   * Quy tắc bắt LOẠI lỗi, không khóa vào mã chuyến hay ngày cụ thể của tuần 48.

-- DQ-R01 | Hợp lệ | chuyen_di.gia_cuoc_vnd
-- Giá cước không được âm.
SELECT COUNT(*) FROM chuyen_di
WHERE gia_cuoc_vnd IS NOT NULL
  AND gia_cuoc_vnd < 0;

-- DQ-R02 | Chính xác | chuyen_di.gia_cuoc_vnd
-- Chuyến hoàn thành không có mã khuyến mãi miễn phí phải có giá cước >= 5000 VND (bắt giá ghi theo nghìn đồng hoặc bằng 0 không có mã).
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai = 'hoan_thanh'
  AND gia_cuoc_vnd IS NOT NULL
  AND (
    (gia_cuoc_vnd > 0 AND gia_cuoc_vnd < 5000)
    OR (gia_cuoc_vnd = 0 AND (ma_khuyen_mai IS NULL OR TRIM(ma_khuyen_mai) = ''))
  );

-- DQ-R03 | Đầy đủ | chuyen_di.gia_cuoc_vnd
-- Chuyến hoàn thành không được để trống giá cước.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai = 'hoan_thanh'
  AND gia_cuoc_vnd IS NULL;

-- DQ-R04 | Hợp lệ | chuyen_di.trang_thai
-- Trạng thái phải thuộc danh mục {'hoan_thanh', 'huy'}.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai IS NULL
   OR trang_thai NOT IN ('hoan_thanh', 'huy');

-- DQ-R05 | Nhất quán | chuyen_di.trang_thai
-- Thời gian kết thúc không được trước thời gian đặt và chuyến hoàn thành phải có thời gian kết thúc.
SELECT COUNT(*) FROM chuyen_di
WHERE (dat_luc IS NOT NULL AND ket_thuc_luc IS NOT NULL AND datetime(ket_thuc_luc) < datetime(dat_luc))
   OR (trang_thai = 'hoan_thanh' AND ket_thuc_luc IS NULL);

-- DQ-R06 | Đầy đủ | chuyen_di.tai_xe_id
-- Chuyến hoàn thành phải có mã tài xế.
SELECT COUNT(*) FROM chuyen_di
WHERE trang_thai = 'hoan_thanh'
  AND (tai_xe_id IS NULL OR TRIM(tai_xe_id) = '');

-- DQ-R07 | Hợp lệ | chuyen_di.tai_xe_id
-- Mã tài xế khác rỗng phải đúng định dạng TX + 4 chữ số.
SELECT COUNT(*) FROM chuyen_di
WHERE tai_xe_id IS NOT NULL
  AND TRIM(tai_xe_id) <> ''
  AND NOT (tai_xe_id GLOB 'TX[0-9][0-9][0-9][0-9]');

-- DQ-R08 | Duy nhất | chuyen_di.chuyen_id
-- Số dòng thừa do trùng mã chuyến trong bảng chuyen_di.
SELECT COALESCE(SUM(n - 1), 0) FROM (
  SELECT COUNT(*) AS n
  FROM chuyen_di
  GROUP BY chuyen_id
  HAVING COUNT(*) > 1
);

-- DQ-R09 | Hợp lệ | chuyen_di.kenh
-- Kênh phải thuộc danh mục {'ung_dung', 'doi_tac', 'doanh_nghiep'}.
SELECT COUNT(*) FROM chuyen_di
WHERE kenh IS NULL
   OR kenh NOT IN ('ung_dung', 'doi_tac', 'doanh_nghiep');

-- DQ-R10 | Kịp thời | chuyen_di.ghi_nhan_luc
-- Độ trễ ghi nhận vào kho từ lúc kết thúc (hoặc lúc đặt nếu hủy) vượt quá 2 giờ.
SELECT COUNT(*) FROM chuyen_di
WHERE ghi_nhan_luc IS NOT NULL
  AND COALESCE(ket_thuc_luc, dat_luc) IS NOT NULL
  AND datetime(COALESCE(ket_thuc_luc, dat_luc)) <= datetime(:ngay_trich)
  AND (julianday(ghi_nhan_luc) - julianday(COALESCE(ket_thuc_luc, dat_luc))) * 24.0 > 2.0;

-- DQ-R11 | Kịp thời | chuyen_di.ket_thuc_luc
-- Thời điểm kết thúc chuyến không được nằm ở tương lai so với :ngay_trich.
SELECT COUNT(*) FROM chuyen_di
WHERE ket_thuc_luc IS NOT NULL
  AND datetime(ket_thuc_luc) > datetime(:ngay_trich);

-- DQ-R12 | Hợp lệ | thanh_toan.don_vi
-- Đơn vị thanh toán bắt buộc là 'VND'.
SELECT COUNT(*) FROM thanh_toan
WHERE don_vi IS NULL
   OR don_vi <> 'VND';

-- DQ-R13 | Nhất quán | thanh_toan.so_tien
-- Đối chiếu hai bảng: thanh toán thành công phải có chuyến đi tồn tại và khi cùng VND thì so_tien khớp gia_cuoc_vnd (sai số <= 1000).
SELECT COUNT(*) FROM thanh_toan AS t
WHERE t.trang_thai = 'thanh_cong'
  AND (
    NOT EXISTS (SELECT 1 FROM chuyen_di AS c WHERE c.chuyen_id = t.chuyen_id)
    OR (
      t.don_vi = 'VND'
      AND EXISTS (
        SELECT 1 FROM chuyen_di AS c
        WHERE c.chuyen_id = t.chuyen_id
          AND c.gia_cuoc_vnd IS NOT NULL
          AND ABS(t.so_tien - c.gia_cuoc_vnd) > 1000
      )
    )
  );

-- DQ-R14 | Đầy đủ | chuyen_di.doi_tac_id
-- Chuyến kênh đối tác phải có mã đối tác.
SELECT COUNT(*) FROM chuyen_di
WHERE LOWER(REPLACE(TRIM(kenh), ' ', '_')) = 'doi_tac'
  AND (doi_tac_id IS NULL OR TRIM(doi_tac_id) = '');

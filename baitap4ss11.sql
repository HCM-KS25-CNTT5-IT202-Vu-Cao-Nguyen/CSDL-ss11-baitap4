
-- PHẦN A: Phân tích và đề xuất giải pháp

/* [I/O DEFINITION]
 IN  p_patient_id  INT            : Mã bệnh nhân (có thể NULL)
 IN  p_phone       VARCHAR(15)    : Số điện thoại (có thể NULL)
 OUT p_total_debt  DECIMAL(15,2)  : Tổng nợ trả về Frontend
 OUT p_message     VARCHAR(100)   : Thông báo trạng thái */


-- [GIẢI PHÁP 1 - RẼ NHÁNH IF/ELSEIF]
-- Dùng IF/ELSEIF kiểm tra từng trường hợp riêng biệt.
-- Nếu có ID  → SELECT WHERE patient_id = p_patient_id
-- Nếu có Phone → SELECT WHERE phone = p_phone
-- Ưu tiên: ID > Phone khi cả 2 cùng được truyền vào.
-- Ưu: Rõ ràng, dễ đọc, kiểm soát thứ tự ưu tiên tốt.
-- Nhược: Nhiều dòng code hơn, lặp logic SELECT 2 lần.

-- [GIẢI PHÁP 2 - WHERE LINH HOẠT (OR + IS NOT NULL)]
-- Dùng một câu SELECT duy nhất với điều kiện OR:
-- WHERE (patient_id = p_patient_id AND p_patient_id IS NOT NULL)
--    OR (phone = p_phone AND p_phone IS NOT NULL)
-- Ưu: Ngắn gọn, chỉ 1 câu query.
-- Nhược: Khó ưu tiên ID > Phone, OR làm chậm index scan,
--        có thể trả về 2 bản ghi nếu không xử lý thêm.

-- [LỰA CHỌN] Giải pháp 1 — IF/ELSEIF
-- Lý do: An toàn hơn cho hệ thống y tế, kiểm soát rõ từng
-- kịch bản, tránh rủi ro trả nhầm dữ liệu bệnh nhân.

-- Phần B: Triển khai code

DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN  p_patient_id  INT,
    IN  p_phone       VARCHAR(15),
    OUT p_total_debt  DECIMAL(15,2),
    OUT p_message     VARCHAR(100)
)
BEGIN
    DECLARE v_debt DECIMAL(15,2) DEFAULT NULL;

    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại';

    ELSEIF p_patient_id IS NOT NULL THEN
        SELECT total_debt INTO v_debt
        FROM Patients
        WHERE patient_id = p_patient_id;

        IF v_debt IS NULL THEN
            SET p_total_debt = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';
        ELSE
            SET p_total_debt = v_debt;
            SET p_message = 'Tìm thấy bệnh nhân';
        END IF;

    ELSE
        SELECT total_debt INTO v_debt
        FROM Patients
        WHERE phone = p_phone;

        IF v_debt IS NULL THEN
            SET p_total_debt = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';
        ELSE
            SET p_total_debt = v_debt;
            SET p_message = 'Tìm thấy bệnh nhân';
        END IF;
    END IF;
END //

DELIMITER ;

-- Nghiệm thu: 


-- (1) Chỉ truyền ID
CALL GetPatientDebt(101, NULL, @no, @tb);
SELECT @no AS TongNo, @tb AS ThongBao;

-- (2) Chỉ truyền Phone
CALL GetPatientDebt(NULL, '0901234567', @no, @tb);
SELECT @no AS TongNo, @tb AS ThongBao;

-- (3) Truyền NULL cả 2 — chặn lỗi
CALL GetPatientDebt(NULL, NULL, @no, @tb);
SELECT @no AS TongNo, @tb AS ThongBao;

-- (4) Dữ liệu không tồn tại
CALL GetPatientDebt(9999, NULL, @no, @tb);
SELECT @no AS TongNo, @tb AS ThongBao;

CREATE DATABASE B3;
USE B3;
CREATE TABLE Price_Changes_Log (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Medicine_ID INT,
    Old_Price DECIMAL(15, 2),
    New_Price DECIMAL(15, 2),
    Status NVARCHAR(20),
    Price_Diff DECIMAL(15, 2),
    Change_Date DATETIME DEFAULT CURRENT_TIMESTAMP
);
DELIMITER $$
-- Thời điểm: BEFORE UPDATE trên bảng Medicines.
-- Lý do dùng BEFORE: Chúng ta cần kiểm tra tính hợp lệ của giá mới (không được ≤ 0)
--  và chặn giao dịch ngay lập tức nếu dữ liệu sai trước khi nó kịp ghi vào database. 
CREATE TRIGGER trg_Price_Changes_Log
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- 1. Chặn giá mới <= 0
    IF NEW.Price <= 0 THEN
        -- Gây lỗi để chặn giao dịch 
        RESIGNAL SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- 2. Chỉ ghi log khi giá thực sự thay đổi
    IF NEW.Price != OLD.Price THEN
        IF NEW.Price > OLD.Price THEN
            INSERT INTO Price_Changes_Log (Medicine_ID, Old_Price, New_Price, Status, Price_Diff)
            VALUES (OLD.ID, OLD.Price, NEW.Price, 'TĂNG GIÁ', NEW.Price - OLD.Price);
        ELSE
            INSERT INTO Price_Changes_Log (Medicine_ID, Old_Price, New_Price, Status, Price_Diff)
            VALUES (OLD.ID, OLD.Price, NEW.Price, 'GIẢM GIÁ', OLD.Price - NEW.Price);
        END IF;
    END IF;
END$$

DELIMITER ;
UPDATE Medicines SET Price = 50000 WHERE ID = 1; 

UPDATE Medicines SET Price = 45000 WHERE ID = 1;

UPDATE Medicines SET Stock = 100 WHERE ID = 1;

UPDATE Medicines SET Price = -5000 WHERE ID = 1;
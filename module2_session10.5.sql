CREATE SCHEMA session10_5;
USE session10_5;
CREATE TABLE orders (
order_id INT AUTO_INCREMENT PRIMARY KEY,
customer_name VARCHAR (50) NOT NULL,
total_amount DECIMAL (10,2) NOT NULL,
order_date DATETIME NOT NULL,
order_status VARCHAR (50) NOT NULL DEFAULT 'Pending',
CHECK (order_status IN ('Pending', 'Shipping', 'Completed', 'Cancelled'))
);
CREATE TABLE order_logs (
log_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT,
old_status DECIMAL (10,2) NOT NULL,
new_status DECIMAL (10,2) NOT NULL,
log_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Tạo Trigger after_order_status_update:
-- Kích hoạt sau khi (AFTER) cập nhật dữ liệu vào bảng orders.
-- Logic: Kiểm tra xem cột status có thay đổi hay không.
-- Nếu trạng thái thay đổi (OLD.status <> NEW.status), hãy chèn một bản ghi vào bảng order_logs để lưu lại vết.
DELIMITER //
CREATE TRIGGER after_order_status_update
AFTER UPDATE ON orders
FOR EACH ROW 
BEGIN
IF OLD.order_status <> NEW.order_status THEN 
INSERT INTO order_logs (order_id,
old_status,
new_status,
log_date)
VALUES (OLD.order_id, OLD.order_status, NEW.order_status, NOW());
END IF;
END //
DELIMITER ;


-- CASE 1 : Đổi trạng thái (Sẽ được ghi log)
UPDATE orders SET order_status = 'Shipping' WHERE order_id = 1;
SELECT * FROM order_logs;
-- CASE 2: Chỉ sửa tên (k ghi log)
UPDATE orders SET customer_name = 'Nguyen Van B' WHERE order_id = 1;
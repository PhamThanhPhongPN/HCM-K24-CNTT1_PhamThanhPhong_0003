CREATE DATABASE Hack1;
USE Hack1;

-- PHAN 1: Tao CSDL va cac bang
-- 1. Tao bang
CREATE TABLE department(
	department_id VARCHAR(10) Primary key not null,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(255) NOT NULL
);

CREATE TABLE employee(
	employee_id VARCHAR(10) NOT NULL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    hire_date DATE NOT NULL,
    department_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (department_id) REFERENCES department(department_id)
);

CREATE TABLE project(
	project_id INT auto_increment PRIMARY KEY NOT NULL,
    project_name VARCHAR(150) NOT NULL,
    budget DECIMAL(15,2) NOT NULL,
    status VARCHAR(50) NOT NULL
);

CREATE TABLE assignment(
	assignment_id INT auto_increment PRIMARY KEY NOT NULL,
    employee_id VARCHAR(10) NOT NULL,
    FOREIGN KEY (employee_id) REFERENCES employee(employee_id),
    project_id INT NOT NULL,
    FOREIGN KEY (project_id) REFERENCES project(project_id),
    role VARCHAR(50) NOT NULL,
    bonus_amount DECIMAL(10,2)
);

-- 2. chen du lieu
INSERT INTO department
VALUES ('D001','Information Technology','Floor 4, Building A'),
	('D002', 'Human Resources', 'Floor 2, Building B'),
    ('D003', 'Finance & Accounting', 'Floor 3, Building A'),
    ('D004', 'Marketing & Sales', 'Floor 5, Building C'),
    ('D005', 'Research & Development', 'Floor 6, Building D');

INSERT INTO employee
VALUES ('E001', 'Nguyen Minh Anh', 'anh.nm@company.com', '0912345678', '2022-01-15', 'D001'),
	('E002', 'Tran Thi Thanh', 'thanh.tt@company.com', '0923456789', '2021-05-20', 'D002'),
	('E003', 'Pham Hoang Nam', 'nam.ph@company.com', '0934567890', '2023-03-10', 'D001'),
    ('E004', 'Le Thu Thao', 'thao.lt@company.com', '0945678901', '2020-11-25', 'D003'),
    ('E005', 'Vu Duc Cuong', 'cuong.vd@company.com', '0956789012', '2024-02-01', 'D005');
    
INSERT INTO project
VALUES (NULL, 'ERP System Upgrade', 500000.00, 'Pending'),
	(null, 'Mobile App Launch', 250000.00, 'Pending'),
    (NULL, 'Annual Financial Audit', 100000.00, 'Completed'),
    (NULL, 'Market Expansion Asia', 800000.00, 'Active'),
    (null, 'AI Research Pilot', 150000.00, 'Pending');
    
INSERT INTO assignment
VALUES (null, 'E001', 1, 'Manager', 2000.00),
	(null, 'E003', 1, 'Developer', 1700.00),
    (null, 'E002', 4, 'Developer', 1500.00),
    (null, 'E004', 3, 'Tester', 1200.00),
    (null, 'E005', 5, 'Tester', 1000.00);
    
-- 3. Thay đổi địa chỉ (location) của phòng ban có mã department_id = 'D003' thành "Landmark Tower, HCM City".
UPDATE department
SET location = 'Landmark Tower, HCM City'
WHERE department_id = 'D003';

-- 4. Dự án có mã project_id = 1 được phê duyệt tăng ngân sách. Hãy cập nhật budget tăng thêm 20% và chuyển trạng thái status thành 'Active'.
UPDATE project
SET status = 'Active' AND budget = budget * 1.2
WHERE project_id = 1;

-- 5. Xóa tất cả các bản ghi trong bảng assignment của những nhân viên có mức phụ cấp (bonus_amount) nhỏ hơn 1200 và thuộc các dự án đã có trạng thái status là 'Completed'.
DELETE FROM assignment
WHERE bonus_amount < 1200 
AND project_id IN (
	SELECT project_id FROM project
    WHERE status = 'Completed'
);

-- PHAN 2: Truy van co ban

-- 6. Liệt kê project_id, project_name của các dự án có ngân sách (budget) lớn hơn 300,000 và đang ở trạng thái 'Active'.
SELECT project_id, project_name 
FROM project WHERE budget > 300000 AND status = 'Active';

-- 7. Lấy thông tin full_name, email, phone_number của các nhân viên mà trong họ tên có chứa từ khóa 'Anh'.
SELECT full_name, email, phone_number
FROM employee WHERE full_name LIKE '%Anh%';

-- 8. Hiển thị employee_id, full_name, hire_date. Kết quả được sắp xếp theo ngày vào làm (hire_date) giảm dần (người mới vào làm nhất hiện lên đầu).
SELECT employee_id, full_name, hire_date 
FROM employee ORDER BY hire_date DESC;

-- 9. Lấy thông tin 3 nhân viên đầu tiên có ngày vào làm sớm nhất trong công ty.
SELECT * FROM employee
ORDER BY hire_date ASC
LIMIT 3;

-- 10. Hiển thị mã và tên nhân viên, bỏ qua 2 bản ghi đầu tiên và lấy 2 bản ghi tiếp theo (thực hiện phân trang dữ liệu).
SELECT employee_id, full_name FROM employee
LIMIT 2 OFFSET 2;

-- PHAN 3: Truy van du lieu nang cao

-- 11. Hiển thị danh sách gồm: employee_id, full_name và department_name (tên phòng ban tương ứng của nhân viên đó).
SELECT e.employee_id, e.full_name, d.department_name 
FROM employee e
JOIN department d ON e.department_id = d.department_id;

-- 12. Liệt kê tất cả các phòng ban trong hệ thống và mã nhân viên thuộc phòng đó. Kết quả phải bao gồm cả những phòng ban hiện chưa có nhân viên nào
SELECT d.department_id, d.department_name, e.employee_id
FROM department d
LEFT JOIN employee e ON e.department_id = d.department_id;

-- 13. Tính tổng ngân sách (SUM(budget)) của các dự án theo từng trạng thái (status). 
SELECT status, SUM(budget) as tong_ngan_sach FROM project
GROUP BY status;

-- 14. Thống kê số lượng dự án mà mỗi nhân viên đang tham gia. Chỉ hiển thị những nhân viên tham gia từ 2 dự án trở lên.
SELECT e.employee_id, e.full_name, COUNT(a.project_id) as so_du_an FROM employee e
JOIN assignment a ON e.employee_id = a.employee_id
GROUP BY e.employee_id, e.full_name
HAVING COUNT(a.project_id) >= 2;

-- 15. Lấy thông tin chi tiết các dự án (project_id, project_name, budget) có mức ngân sách cao hơn mức ngân sách trung bình của tất cả dự án trong công ty.
SELECT project_id, project_name, budget FROM project 
WHERE budget > (
	SELECT AVG(budget) FROM project);

-- 16. Hiển thị full_name và email của những nhân viên đang tham gia vào dự án có tên là 'ERP System Upgrade'
SELECT e.full_name, e.email FROM employee e
JOIN assignment a ON e.employee_id = a.employee_id
JOIN project p ON a.project_id = p.project_id
WHERE p.project_name = 'ERP System Upgrade';

-- 17. Hiển thị một bảng báo cáo gồm: full_name (nhân viên), department_name (tên phòng), project_name (tên dự án tham gia), role (vai trò trong dự án) và bonus_amount (tiền thưởng)
SELECT e.full_name, d.department_name, p.project_name, a.role, a.bonus_amount FROM assignment a
JOIN employee e ON e.employee_id = a.employee_id
JOIN department d ON d.department_id = e.department_id
JOIN project p ON p.project_id = a.project_id;
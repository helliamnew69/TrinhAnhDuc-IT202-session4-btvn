-- Bài thực hành SQL - Hệ thống học trực tuyến
-- Họ tên: .....................  MSSV: .....................

-- Trước khi chạy: mở MySQL Workbench, kết nối server, rồi chạy từng phần

-- =============================================
-- PHẦN I: TẠO DATABASE VÀ CÁC BẢNG (DDL)
-- =============================================

-- Tạo database mới (nếu chưa có thì tạo, có rồi thì bỏ qua)
CREATE DATABASE IF NOT EXISTS online_learning;

-- Chọn database vừa tạo để làm việc
USE online_learning;

-- ----- Tạo bảng Student (Sinh viên) -----
-- Lưu thông tin cơ bản của sinh viên
-- student_id là khóa chính, tự tăng
-- email phải duy nhất (không trùng)
CREATE TABLE Student (
    student_id  INT          NOT NULL AUTO_INCREMENT,
    full_name   VARCHAR(100) NOT NULL,        -- họ và tên, bắt buộc nhập
    dob         DATE         NOT NULL,        -- ngày sinh, bắt buộc nhập
    email       VARCHAR(150) NOT NULL,        -- email, bắt buộc nhập
    PRIMARY KEY (student_id),
    UNIQUE (email)                            -- không cho phép 2 sv cùng email
);

-- ----- Tạo bảng Instructor (Giảng viên) -----
-- Tương tự Student nhưng không có ngày sinh
CREATE TABLE Instructor (
    instructor_id INT          NOT NULL AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL,
    PRIMARY KEY (instructor_id),
    UNIQUE (email)
);

-- ----- Tạo bảng Course (Khóa học) -----
-- Mỗi khóa học do 1 giảng viên phụ trách
-- instructor_id là FOREIGN KEY trỏ sang bảng Instructor
CREATE TABLE Course (
    course_id     INT          NOT NULL AUTO_INCREMENT,
    course_name   VARCHAR(200) NOT NULL,
    description   TEXT,                       -- mô tả ngắn, có thể để trống
    num_sessions  INT          NOT NULL,       -- số buổi học
    instructor_id INT          NOT NULL,       -- giảng viên phụ trách
    PRIMARY KEY (course_id),
    FOREIGN KEY (instructor_id) REFERENCES Instructor(instructor_id),
    CHECK (num_sessions > 0)                  -- số buổi phải lớn hơn 0
);

-- ----- Tạo bảng Enrollment (Đăng ký học) -----
-- Ghi lại sinh viên nào đăng ký khóa học nào
-- UNIQUE(student_id, course_id) đảm bảo không đăng ký trùng
CREATE TABLE Enrollment (
    enrollment_id INT  NOT NULL AUTO_INCREMENT,
    student_id    INT  NOT NULL,
    course_id     INT  NOT NULL,
    enrolled_date DATE NOT NULL,              -- ngày đăng ký
    PRIMARY KEY (enrollment_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id)  REFERENCES Course(course_id),
    UNIQUE (student_id, course_id)            -- 1 sv không đăng ký 1 khóa 2 lần
);

-- ----- Tạo bảng Result (Kết quả học tập) -----
-- Lưu điểm giữa kỳ và cuối kỳ của từng sinh viên trong từng khóa học
-- Điểm phải từ 0 đến 10 (dùng CHECK để ràng buộc)
CREATE TABLE Result (
    result_id     INT            NOT NULL AUTO_INCREMENT,
    student_id    INT            NOT NULL,
    course_id     INT            NOT NULL,
    midterm_score DECIMAL(4, 1), -- điểm giữa kỳ (VD: 7.5), có thể chưa có
    final_score   DECIMAL(4, 1), -- điểm cuối kỳ, có thể chưa có
    PRIMARY KEY (result_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id)  REFERENCES Course(course_id),
    UNIQUE (student_id, course_id),           -- mỗi sv chỉ có 1 kết quả / khóa
    CHECK (midterm_score IS NULL OR (midterm_score >= 0 AND midterm_score <= 10)),
    CHECK (final_score   IS NULL OR (final_score   >= 0 AND final_score   <= 10))
);


-- =============================================
-- PHẦN II: THÊM DỮ LIỆU MẪU (INSERT)
-- =============================================

-- Thêm 5 sinh viên
-- Lưu ý: không cần nhập student_id vì đã có AUTO_INCREMENT tự tăng
INSERT INTO Student (full_name, dob, email) VALUES
    ('Nguyen Van An',   '2004-03-15', 'an.nva@sv.edu.vn'),
    ('Tran Thi Bich',   '2004-07-22', 'bich.tt@sv.edu.vn'),
    ('Le Minh Chau',    '2004-01-09', 'chau.lm@sv.edu.vn'),
    ('Pham Quoc Dung',  '2004-11-30', 'dung.pq@sv.edu.vn'),
    ('Hoang Thi Lan',   '2004-05-18', 'lan.ht@sv.edu.vn');

-- Thêm 5 giảng viên
INSERT INTO Instructor (full_name, email) VALUES
    ('Nguyen Huu Phuc',  'phuc.nh@gv.edu.vn'),
    ('Tran Khanh Linh',  'linh.tk@gv.edu.vn'),
    ('Le Van Trung',     'trung.lv@gv.edu.vn'),
    ('Pham Thi Hoa',     'hoa.pt@gv.edu.vn'),
    ('Vo Thanh Son',     'son.vt@gv.edu.vn');

-- Thêm 5 khóa học
-- instructor_id phải khớp với id đã có trong bảng Instructor bên trên
INSERT INTO Course (course_name, description, num_sessions, instructor_id) VALUES
    ('Lap trinh Python co ban',   'Hoc Python tu dau: bien, vong lap, ham, file.',   30, 1),
    ('Co so du lieu SQL',         'Thiet ke CSDL, viet lenh DDL va DML co ban.',     24, 2),
    ('Giai tich 1',               'Gioi han, dao ham, tich phan va ung dung.',       45, 3),
    ('Ky nang giao tiep',         'Thuyet trinh, viet bao cao, lam viec nhom.',      20, 4),
    ('An toan thong tin co ban',  'Bao mat, ma hoa, phong chong tan cong mang.',     28, 5);

-- Thêm dữ liệu đăng ký học
-- Mỗi sinh viên đăng ký 2-3 khóa, tổng cộng 12 lượt đăng ký
INSERT INTO Enrollment (student_id, course_id, enrolled_date) VALUES
    (1, 1, '2024-09-01'),   -- An  dang ky Python
    (1, 2, '2024-09-01'),   -- An  dang ky SQL
    (1, 3, '2024-09-02'),   -- An  dang ky Giai tich
    (2, 1, '2024-09-03'),   -- Bich dang ky Python
    (2, 4, '2024-09-03'),   -- Bich dang ky Giao tiep
    (3, 2, '2024-09-04'),   -- Chau dang ky SQL
    (3, 5, '2024-09-04'),   -- Chau dang ky An toan TT
    (4, 1, '2024-09-05'),   -- Dung dang ky Python
    (4, 3, '2024-09-05'),   -- Dung dang ky Giai tich
    (4, 5, '2024-09-06'),   -- Dung dang ky An toan TT
    (5, 2, '2024-09-07'),   -- Lan  dang ky SQL
    (5, 4, '2024-09-07');   -- Lan  dang ky Giao tiep

-- Thêm kết quả học tập tương ứng với từng lượt đăng ký
INSERT INTO Result (student_id, course_id, midterm_score, final_score) VALUES
    (1, 1, 8.0,  8.5),
    (1, 2, 7.5,  8.0),
    (1, 3, 6.0,  6.5),
    (2, 1, 9.0,  9.5),
    (2, 4, 8.5,  9.0),
    (3, 2, 7.0,  7.5),
    (3, 5, 8.0,  8.5),
    (4, 1, 5.5,  6.0),
    (4, 3, 4.5,  5.0),
    (4, 5, 7.5,  7.0),
    (5, 2, 9.0,  9.5),
    (5, 4, 8.0,  8.5);


-- =============================================
-- PHẦN III: CẬP NHẬT DỮ LIỆU (UPDATE)
-- =============================================

-- 1. Cập nhật email mới cho sinh viên Nguyen Van An (id = 1)
UPDATE Student
SET   email = 'annguyenvan.new@sv.edu.vn'
WHERE student_id = 1;

-- 2. Cập nhật mô tả khóa học SQL (course_id = 2)
UPDATE Course
SET   description = 'Thiet ke CSDL, DDL/DML nang cao, stored procedure va index.'
WHERE course_id = 2;

-- 3. Cập nhật điểm cuối kỳ môn SQL của sinh viên Le Minh Chau (student_id=3, course_id=2)
UPDATE Result
SET   final_score = 8.5
WHERE student_id = 3
  AND course_id  = 2;


-- =============================================
-- PHẦN IV: XÓA DỮ LIỆU (DELETE)
-- =============================================

-- Xóa kết quả học tập trước (vì Result có FOREIGN KEY đến Enrollment)
-- Sinh viên Pham Quoc Dung (id=4) không còn học Giai tich (id=3)
DELETE FROM Result
WHERE student_id = 4
  AND course_id  = 3;

-- Sau đó mới xóa lượt đăng ký
DELETE FROM Enrollment
WHERE student_id = 4
  AND course_id  = 3;


-- =============================================
-- PHẦN V: TRUY VẤN DỮ LIỆU (SELECT)
-- =============================================

-- 1. Lấy danh sách tất cả sinh viên
SELECT *
FROM Student;

-- 2. Lấy danh sách tất cả giảng viên
SELECT *
FROM Instructor;

-- 3. Lấy danh sách các khóa học
--    Dùng JOIN để hiện tên giảng viên thay vì chỉ hiện instructor_id
SELECT c.course_id,
       c.course_name,
       c.description,
       c.num_sessions,
       i.full_name AS instructor_name
FROM Course     c
JOIN Instructor i ON c.instructor_id = i.instructor_id;

-- 4. Lấy thông tin các lượt đăng ký học
--    JOIN 3 bảng: Enrollment + Student + Course
SELECT e.enrollment_id,
       s.full_name   AS student_name,
       c.course_name,
       e.enrolled_date
FROM Enrollment e
JOIN Student    s ON e.student_id = s.student_id
JOIN Course     c ON e.course_id  = c.course_id;

-- 5. Lấy kết quả học tập
--    Cũng JOIN để thấy tên sinh viên và tên khóa học
SELECT r.result_id,
       s.full_name   AS student_name,
       c.course_name,
       r.midterm_score,
       r.final_score
FROM Result  r
JOIN Student s ON r.student_id = s.student_id
JOIN Course  c ON r.course_id  = c.course_id;

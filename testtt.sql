CREATE DATABASE IF NOT EXISTS QLSinhVien;
USE QLSinhVien;

CREATE TABLE Department (
DeptID VARCHAR(5) PRIMARY KEY,
DeptName VARCHAR(50)
);

CREATE TABLE Student (
StudentID VARCHAR(6) PRIMARY KEY,
FullName VARCHAR(50),
Gender VARCHAR(10),
BirthDate DATE,
DeptID VARCHAR(5),
FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Course (
CourseID VARCHAR(6) PRIMARY KEY,
CourseName VARCHAR(50),
Credits INT
);

CREATE TABLE Enrollment (
StudentID VARCHAR(6),
CourseID VARCHAR(6),
Score DECIMAL(4,2),
PRIMARY KEY (StudentID, CourseID),
FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);
-- Câu 1: Tạo View ViewStudentBasic và truy vấn dữ liệu
CREATE VIEW ViewStudentBasic AS
SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID;

-- Truy vấn kiểm tra View
SELECT * FROM ViewStudentBasic;

-- Câu 2: Tạo Regular Index idxFullName cho cột FullName
CREATE INDEX idxFullName ON Student(FullName);

-- Câu 3: Tạo và gọi Stored Procedure GetStudentsIT
DELIMITER //
CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT s.StudentID, s.FullName, s.Gender, s.BirthDate, d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //
DELIMITER ;

-- Gọi Procedure
CALL GetStudentsIT();


-- Câu 4a: Tạo View ViewStudentCountByDept thống kê số lượng SV mỗi khoa
CREATE VIEW ViewStudentCountByDept AS
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName;

-- Câu 4b: Truy vấn hiển thị khoa có nhiều sinh viên nhất từ View trên
SELECT DeptName, TotalStudents
FROM ViewStudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;

-- Câu 5a: Viết Stored Procedure GetTopScoreStudent (Tìm SV điểm cao nhất môn)
DELIMITER //
CREATE PROCEDURE GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
    SELECT s.StudentID, s.FullName, e.Score
    FROM Student s
    JOIN Enrollment e ON s.StudentID = e.StudentID
    WHERE e.CourseID = varCourseID
    ORDER BY e.Score DESC
    LIMIT 1;
END //
DELIMITER ;

-- Câu 5b: Gọi thủ tục tìm sinh viên điểm cao nhất môn "Database Systems" (C00001)
CALL GetTopScoreStudent('C00001');

-- ==========================================
-- PHẦN C – GIỎI (3đ)
-- ==========================================

-- Câu 6a: Tạo View ViewITEnrollmentDB với ràng buộc WITH CHECK OPTION
CREATE VIEW ViewITEnrollmentDB AS
SELECT e.StudentID, e.CourseID, e.Score
FROM Enrollment e
JOIN Student s ON e.StudentID = s.StudentID
JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology' AND e.CourseID = 'C00001'
WITH CHECK OPTION;

-- Câu 6b: Viết Stored Procedure UpdateScoreITDB sử dụng INOUT
DELIMITER //
CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
    -- Kiểm tra logic: Nếu điểm mới > 10 thì tự động gán lại bằng 10
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    -- Thực hiện cập nhật điểm thông qua View
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
END //
DELIMITER ;

-- Câu 6c: Viết lệnh CALL để kiểm tra quy trình cập nhật
-- Khai báo biến session nhận giá trị INOUT
SET @newScore = 11.5; -- Truyền điểm > 10 để test ràng buộc

-- Gọi thủ tục
CALL UpdateScoreITDB('SV0001', @newScore);

-- Hiển thị lại biến session để xem điểm đã được chỉnh về 10 chưa
SELECT @newScore AS AdjustedScore;

-- Kiểm tra kết quả thực tế trong View
SELECT * FROM ViewITEnrollmentDB WHERE StudentID = 'SV0001';
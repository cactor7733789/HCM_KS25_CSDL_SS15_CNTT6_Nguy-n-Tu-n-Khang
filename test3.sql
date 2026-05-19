CREATE DATABASE IF NOT EXISTS StudentManagement;
USE StudentManagement;

DROP TABLE IF EXISTS grade_log;
DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS students;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0.00
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT,
    CONSTRAINT chk_credits CHECK (credits > 0)
);

CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    CONSTRAINT chk_score CHECK (score BETWEEN 0 AND 10)
);

CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

INSERT INTO students (student_id, full_name, total_debt) VALUES
('SV01', 'Le Hoang Nam', 3500000.00),
('SV03', 'Tran Quoc Anh', 0.00),
('SV04', 'Vu Phuong Thao', 1500000.00);

INSERT INTO subjects (subject_id, subject_name, credits) VALUES
('SUB01', 'Database Systems', 3),
('SUB02', 'Java Programming', 4),
('SUB03', 'Web Development', 3);

INSERT INTO grades (student_id, subject_id, score) VALUES
('SV01', 'SUB01', 3.50),
('SV01', 'SUB02', 7.50),
('SV04', 'SUB01', 5.00);

DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END //

DELIMITER ;

INSERT INTO grades (student_id, subject_id, score)
VALUES ('SV03', 'SUB01', -2);

INSERT INTO grades (student_id, subject_id, score)
VALUES ('SV03', 'SUB02', 15);

SELECT * FROM grades
WHERE student_id = 'SV03';

START TRANSACTION;

INSERT INTO students (student_id, full_name, total_debt)
VALUES ('SV02', 'Ha Bich Ngoc', 0.00);

UPDATE students
SET total_debt = 5000000.00
WHERE student_id = 'SV02';

COMMIT;

SELECT *
FROM students
WHERE student_id = 'SV02';

DELIMITER //

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score <> NEW.score THEN
        INSERT INTO grade_log (
            student_id,
            old_score,
            new_score,
            change_date
        )
        VALUES (
            OLD.student_id,
            OLD.score,
            NEW.score,
            NOW()
        );
    END IF;
END //

DELIMITER ;

UPDATE grades
SET score = 3.80
WHERE student_id = 'SV01'
  AND subject_id = 'SUB01';

SELECT *
FROM grade_log;

DELIMITER //

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    START TRANSACTION;

    UPDATE students
    SET total_debt = total_debt - 2000000.00
    WHERE student_id = 'SV01';

    IF (
        SELECT total_debt
        FROM students
        WHERE student_id = 'SV01'
    ) < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //

DELIMITER ;

SELECT *
FROM students
WHERE student_id = 'SV01';

CALL sp_pay_tuition();

SELECT *
FROM students
WHERE student_id = 'SV01';

DELIMITER //

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc sua diem cua sinh vien da qua mon';
    END IF;
END //

DELIMITER ;

UPDATE grades
SET score = 3.90
WHERE student_id = 'SV01'
  AND subject_id = 'SUB01';

UPDATE grades
SET score = 8.00
WHERE student_id = 'SV01'
  AND subject_id = 'SUB02';

SELECT *
FROM grades;

SELECT *
FROM grade_log;
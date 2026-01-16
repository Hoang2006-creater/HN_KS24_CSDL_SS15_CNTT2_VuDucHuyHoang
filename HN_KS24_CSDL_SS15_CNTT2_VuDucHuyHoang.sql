/*
 * DATABASE SETUP - SESSION 15 EXAM
 * Database: StudentManagement
 */

DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- =============================================
-- 1. TABLE STRUCTURE
-- =============================================

-- Table: Students
CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

-- Table: Subjects
CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

-- Table: Grades
CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

-- Table: GradeLog
CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 2. SEED DATA
-- =============================================

-- Insert Students
INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5), -- Passed
('SV03', 'SB02', 3.0); -- Failed

-- Phần A
-- Câu 1:
delimiter $$
create trigger tg_CheckScore
before insert on Grades
for each row
	begin
		if score < 0 then
        set new.score =0;
        elseif score >10 then 
        set new.score =10;
        end if;
    end $$
    
    delimiter ;
 -- Câu 2:
start transaction; 
insert into Students(StudentID ,FullName ) values
	('SV02','Ha Bich Ngoc');
    
    update Students 
    set TotalDebt=5000000
    where studentID = 'SV02';
    commit;

-- Phần B:
-- Câu 3:
delimiter $$
create trigger tg_LogGradeUpdate
after update on Grades
for each row
	begin 
    if new.Score<>old.Score then
	insert into GradeLog(StudentID,OldScore,NewScore,ChangeDate) values
		(old.StudentID,old.Score,new.Score,NOW());
				end if;
    end $$


-- Câu 4:
	create procedure sp_PayTuition ()
    begin 
    DECLARE v_newDebt DECIMAL(10,2);
	start transaction;
    
    update Students 
    set totalDebt = totalDebt-2000000
    where studentID = 'SV01';
    
	SELECT TotalDebt INTO v_newDebt
    FROM Students
    WHERE StudentID = 'SV01';
    
     IF v_newDebt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
    
        end $$
    delimiter ;
    
    -- Phần C
    delimiter $$
    create trigger tg_PreventPassUpdate
    before update on Grades
    for each row
		begin 
			if old.score <= 4.0 then 
			signal sqlstate '45000'
            set message_text ='Khong duoc phep sua diem';
            end if;
        end $$
        
-- Câu 6: 
CREATE PROCEDURE sp_DeleteStudentGrade(
    IN p_StudentID CHAR(5),
    IN p_SubjectID CHAR(5)
)
BEGIN
    DECLARE v_oldScore DECIMAL(4,2);

    START TRANSACTION;

 
    SELECT Score INTO v_oldScore
    FROM Grades
    WHERE StudentID = p_StudentID AND SubjectID = p_SubjectID;

 
    INSERT INTO GradeLog(StudentID, OldScore, NewScore, ChangeDate)
    VALUES (p_StudentID, v_oldScore, NULL, NOW());


    DELETE FROM Grades
    WHERE StudentID = p_StudentID AND SubjectID = p_SubjectID;

    IF ROW_COUNT() = 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END$$

DELIMITER ;
    



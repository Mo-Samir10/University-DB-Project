--Member 1
CREATE DATABASE UniversityDB;
GO

USE UniversityDB;
GO
-- Create table for departments
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL
);

-- Create table for students
-- Each student is linked to a department through DepartmentID
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    Name NVARCHAR(100),
    Email NVARCHAR(100),
    DepartmentID INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- Create Table for instructors
CREATE TABLE Instructors (
    InstructorID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    DepartmentID INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- Create Table for courses
CREATE TABLE Courses (
    CourseID INT PRIMARY KEY,
    Title NVARCHAR(100),
    Credits INT,
    DepartmentID INT,
    InstructorID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID),
    FOREIGN KEY (InstructorID) REFERENCES Instructors(InstructorID)
);

-- Create Table for course enrollments
CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT,
    CourseID INT,
    EnrollmentDate DATE,
    Grade CHAR(2),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
);


-- Insert sample data into Departments table
INSERT INTO Departments (DepartmentID, Name)
VALUES 
    (1, 'Computer Science'),
    (2, 'Business Administration'),
    (3, 'Engineering'),
    (4, 'Cyber Security'),
    (5, 'AI');



-- Insert sample data into Students table
INSERT INTO Students (StudentID, Name, Email, DepartmentID)
VALUES 
    (1001, 'Ahmed Ali', 'ahmed.ali@example.com', 1),
    (1002, 'Sara Mahmoud', 'sara.m@example.com', 2),
    (1003, 'Omar Khaled', 'omar.k@example.com', 4),
    (1004, 'Laila Samir', 'laila.s@example.com', 3),
	(1005, 'Amr Zaki', 'Amr.s@example.com', 1),
	(1006, 'Mohamed attia', 'Mohamed.s@example.com', 5),
	(1007, 'Menna Nagy', 'Menna.s@example.com', 3),
	(1008, 'Salma Saad', 'Salma.s@example.com', 4),
	(1009, 'Ali Ahmed', 'Ali.s@example.com', 2),
	(10010, 'Maya Ahmed', 'Maya.s@example.com', 5);


-- Insert sample data into Instructors table
	INSERT INTO Instructors VALUES 
(1, 'Dr. Mona Said', 'mona@univ.edu', 1),
(2, 'Dr. Hossam Ali', 'hossam@univ.edu', 2),
(3, 'Dr. Rania Omar', 'rania@univ.edu', 3);


-- Insert sample data into Courses table
INSERT INTO Courses VALUES 
(101, 'Database Systems', 3, 1, 1),
(102, 'Marketing Principles', 2, 2, 2),
(103, 'Thermodynamics', 3, 3, 3),
(104, 'Programming', 4, 4, 1),
(105, 'Calculus', 5, 5, 3);


-- Insert sample data into Enrollments table
INSERT INTO Enrollments VALUES 
(1, 1001, 101, '2025-03-01', 'A'),
(2, 1002, 102, '2025-03-02', 'B'),
(3, 1003, 101, '2025-03-03', 'A'),
(4, 1004, 101, '2025-03-04', 'C'),
(5, 1005, 103, '2025-03-05', 'B'),
(6, 1006, 105, '2025-03-06', 'A'),
(7, 1007, 101, '2025-03-07', 'A'),
(8, 1008, 104, '2025-03-08', 'B'),
(9, 1009, 102, '2025-03-09', 'B'),
(10, 10010, 103, '2025-03-10', 'A');


-- Select all students with their department names using JOIN
SELECT 
    S.StudentID,
    S.Name AS StudentName,
    S.Email,
    D.Name AS DepartmentName
FROM 
    Students S
    INNER JOIN Departments D ON S.DepartmentID = D.DepartmentID;

-- Create a view to show student name, email, and department
GO
CREATE VIEW StudentInfoView AS
SELECT 
    S.StudentID,
    S.Name AS StudentName,
    S.Email,
    D.Name AS DepartmentName
FROM 
    Students S
    INNER JOIN Departments D ON S.DepartmentID = D.DepartmentID;
	GO
	SELECT * FROM StudentInfoView;


-- Create a view showing how many courses each instructor teaches
GO
CREATE VIEW InstructorLoadView AS
SELECT 
    I.InstructorID,
    I.Name AS InstructorName,
    COUNT(C.CourseID) AS CourseCount
FROM Instructors I
LEFT JOIN Courses C ON I.InstructorID = C.InstructorID
GROUP BY I.InstructorID, I.Name;
GO
SELECT * FROM InstructorLoadView;


-- List of students with course title, instructor name, and department
SELECT 
    S.StudentID,
    S.Name AS StudentName,
    C.Title AS CourseTitle,
    I.Name AS InstructorName,
    D.Name AS DepartmentName,
    E.EnrollmentDate,
    E.Grade
FROM Enrollments E
JOIN Students S ON E.StudentID = S.StudentID
JOIN Courses C ON E.CourseID = C.CourseID
JOIN Instructors I ON C.InstructorID = I.InstructorID
JOIN Departments D ON S.DepartmentID = D.DepartmentID;

-- Departments with more than 1 student
SELECT 
    D.Name AS DepartmentName,
    COUNT(S.StudentID) AS StudentCount
FROM Students S
JOIN Departments D ON S.DepartmentID = D.DepartmentID
GROUP BY D.Name
HAVING COUNT(S.StudentID) > 1;


-- Students with the highest grade in "Database Systems"
SELECT 
    S.Name, E.Grade
FROM Enrollments E
JOIN Students S ON E.StudentID = S.StudentID
WHERE E.CourseID = 101
AND E.Grade = (
    SELECT MIN(Grade)
    FROM Enrollments
    WHERE CourseID = 101
);

-- Students with the highest grade in "Programming"
SELECT 
    S.Name, E.Grade
FROM Enrollments E
JOIN Students S ON E.StudentID = S.StudentID
WHERE E.CourseID = 104
AND E.Grade = (
    SELECT MIN(Grade)
    FROM Enrollments
    WHERE CourseID = 104
);





--MEMBER 2
--scalar-valued function to return course name by ID:
GO
CREATE FUNCTION dbo.GetCourseTitleByID (@CourseID INT)
RETURNS NVARCHAR(100)
AS
BEGIN
    DECLARE @CourseTitle NVARCHAR(100);

-- Query to get the course title by course ID
SELECT @CourseTitle = Title
FROM Courses
WHERE CourseID = @CourseID;
RETURN @CourseTitle;
END;
GO

--USAGE:
DECLARE @CourseName NVARCHAR(100);
DECLARE @CourseID INT;
SET @CourseID = 102;
SET @CourseName = dbo.GetCourseTitleByID(@CourseID);
-- Print the result
PRINT 'The course title for CourseID ' + CAST(@CourseID AS VARCHAR) + ' is: ' + @CourseName;
GO


--Stored Procedure to apply discounts on enrollments
GO
CREATE PROCEDURE dbo.ApplyGradeChange
@StudentID INT,
@CourseID INT,
@NewGrade CHAR(2),
@ResultMessage NVARCHAR(200) OUTPUT
AS
BEGIN
BEGIN TRY
IF EXISTS (
SELECT 1 FROM Enrollments
WHERE StudentID = @StudentID AND CourseID = @CourseID)
BEGIN
UPDATE Enrollments
SET Grade = @NewGrade
WHERE StudentID = @StudentID AND CourseID = @CourseID
SET @ResultMessage = 'Grade updated successfully.'
 END
ELSE
 BEGIN
SET @ResultMessage = 'Enrollment not found.'
END
END TRY
BEGIN CATCH
SET @ResultMessage = 'Error occurred: ' + ERROR_MESSAGE()
END CATCH
END;
 
--Usage
DECLARE @msg NVARCHAR(200)
EXEC dbo.ApplyGradeChange @StudentID = 1001, @CourseID = 101, @NewGrade = 'B', @ResultMessage = @msg OUTPUT
PRINT @msg


--AFTER UPDATE trigger to log student name changes
CREATE TABLE StudentNameChanges (
    ChangeID INT IDENTITY PRIMARY KEY,
    StudentID INT,
    OldName NVARCHAR(100),
    NewName NVARCHAR(100),
    ChangeDate DATETIME DEFAULT GETDATE()
);

GO
CREATE TRIGGER trg_AfterStudentNameUpdate
ON Students
AFTER UPDATE
AS
BEGIN
    INSERT INTO StudentNameChanges (StudentID, OldName, NewName)
    SELECT
        i.StudentID,
        d.Name AS OldName,
        i.Name AS NewName
    FROM inserted i
    JOIN deleted d ON i.StudentID = d.StudentID
    WHERE i.Name <> d.Name
END;

--test
-- First, check the current name
SELECT * FROM Students WHERE StudentID = 1001;

-- Now update the student's name
UPDATE Students
SET Name = 'Aly'
WHERE StudentID = 1001;

-- Now check the log table
SELECT * FROM StudentNameChanges;



--Instesd OF Trigger to Prevent Deletion of Courses with Enrollments
GO
CREATE TRIGGER PreventCourseDeletion
ON Courses
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN Enrollments e ON d.CourseID = e.CourseID
    )
    BEGIN
        RAISERROR('Cannot delete course with active enrollments!', 16, 1);
        ROLLBACK TRANSACTION;
    END
    ELSE
    BEGIN
        DELETE FROM Courses
        WHERE CourseID IN (SELECT CourseID FROM deleted);
    END
END
GO

--test:
-- This should FAIL as CourseID 101 has enrollments:
DELETE FROM Courses WHERE CourseID = 101;

-- This should be succeed
DELETE FROM Courses WHERE CourseID = 999;




--Member 3
-- Start a transaction
BEGIN TRANSACTION;

-- Insert a new department
INSERT INTO Departments (DepartmentID, Name) VALUES (6, 'Data Science');

-- Create a savepoint after inserting department
SAVE TRANSACTION Savepoint1;

-- Insert a new student linked to the department
INSERT INTO Students (StudentID, Name, Email, DepartmentID) VALUES (1, 'John Doe', 'john.doe@example.com', 1);

-- If needed, rollback to the savepoint (undo student insert, keep department)
-- ROLLBACK TRANSACTION Savepoint1;

-- Commit the transaction to make all changes permanent
COMMIT TRANSACTION;

-- Check inserted data
SELECT * FROM Departments;
SELECT * FROM Students;




-- dirty read
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN TRANSACTION;

-- Transaction 1 updates the grade but does not commit
UPDATE Enrollments
SET Grade = 'B'
WHERE StudentID = 2 AND CourseID = 102;

WAITFOR DELAY '00:00:15';
COMMIT;

-- Transaction 2 reads the uncommitted data
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN TRANSACTION;
SELECT Grade
FROM Enrollments
WHERE StudentID = 1002 AND CourseID = 102;
COMMIT;


--1. Dirty Read (Demonstrate Dirty Read Problem)
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Transaction 1 (T1)
BEGIN TRANSACTION;
UPDATE Courses
SET Credits = 4
WHERE CourseID = 1;
-- Introduce a delay to simulate T1 being uncommitted
WAITFOR DELAY '00:00:05';

-- Transaction 2 (T2) begins and reads the course
BEGIN TRANSACTION;
SELECT * FROM Courses WHERE CourseID = 101;  -- This will wait for T1 to commit

-- Now, T1 commits
COMMIT;

-- T2 can now see the updated value
COMMIT;




--2. Read Committed (No Dirty Reads)
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- Transaction 1 (T1)BEGIN TRANSACTION;
UPDATE Courses
SET Credits = 4
WHERE CourseID = 101;  

-- Transaction 2 (T2) begins and reads the course
BEGIN TRANSACTION;
SELECT * FROM Courses WHERE CourseID = 101;  -- This will wait for T1 to commit

COMMIT;  -- T1 commits, then T2 can proceed
COMMIT;


-- Repeatable Read (prevents non-repeatable reads)
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- Transaction 1 (T1)
BEGIN TRANSACTION;
SELECT * FROM Courses WHERE CourseID = 101;

-- Transaction 2 (T2) tries to update the course while T1 is still running
BEGIN TRANSACTION;
UPDATE Courses
SET Credits = 6
WHERE CourseID = 101;  -- This will be blocked until T1 commits

COMMIT;  -- T1 commits, then T2 can proceed
COMMIT;





-- Serializable (prevents phantom reads)
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- Transaction 1 locks the range of rows and prevents other transactions from modifying them
BEGIN TRANSACTION;
SELECT * FROM Courses WHERE DepartmentID = 1;

-- Transaction 2 (T2) tries to insert a new course in the same department
BEGIN TRANSACTION;
INSERT INTO Courses (CourseID, Title, Credits, DepartmentID, InstructorID)
VALUES (100, 'Advanced SQL', 3, 1, 1);  -- This will be blocked until T1 commits

COMMIT;  -- T1 commits, T2 can insert
COMMIT;



/** SQL Server addresses concurrency issues using:

Locking: Prevents other transactions from accessing data being modified or read, depending on the isolation level.

Row Versioning: Used in the SNAPSHOT isolation level, allows readers to access a consistent
snapshot of data without blocking writers.

Isolation Levels: Control the degree to which the operations in one transaction 
are isolated from those in other transactions.
Higher isolation levels reduce concurrency problems 
(like dirty reads, non-repeatable reads, and phantom reads) 
but may reduce performance due to increased locking.   **/





--Member 4
-- 1. Creating indexes on frequently searched columns
-- These indexes improve the performance of SELECT queries on these columns

CREATE NONCLUSTERED INDEX idx_students_lastname
ON Students (Name);

CREATE NONCLUSTERED INDEX idx_students_email
ON Students (Email);

CREATE NONCLUSTERED INDEX idx_enrollments_courseid
ON Enrollments (CourseID);


-- 2. Creating users and assigning permissions using GRANT and REVOKE

-- Create login and users
CREATE LOGIN admin_user WITH PASSWORD = 'StrongPassword123';
CREATE LOGIN readonly_user WITH PASSWORD = 'ReadOnly123';

CREATE USER admin_user FOR LOGIN admin_user;
CREATE USER readonly_user FOR LOGIN readonly_user;

-- Grant full permissions to admin_user
GRANT SELECT, INSERT, UPDATE, DELETE ON Students TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON Courses TO admin_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON Enrollments TO admin_user;

-- Grant read-only permissions to readonly_user
GRANT SELECT ON Students TO readonly_user;
GRANT SELECT ON Courses TO readonly_user;

-- Revoke DELETE permission just in case
REVOKE DELETE ON Students FROM readonly_user;


-- 3. Using IDENTITY and SEQUENCE to auto-generate primary keys

-- Example using IDENTITY
CREATE TABLE Students_IdentityTest (
    StudentID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100)
);

-- Example using SEQUENCE
CREATE SEQUENCE StudentID_Seq
    START WITH 1
    INCREMENT BY 1;

	SET IDENTITY_INSERT Students_IdentityTest ON;

-- Insert example using SEQUENCE
INSERT INTO Students_IdentityTest (StudentID, FirstName, LastName, Email)
VALUES (NEXT VALUE FOR StudentID_Seq, 'Ahmed', 'Ali', 'ahmed.ali@example.com');


-- 4. Comparing performance with and without indexes
-- Enable statistics to measure IO and execution time
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Step 1: Drop existing indexes to test without indexes
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_students_name' AND object_id = OBJECT_ID('Students'))
    DROP INDEX idx_students_name ON Students;

IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'idx_enrollments_courseid' AND object_id = OBJECT_ID('Enrollments'))
    DROP INDEX idx_enrollments_courseid ON Enrollments;

-- Step 2: Run a SELECT query on Students without an index
PRINT 'Querying Students table (Name) WITHOUT index:';
SELECT * FROM Students WHERE Name = 'Ahmed Ali';

-- Step 3: Run a SELECT query on Enrollments without an index
PRINT 'Querying Enrollments table (CourseID) WITHOUT index:';
SELECT * FROM Enrollments WHERE CourseID = 101;

-- Step 4: Create indexes on frequently searched columns
CREATE NONCLUSTERED INDEX idx_students_name
ON Students (Name);

CREATE NONCLUSTERED INDEX idx_enrollments_courseid
ON Enrollments (CourseID);

-- Step 5: Run the same SELECT queries with indexes
PRINT 'Querying Students table (Name) WITH index:';
SELECT * FROM Students WHERE Name = 'Ahmed Ali';

PRINT 'Querying Enrollments table (CourseID) WITH index:';
SELECT * FROM Enrollments WHERE CourseID = 101;

-- Step 6: Disable statistics
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
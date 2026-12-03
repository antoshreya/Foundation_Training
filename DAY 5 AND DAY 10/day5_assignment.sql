create DATABASE HospitalDB
use HospitalDB
create table Department
(
    DepartmentID VARCHAR(10) PRIMARY KEY,
    DepartmentName VARCHAR(50) NOT NULL UNIQUE
)
create table Patient
(
    PatientID VARCHAR(10) PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
)
create TABLE Doctor
(
    DoctorID VARCHAR(10) PRIMARY KEY,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID VARCHAR(10) NOT NULL,

    CONSTRAINT FK_Doctor_Department
    FOREIGN KEY (DepartmentID)
    REFERENCES Department(DepartmentID)
)
create table Visit
(
    VisitID VARCHAR(10) PRIMARY KEY,
    PatientID VARCHAR(10) NOT NULL,
    DoctorID VARCHAR(10) NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(200),
    Prescription VARCHAR(200),

    Status VARCHAR(20) NOT NULL
        CONSTRAINT DF_Visit_Status DEFAULT ('OPEN'),

    CONSTRAINT FK_Visit_Patient
    FOREIGN KEY (PatientID)
    REFERENCES Patient(PatientID),

    CONSTRAINT FK_Visit_Doctor
    FOREIGN KEY (DoctorID)
    REFERENCES Doctor(DoctorID)
  
)
CREATE TABLE Billing
(
    BillID VARCHAR(10) PRIMARY KEY,
    VisitID VARCHAR(10) NOT NULL UNIQUE,
    BillAmount DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_Billing_Visit
    FOREIGN KEY (VisitID)
    REFERENCES Visit(VisitID),

    CONSTRAINT CHK_Bill_Amount
    CHECK (BillAmount >= 0)
)
INSERT INTO Department
(DepartmentID, DepartmentName)
VALUES
('DEP01', 'Cardiology'),
('DEP02', 'Neurology'),
('DEP03', 'Orthopedics')
INSERT INTO Patient
(PatientID, PatientName, Address)
VALUES
('P01', 'Nila', 'Peelamedu'),
('P02', 'Kavin', 'Dharapuram'),
('P03', 'Meena', 'Coimbatore')
INSERT INTO Doctor
(DoctorID, DoctorName, DepartmentID)
VALUES
('D01', 'Priya', 'DEP01'),
('D02', 'Tara', 'DEP02'),
('D03', 'Ravi', 'DEP03')
INSERT INTO Visit
VALUES
('V01', 'P01', 'D01', '2026-11-10', 'Heart Problem', 'Tablets'),
('V02', 'P01', 'D01', '2026-11-15', 'Chest Pain', 'Medicine'),
('V03', 'P02', 'D02', '2026-11-16', 'Migraine', 'Tablets'),
('V04', 'P03', 'D03', '2026-11-17', 'Joint Pain', 'Pain Relief');
INSERT INTO Billing values

('B01', 'V01', 1200.00),
('B02', 'V02', 500.00),
('B03', 'V03', 800.00),
('B04', 'V04', 1500.00)

SELECT * FROM Department

SELECT * FROM Patient

SELECT * FROM Doctor

SELECT * FROM Visit

SELECT * FROM Billing
-- 3rd question to get the database file
SELECT
    name as  LogicalName,
    physical_name ,
    type_desc 
FROM sys.database_files

--display the database
SELECT name
FROM sys.databases
WHERE database_id <= 6

--Create, rename and drop a user-defined database
create database assigndb
SELECT name
FROM sys.databases

ALTER DATABASE assigndb
MODIFY NAME = dayassigndb
 -- create backup
BACKUP DATABASE HospitalDB
TO DISK = 'C:\SQLBackups\HospitalDB.bak'
WITH INIT, STATS = 10 --to display progress and rewrite the existing file with new

--to know the logical names of the data and log files inside your backup "d" or "l"

RESTORE FILELISTONLY
FROM DISK = 'C:\SQLBackups\HospitalDB.bak'

--Creates the new database	,Reads the backup file,Specifies where the restored files should be stored.Makes the restored database ready for use.Displays restoration progress.
RESTORE DATABASE HospitalDB_Restore
FROM DISK = 'C:\SQLBackups\HospitalDB.bak'
WITH
MOVE 'HospitalDB'
TO 'C:\SQLBackups\HospitalDB_Restore.mdf',

MOVE 'HospitalDB_log'
TO 'C:\SQLBackups\HospitalDB_Restore_log.ldf',

RECOVERY,
STATS = 10


SELECT name
FROM sys.databases

-- QUES 4
select *from Patient
select *from Visit

--INSERT WITH OUTPUT
INSERT INTO Visit
(VisitID, PatientID, DoctorID, VisitDate, Diagnosis, Prescription)
VALUES
('V05', 'P01', 'D01', '2026-11-17', 'Fever', 'Paracetamol')
-- prints only the newly inserted record
INSERT INTO Visit
(VisitID, PatientID, DoctorID, VisitDate, Diagnosis, Prescription)
OUTPUT inserted. *
VALUES
('V07', 'P02', 'D02', '2026-11-16', 'Leg pain', 'Medicine')

-- update with output

UPDATE Visit
SET Diagnosis = 'back pain'
WHERE VisitID = 'V05'

-- upadte with old and new value
UPDATE Visit
SET Diagnosis = 'Viral Fever'
OUTPUT
    deleted.Diagnosis AS OldDiagnosis,
    inserted.Diagnosis AS NewDiagnosis
WHERE VisitID = 'V05'

-- Delete a visit record
DELETE FROM Visit
WHERE VisitID = 'V06'

--Delete with OUTPUT

DELETE FROM Visit
OUTPUT deleted.*
WHERE VisitID = 'V06'



MERGE INTO Visit AS Target

USING
(
    VALUES
    ('V08', 'P03', 'D03', '2026-11-17', 'Headache', 'Tablets')
) AS Source
(
    VisitID,
    PatientID,
    DoctorID,
    VisitDate,
    Diagnosis,
    Prescription
)

ON Target.VisitID = Source.VisitID

WHEN NOT MATCHED BY TARGET THEN
    INSERT
    (
        VisitID,
        PatientID,
        DoctorID,
        VisitDate,
        Diagnosis,
        Prescription
    )
    VALUES
    (
        Source.VisitID,
        Source.PatientID,
        Source.DoctorID,
        Source.VisitDate,
        Source.Diagnosis,
        Source.Prescription
    )

OUTPUT $action AS ActionPerformed, inserted.*

SELECT *
FROM Visit
WHERE VisitID = 'V07'



-- DAY 10

    -- 1) Create an INSTEAD OF INSERT trigger that blocks an admission when the ward's occupied beds equal its capacity and raises a meaningful error; otherwise inserts the rows.


    CREATE TABLE Ward
(
    WardID VARCHAR(10) PRIMARY KEY,
    WardName VARCHAR(50) NOT NULL UNIQUE,
    Capacity INT NOT NULL,

    CONSTRAINT CHK_Ward_Capacity
    CHECK (Capacity > 0)
)
INSERT INTO Ward
(WardID, WardName, Capacity)
VALUES
('W01', 'Cardiology', 2),
('W02', 'Neurology', 2),
('W03', 'Orthopedics', 1)


CREATE TABLE Admission
(
    AdmissionID VARCHAR(10) PRIMARY KEY,
    PatientID VARCHAR(10) NOT NULL,
    WardID VARCHAR(10) NOT NULL,
    AdmissionDate DATE NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT FK_Admission_Patient
    FOREIGN KEY (PatientID)
    REFERENCES Patient(PatientID),

    CONSTRAINT FK_Admission_Ward
    FOREIGN KEY (WardID)
    REFERENCES Ward(WardID)
)
INSERT INTO Admission
(AdmissionID, PatientID, WardID, AdmissionDate)
VALUES
('A01', 'P01', 'W01', '2026-11-20'),
('A02', 'P02', 'W01', '2026-11-21')

SELECT COUNT(*) AS OccupiedBeds
FROM Admission
WHERE WardID = 'W01'

USE HospitalDB;
GO

CREATE OR ALTER TRIGGER trg_CheckWardCapacity
ON Admission
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS I
        INNER JOIN Ward AS W
            ON I.WardID = W.WardID
        WHERE
            (
                SELECT COUNT(*)
                FROM Admission AS A
                WHERE A.WardID = I.WardID
            ) >= W.Capacity
    )
    BEGIN
        THROW 50001, 'Admission rejected: The ward is full.', 1;
    END;

    INSERT INTO Admission
        (AdmissionID, PatientID, WardID, AdmissionDate)
    SELECT
        I.AdmissionID,
        I.PatientID,
        I.WardID,
        I.AdmissionDate
    FROM inserted AS I;
END

INSERT INTO Admission
(AdmissionID, PatientID, WardID, AdmissionDate)
VALUES
('A03', 'P03', 'W01', '2026-11-23')

INSERT INTO Admission
(AdmissionID, PatientID, WardID, AdmissionDate)
VALUES
('A03', 'P03', 'W02', '2026-11-23')

SELECT *
FROM Admission
WHERE WardID = 'W02'

-- 2) Create an AFTER trigger to record INSERT, UPDATE and DELETE operations into AdmissionAudit


CREATE TABLE AdmissionAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    AdmissionID VARCHAR(10) NOT NULL,
    ActionType VARCHAR(10) NOT NULL,
    ActionDate DATETIME NOT NULL DEFAULT GETDATE(),
    OldWardID VARCHAR(10),
    NewWardID VARCHAR(10)
)

UPDATE Admission
SET WardID = 'W02'
WHERE AdmissionID = 'A01'


CREATE OR ALTER TRIGGER trg_AdmissionAudit
ON Admission
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AdmissionAudit
    (
        AdmissionID,
        ActionType,
        OldWardID,
        NewWardID
    )

    -- INSERT records
    SELECT
        I.AdmissionID,
        'INSERT',
        NULL,
        I.WardID
    FROM inserted I
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM deleted D
        WHERE D.AdmissionID = I.AdmissionID
    )

    UNION ALL

    -- DELETE records
    SELECT
        D.AdmissionID,
        'DELETE',
        D.WardID,
        NULL
    FROM deleted D
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM inserted I
        WHERE I.AdmissionID = D.AdmissionID
    )

    UNION ALL

    -- UPDATE records
    SELECT
        I.AdmissionID,
        'UPDATE',
        D.WardID,
        I.WardID
    FROM inserted I
    INNER JOIN deleted D
        ON I.AdmissionID = D.AdmissionID;

END


SELECT
    W.WardID,
    W.WardName,
    W.Capacity,
    COUNT(A.AdmissionID) AS OccupiedBeds
FROM Ward W
LEFT JOIN Admission A
    ON W.WardID = A.WardID
GROUP BY
    W.WardID,
    W.WardName,
    W.Capacity


INSERT INTO Admission
(AdmissionID, PatientID, WardID, AdmissionDate)
VALUES
('A04', 'P03', 'W03', '2026-11-23')

SELECT *
FROM AdmissionAudit

UPDATE Admission
SET WardID = 'W01'
WHERE AdmissionID = 'A04'

SELECT *
FROM AdmissionAudit
ORDER BY AuditID

DELETE FROM Admission
WHERE AdmissionID = 'A04'

SELECT *
FROM AdmissionAudit
ORDER BY AuditID



-- 3) Test with a multi-row insert in which one row exceeds capacity and discuss the behaviour.

INSERT INTO Admission
(AdmissionID, PatientID, WardID, AdmissionDate)
VALUES
('A05', 'P01', 'W01', '2026-11-23'),
('A06', 'P02', 'W02', '2026-11-23')

THROW 50001, 'Admission rejected: The ward is full.', 1;
INSERT INTO Admission
(AdmissionID, PatientID, WardID, AdmissionDate)
VALUES
('A05', 'P01', 'W01', '2026-11-23'),
('A06', 'P02', 'W02', '2026-11-23')

SELECT *
FROM Admission
WHERE AdmissionID IN ('A05', 'A06')


-- 4) Explain when a constraint or a stored procedure is better than a trigger for the same rule.


/*

Constraint: A constraint is better when the business rule is simple and involves validating individual column values or relationships. 
For example, ensuring that ward capacity is greater than zero using a CHECK constraint.



Stored Procedure: A stored procedure is better when the operation involves multiple steps and requires controlled execution. For example, checking ward capacity before admitting a patient. 
It can also provide a controlled way for applications to perform admissions.



Trigger: A trigger is better when an action must happen automatically whenever a particular database operation occurs. 
For example, recording every INSERT, UPDATE and DELETE operation in the AdmissionAudit table, even when the changes come from different applications.

*/


-- 5) Use sp_executesql with an OUTPUT parameter to return the number of admissions for a dynamically chosen ward table.


DECLARE @SQL NVARCHAR(MAX);
DECLARE @SelectedWardID VARCHAR(10);
DECLARE @AdmissionCount INT;

SET @SelectedWardID = 'W01';

SET @SQL = '
    SELECT @Count = COUNT(*)
    FROM Admission
    WHERE WardID = @WardID;
';

EXEC sp_executesql
    @SQL,
    N'@WardID VARCHAR(10), @Count INT OUTPUT',
    @WardID = @SelectedWardID,
    @Count = @AdmissionCount OUTPUT;

SELECT
    @SelectedWardID AS WardID,
    @AdmissionCount AS TotalAdmissions;

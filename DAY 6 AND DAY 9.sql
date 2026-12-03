

CREATE DATABASE TelecomDB

USE TelecomDB


CREATE TABLE Plans
(
    PlanID INT PRIMARY KEY,
    PlanName VARCHAR(50) NOT NULL,
    MonthlyPrice DECIMAL(10,2) NOT NULL,
    DataLimitGB DECIMAL(10,2) NOT NULL,
    CallLimitMinutes INT NOT NULL
)

INSERT INTO Plans VALUES
(1, 'Basic', 199, 2, 100),
(2, 'Smart', 299, 5, 300),
(3, 'Premium', 499, 10, 500)

CREATE TABLE Subscribers
(
    SubscriberID INT PRIMARY KEY,
    SubscriberName VARCHAR(50),
    PhoneNumber VARCHAR(15),
    Circle VARCHAR(30),
    PlanID INT,
    JoinDate DATE,
    FOREIGN KEY (PlanID) REFERENCES Plans(PlanID)
)
INSERT INTO Subscribers VALUES
(101, 'Arun Kumar', '9876543210', 'Chennai', 1, '2026-01-10'),
(102, 'Priya', '9876543211', 'Coimbatore', 2, '2026-02-15'),
(103, 'Rahul', '9876543212', 'Chennai', 3, '2026-03-20'),
(104, 'Arun Kumer', '9876543213', 'Madurai', 1, '2026-04-10'),
(105, 'Divya', '9876543214', 'Coimbatore', 2, '2026-05-05')
SELECT * FROM Subscribers

CREATE TABLE Call_Records
(
    CallRecordID INT PRIMARY KEY,
    SubscriberID INT,
    CallDate DATE,
    CallDurationSeconds INT,
    DataUsedMB DECIMAL(10,2),
    FOREIGN KEY (SubscriberID) REFERENCES Subscribers(SubscriberID)
)
INSERT INTO Call_Records VALUES
(1, 101, '2026-10-05', 12500, 500),
(2, 101, '2026-10-10', 1800, 700),
(3, 102, '2026-10-05', 2400, 2000),
(4, 103, '2026-10-08', 3600, 6000),
(5, 104, '2026-10-12', 600, 300),
(6, 105, '2026-10-15', 1800, 4000)

CREATE TABLE Invoices
(
    InvoiceID INT PRIMARY KEY,
    SubscriberID INT,
    PlanID INT,
    InvoiceDate DATE,
    DueDate DATE,
    InvoiceAmount DECIMAL(10,2),
    PaymentDate DATE,
    FOREIGN KEY (SubscriberID) REFERENCES Subscribers(SubscriberID),
    FOREIGN KEY (PlanID) REFERENCES Plans(PlanID)
)

INSERT INTO Invoices VALUES
(1, 101, 1, '2026-10-01', '2026-10-10', 199, '2026-10-08'),
(2, 102, 2, '2026-10-01', '2026-10-10', 299, NULL),
(3, 103, 3, '2026-10-01', '2026-10-10', 499, '2026-10-12'),
(4, 104, 1, '2026-10-01', '2026-10-10', 199, NULL),
(5, 105, 2, '2026-10-01', '2026-10-10', 299, '2026-10-09')

CREATE TABLE Raw_Call_Text
(
    RawID INT PRIMARY KEY,
    SubscriberID INT,
    RawText VARCHAR(200),
    FOREIGN KEY (SubscriberID) REFERENCES Subscribers(SubscriberID)
)

INSERT INTO Raw_Call_Text VALUES
(1, 101, 'Call from 0422 to 044'),
(2, 102, 'Call from 080 to 022'),
(3, 103, 'Call from 044 to 0422')

-- 1 a)Find total call minutes per plan
SELECT
    p.PlanName,
    SUM(c.CallDurationSeconds) / 60.0 AS TotalCallMinutes
FROM Plans p
JOIN Subscribers s
ON p.PlanID = s.PlanID
JOIN Call_Records c
ON s.SubscriberID = c.SubscriberID
GROUP BY p.PlanName
-- diaplay plan name and duration

-- 1b)Find subscribers exceeding their data limit
UPDATE Call_Records
SET DataUsedMB = 12000
WHERE CallRecordID = 4

SELECT
    s.SubscriberName,
    p.PlanName,
    p.DataLimitGB,
    SUM(c.DataUsedMB) AS TotalDataUsedMB
FROM Subscribers s
JOIN Plans p
ON s.PlanID = p.PlanID
JOIN Call_Records c
ON s.SubscriberID = c.SubscriberID
GROUP BY
    s.SubscriberID,
    s.SubscriberName,
    p.PlanName,
    p.DataLimitGB
HAVING SUM(c.DataUsedMB) > p.DataLimitGB * 1024

-- 1c)Find month-wise revenue
SELECT
    YEAR(InvoiceDate) AS RevenueYear,
    MONTH(InvoiceDate) AS RevenueMonth,
    SUM(InvoiceAmount) AS TotalRevenue
FROM Invoices
GROUP BY
    YEAR(InvoiceDate),
    MONTH(InvoiceDate)
ORDER BY
    RevenueYear,
    RevenueMonth

    -- 1d)Find invoices overdue by more than 15 days
SELECT
    i.InvoiceID,
    s.SubscriberName,
    i.InvoiceAmount,
    i.DueDate,
    DATEDIFF(DAY, i.DueDate, GETDATE()) AS OverdueDays
FROM Invoices i
JOIN Subscribers s
ON i.SubscriberID = s.SubscriberID
WHERE
    i.PaymentDate IS NULL
    AND DATEDIFF(DAY, i.DueDate, GETDATE()) > 15

 -- 1e) Find subscribers with no usage

INSERT INTO Subscribers VALUES
(106, 'Kavin', '9876543215', 'Chennai', 1, '2026-06-10')

SELECT
    s.SubscriberID,
    s.SubscriberName
FROM Subscribers s
LEFT JOIN Call_Records c
ON s.SubscriberID = c.SubscriberID
WHERE c.SubscriberID IS NULL

-- 1 f)Find plan popularity

SELECT
    p.PlanName,
    COUNT(s.SubscriberID) AS TotalSubscribers
FROM Plans p
LEFT JOIN Subscribers s
ON p.PlanID = s.PlanID
GROUP BY p.PlanName
ORDER BY TotalSubscribers DESC

-- 1 g) Find the top 10 data consumers

SELECT TOP 10
    s.SubscriberID,
    s.SubscriberName,
    SUM(c.DataUsedMB) AS TotalDataUsedMB
FROM Subscribers s
JOIN Call_Records c
ON s.SubscriberID = c.SubscriberID
GROUP BY
    s.SubscriberID,
    s.SubscriberName
ORDER BY TotalDataUsedMB DESC

-- 2) Use REGEXP_SUBSTR and REGEXP_COUNT to extract and count area codes from raw call-detail text

SELECT
    RawText,
    REGEXP_SUBSTR(RawText, '\b[0-9]{3,4}\b') AS AreaCode
FROM Raw_Call_Text

SELECT
    RawText,
    REGEXP_COUNT(RawText, '\b[0-9]{3,4}\b') AS AreaCodeCount
FROM Raw_Call_Text

-- 3) Use fuzzy string matching to find likely duplicate subscriber names and explain the threshold chosen

ALTER DATABASE SCOPED CONFIGURATION
SET PREVIEW_FEATURES = ON

SELECT
    s1.SubscriberName AS Name1,
    s2.SubscriberName AS Name2,
    EDIT_DISTANCE_SIMILARITY(
        s1.SubscriberName,
        s2.SubscriberName
    ) AS SimilarityScore
FROM Subscribers s1
JOIN Subscribers s2
ON s1.SubscriberID < s2.SubscriberID
WHERE EDIT_DISTANCE_SIMILARITY(
    s1.SubscriberName,
    s2.SubscriberName
) >= 90

-- 4 )Demonstrate the effect of NULL on SUM and AVG and correct with ISNULL / COALESCE.
CREATE TABLE BillData
(
    InvoiceID INT,
    Amount DECIMAL
)

INSERT INTO BillData VALUES
(1, 100),
(2, 200),
(3, NULL)


SELECT * FROM BillData

-- 1. SUM and AVG without replacing NULL
SELECT
    SUM(Amount) AS TotalAmount,
    AVG(Amount) AS AverageAmount
FROM BillData

-- 2. Replace NULL with 0 using ISNULL()
SELECT
    SUM(ISNULL(Amount, 0)) AS TotalAmount,
    AVG(ISNULL(Amount, 0)) AS AverageAmount
FROM BillData

-- 3. Replace NULL with 0 using COALESCE()
SELECT
    SUM(COALESCE(Amount, 0)) AS TotalAmount,
    AVG(COALESCE(Amount, 0)) AS AverageAmount
FROM BillData


-- 5)Create a query combining a join with GROUP BY and an aggregate to show revenue per plan and circle.

SELECT
    p.PlanName,
    s.Circle,
    SUM(i.InvoiceAmount) AS TotalRevenue
FROM Invoices i
JOIN Subscribers s
ON i.SubscriberID = s.SubscriberID
JOIN Plans p
ON i.PlanID = p.PlanID
GROUP BY
    p.PlanName,
    s.Circle
ORDER BY
    p.PlanName,
    s.Circle



    -- day 9 

    -- 1)  Create vw_PrepaidSubscribers and vw_RechargeSummary; use a view to hide postpaid users and sensitive columns.


    SELECT * FROM Subscribers
    ALTER TABLE Subscribers
ADD SubscriptionType VARCHAR(20)

UPDATE Subscribers
SET SubscriptionType =
    CASE
        WHEN SubscriberID IN (101, 103, 105)
        THEN 'Prepaid'
        ELSE 'Postpaid'
    END


    CREATE VIEW vw_PrepaidSubscribers
AS
SELECT
    SubscriberID,
    SubscriberName,
    Circle,
    PlanID,
    JoinDate
FROM Subscribers
WHERE SubscriptionType = 'Prepaid'

SELECT * FROM vw_PrepaidSubscribers

CREATE TABLE RechargeHistory
(
    RechargeID INT PRIMARY KEY,
    SubscriberID INT,
    RechargeAmount DECIMAL(10,2),
    RechargeDate DATE,

    FOREIGN KEY (SubscriberID)
        REFERENCES Subscribers(SubscriberID)
)

INSERT INTO RechargeHistory VALUES
(1, 101, 100, '2026-10-01'),
(2, 101, 200, '2026-10-05'),
(3, 102, 150, '2026-10-10'),
(4, 101, 50, '2026-10-15'),
(5, 103, 300, '2026-10-20')


CREATE VIEW vw_RechargeSummary
AS
SELECT
    SubscriberID,
    COUNT(RechargeID) AS TotalRecharges,
    SUM(RechargeAmount) AS TotalRechargeAmount
FROM RechargeHistory
GROUP BY SubscriberID

SELECT * FROM vw_RechargeSummary


-- 2) Write usp_Recharge with validation of amount and plan, transactional update of the balance and an insert into the recharge history; return the new balance as an OUTPUT parameter and a status in the return value.

ALTER TABLE Subscribers
ADD Balance DECIMAL(10,2) DEFAULT 0

UPDATE Subscribers
SET Balance = 50
WHERE SubscriberID = 101


BEGIN
    CREATE TABLE RechargeHistory
    (
        RechargeID INT IDENTITY(1,1) PRIMARY KEY,
        SubscriberID INT,
        PlanID INT,
        RechargeAmount DECIMAL(10,2),
        RechargeDate DATETIME2 DEFAULT SYSDATETIME(),

        FOREIGN KEY (SubscriberID)
            REFERENCES Subscribers(SubscriberID),

        FOREIGN KEY (PlanID)
            REFERENCES Plans(PlanID)
    )
END


--  Create Stored Procedure
CREATE OR ALTER PROCEDURE usp_Recharge
    @SubscriberID INT,
    @PlanID INT,
    @RechargeAmount DECIMAL(10,2),
    @NewBalance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON

    SET @NewBalance = NULL;

    -- Validate recharge amount
    IF @RechargeAmount <= 0
        RETURN 1

    -- Validate PlanID
    IF NOT EXISTS
    (
        SELECT 1
        FROM Plans
        WHERE PlanID = @PlanID
    )
        RETURN 2

    -- Validate SubscriberID
    IF NOT EXISTS
    (
        SELECT 1
        FROM Subscribers
        WHERE SubscriberID = @SubscriberID
    )
        RETURN 3

    BEGIN TRY

        BEGIN TRANSACTION

        -- Update subscriber balance
        UPDATE Subscribers
        SET Balance = Balance + @RechargeAmount
        WHERE SubscriberID = @SubscriberID;

        -- Get updated balance
        SELECT @NewBalance = Balance
        FROM Subscribers
        WHERE SubscriberID = @SubscriberID

        -- Insert recharge details into history
        INSERT INTO RechargeHistory
        (
            SubscriberID,
            PlanID,
            RechargeAmount
        )
        VALUES
        (
            @SubscriberID,
            @PlanID,
            @RechargeAmount
        )

        -- Commit transaction
        COMMIT TRANSACTION

        RETURN 0

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @NewBalance = NULL;

        RETURN 4;

    END CATCH
END


--  Execute Stored Procedure
DECLARE @Balance DECIMAL(10,2);
DECLARE @Status INT

EXEC @Status = usp_Recharge
    @SubscriberID = 101,
    @PlanID = 1,
    @RechargeAmount = 200,
    @NewBalance = @Balance OUTPUT

--  display result
SELECT
    @Status AS StatusCode,
    @Balance AS NewBalance;


SELECT *
FROM Subscribers
WHERE SubscriberID = 101  --  Verify updated subscriber balance


--  Verify recharge history
SELECT *
FROM RechargeHistory
WHERE SubscriberID = 101


-- 3)create fn_ValidityDaysLeft (scalar) and a table-valued function returning a subscriber's last five recharges.
CREATE OR ALTER FUNCTION fn_ValidityDaysLeft
(
    @SubscriberID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @DaysLeft INT;

    SELECT @DaysLeft = DATEDIFF(DAY, GETDATE(), DATEADD(DAY, 30, JoinDate))
    FROM Subscribers
    WHERE SubscriberID = @SubscriberID;

    RETURN @DaysLeft;
END

SELECT dbo.fn_ValidityDaysLeft(101) AS DaysLeft

CREATE OR ALTER FUNCTION fn_LastFiveRecharges
(
    @SubscriberID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 5
        RechargeID,
        SubscriberID,
        PlanID,
        RechargeAmount,
        RechargeDate
    FROM RechargeHistory
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargeDate DESC
)


SELECT *
FROM dbo.fn_LastFiveRecharges(101)


-- 4) Use a cursor with @@FETCH_STATUS to insert a notification for every subscriber below 50 units, then do the same with one INSERT ... SELECT and compare the time.


CREATE TABLE Notifications
(
    NotificationID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriberID INT,
    Message VARCHAR(200)
)

SET STATISTICS TIME ON

DECLARE @ID INT

DECLARE Cur CURSOR FOR
SELECT SubscriberID
FROM Subscribers
WHERE Balance < 50

OPEN Cur

FETCH NEXT FROM Cur INTO @ID

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO Notifications (SubscriberID, Message)
    VALUES (@ID, 'Please recharge your balance')

    FETCH NEXT FROM Cur INTO @ID
END

CLOSE Cur
DEALLOCATE Cur

SET STATISTICS TIME OFF


SET STATISTICS TIME ON

INSERT INTO Notifications (SubscriberID, Message)
SELECT SubscriberID, 'Please recharge your balance'
FROM Subscribers
WHERE Balance < 50

SET STATISTICS TIME OFF
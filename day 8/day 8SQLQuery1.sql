CREATE DATABASE RetailDB

USE RetailDB

CREATE TABLE Customers
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100)
)

INSERT INTO Customers
VALUES
(1, 'Arun'),
(2, 'Priya'),
(3, 'Kumar')

CREATE TABLE Categories
(
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50)
)

INSERT INTO Categories
VALUES
(1, 'Mobiles'),
(2, 'Laptops'),
(3, 'Accessories')

CREATE TABLE Products
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    CategoryID INT,
    Stock INT,
    Price DECIMAL(10,2),

    FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
)

INSERT INTO Products
VALUES
(1, 'iPhone', 1, 10, 50000),
(2, 'Samsung', 1, 5, 40000),
(3, 'Laptop', 2, 3, 70000),
(4, 'Headphones', 3, 15, 2000),
(5, 'Keyboard', 3, 8, 1500)


CREATE TABLE Orders
(
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATETIME2 DEFAULT SYSDATETIME(),
    OrderStatus VARCHAR(20) DEFAULT 'Reserved',

    FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CHECK (OrderStatus IN ('Reserved', 'Paid', 'Cancelled'))
)


CREATE TABLE OrderItems
(
    OrderItemID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    UnitPrice DECIMAL(10,2),

    FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
)

SELECT * FROM Customers

SELECT * FROM Categories

SELECT * FROM Products




INSERT INTO Orders (OrderID, CustomerID, OrderStatus)
    VALUES (101, 1, 'Reserved')

    
    INSERT INTO OrderItems
    (OrderItemID, OrderID, ProductID, Quantity, UnitPrice)
    VALUES
    (1011, 101, 1, 2, 50000)

SELECT * FROM Orders

SELECT * FROM OrderItems

    -- 1) Write a transaction that decrements stock, inserts the order and the order lines; prove the rollback when stock is insufficient.
    
BEGIN TRY

    BEGIN TRANSACTION

    -- 1. Check stock
    IF (SELECT Stock FROM Products WHERE ProductID = 1) < 2
    BEGIN
        THROW 50001, 'Insufficient Stock', 1;
    END

    -- 2. Reduce stock
    UPDATE Products
    SET Stock = Stock - 2
    WHERE ProductID = 1

  
    COMMIT TRANSACTION

    PRINT 'Order placed successfully';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_MESSAGE()

END CATCH

SELECT * FROM Products
SELECT * FROM Orders
SELECT * FROM OrderItems

-- for insufficient stock 


BEGIN TRY

    BEGIN TRANSACTION

    -- Check stock
    IF (SELECT Stock FROM Products WHERE ProductID = 1) < 11
    BEGIN
        THROW 50001, 'Insufficient Stock', 1
    END

    -- Reduce stock
    UPDATE Products
    SET Stock = Stock - 11
    WHERE ProductID = 1

    -- Insert order
    INSERT INTO Orders (OrderID, CustomerID, OrderStatus)
    VALUES (102, 2, 'Reserved')

    -- Insert order details
    INSERT INTO OrderItems
    VALUES (112, 102, 1, 11, 50000)

    COMMIT TRANSACTION;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_MESSAGE()

END CATCH


-- ques2 ) Demonstrate a lost update with two sessions and prevent it with an appropriate isolation level or lock hint.


--update the iphone record 

UPDATE Products
SET Stock = 10
WHERE ProductID = 1


BEGIN TRANSACTION

DECLARE @Stock1 INT -- to give temp 10 value to both session

SELECT @Stock1 = Stock
FROM Products
WHERE ProductID = 1

WAITFOR DELAY '00:00:10'

UPDATE Products
SET Stock = @Stock1 - 2
WHERE ProductID = 1

COMMIT TRANSACTION

SELECT * FROM Products
WHERE ProductID = 1

-- avoid it using SERIALIZABLE

UPDATE Products
SET Stock = 10
WHERE ProductID = 1

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE

BEGIN TRANSACTION

WAITFOR DELAY '00:00:10'

UPDATE Products
SET Stock = Stock - 2
WHERE ProductID = 1

COMMIT TRANSACTION

SELECT * FROM Products
WHERE ProductID = 1



-- 3) Create indexes for the order-by-customer and stock-by-category reports; use the execution plan to confirm that the indexes are used.

CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON Orders(CustomerID)

CREATE NONCLUSTERED INDEX IX_Products_CategoryID -- covering index
ON Products(CategoryID)
INCLUDE (ProductName, Stock) -- needs these three columns without going to original data

SELECT *
FROM Orders
WHERE CustomerID = 1

SELECT
    CategoryID,
    ProductName,
    Stock
FROM Products
WHERE CategoryID = 1

-- 4) Explain PRIMARY KEY and UNIQUE index behaviour and the cost of over-indexing with a 'too many indexes' experiment on writes.


/*PRIMARY KEY and UNIQUE constraints help maintain data integrity by preventing duplicate values.
Indexes improve data retrieval speed, but creating too many indexes increases storage usage and slows down INSERT,
UPDATE and DELETE operations. Therefore, indexes should be created only when required to maintain good database performance.*/

--5) Compare the output of the same query under SNAPSHOT and READ COMMITTED when a long-running update is open.
ALTER DATABASE RetailDB
SET ALLOW_SNAPSHOT_ISOLATION ON

UPDATE Products
SET Stock = 10
WHERE ProductID = 1

BEGIN TRANSACTION;

UPDATE Products
SET Stock = Stock + 5
WHERE ProductID = 1

WAITFOR DELAY '00:00:15'

SELECT Stock
FROM Products
WHERE ProductID = 1


COMMIT TRANSACTION

-- read comitted 

BEGIN TRANSACTION;

UPDATE Products
SET Stock = Stock + 5
WHERE ProductID = 1

WAITFOR DELAY '00:00:15'

SELECT Stock
FROM Products
WHERE ProductID = 1

COMMIT TRANSACTION












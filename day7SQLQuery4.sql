
CREATE DATABASE RetailReturnsDB


USE RetailReturnsDB
CREATE TABLE Categories
(
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(100),
    ParentCategoryID INT,

    FOREIGN KEY (ParentCategoryID)
    REFERENCES Categories(CategoryID)
)


INSERT INTO Categories
(CategoryID, CategoryName, ParentCategoryID)
VALUES
(1, 'Electronics', NULL),
(2, 'Mobiles', 1),
(3, 'Smartphones', 2),
(4, 'Clothing', NULL),
(5, 'Mens Wear', 4),
(6, 'Footwear', NULL),
(7, 'Sports Shoes', 6)

SELECT * FROM Categories

CREATE TABLE Products
(
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    CategoryID INT,
    Price DECIMAL(10,2),

    FOREIGN KEY (CategoryID)
    REFERENCES Categories(CategoryID)
)

INSERT INTO Products
(ProductID, ProductName, CategoryID, Price)
VALUES
(101, 'Samsung Phone', 3, 20000),
(102, 'iPhone', 3, 60000),
(103, 'Redmi Phone', 3, 15000),
(104, 'T-Shirt', 5, 500),
(105, 'Jeans', 5, 1200),
(106, 'Nike Shoes', 7, 3000),
(107, 'Adidas Shoes', 7, 4000),
(108, 'Laptop', 1, 50000)


SELECT * FROM Products

CREATE TABLE Customers
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Email VARCHAR(100)
)


INSERT INTO Customers
(CustomerID, CustomerName, Email)
VALUES
(1, 'Arun', 'arun@gmail.com'),
(2, 'Priya', 'priya@gmail.com'),
(3, 'Rahul', 'rahul@gmail.com'),
(4, 'Divya', 'divya@gmail.com'),
(5, 'Karthik', 'karthik@gmail.com'),
(6, 'Sneha', 'sneha@gmail.com'),
(7, 'Vijay', 'vijay@gmail.com'),
(8, 'Anu', 'anu@gmail.com')

SELECT * FROM Customers
CREATE TABLE Stores
(
    StoreID INT PRIMARY KEY,
    StoreName VARCHAR(100),
    City VARCHAR(100)
)

INSERT INTO Stores
(StoreID, StoreName, City)
VALUES
(1, 'Chennai Central', 'Chennai'),
(2, 'Coimbatore Branch', 'Coimbatore'),
(3, 'Bangalore Branch', 'Bangalore'),
(4, 'Madurai Branch', 'Madurai')
SELECT * FROM Stores


CREATE TABLE Employees
(
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100),
    ManagerID INT,

    FOREIGN KEY (ManagerID)
    REFERENCES Employees(EmployeeID)
)

INSERT INTO Employees
(EmployeeID, EmployeeName, ManagerID)
VALUES
(101, 'Kumar', NULL),
(102, 'Divya', 101),
(103, 'Santhosh', 101),
(104, 'Priya', 102),
(105, 'Arun', 102),
(106, 'Meena', 103)

SELECT * FROM Employees


CREATE TABLE Sales
(
    SaleID INT PRIMARY KEY,
    ProductID INT,
    CustomerID INT,
    StoreID INT,
    EmployeeID INT,
    SaleDate DATE,
    Quantity INT,
    UnitPrice DECIMAL(10,2),

    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
)


INSERT INTO Sales
(SaleID, ProductID, CustomerID, StoreID, EmployeeID, SaleDate, Quantity, UnitPrice)
VALUES
(1, 101, 1, 1, 102, '2026-01-05', 1, 20000),
(2, 101, 2, 2, 103, '2026-01-10', 1, 20000),
(3, 102, 3, 1, 104, '2026-02-05', 1, 60000),
(4, 103, 4, 3, 105, '2026-02-12', 1, 15000),
(5, 104, 5, 2, 106, '2026-03-05', 1, 500),
(6, 108, 6, 3, 102, '2026-03-10', 1, 50000)

SELECT * FROM Sales

CREATE TABLE Returns
(
    ReturnID INT PRIMARY KEY,
    SaleID INT,
    ReturnDate DATE,
    ReturnReason VARCHAR(200),
    Quantity INT,

    FOREIGN KEY (SaleID) REFERENCES Sales(SaleID)
)

INSERT INTO Returns
(ReturnID, SaleID, ReturnDate, ReturnReason, Quantity)
VALUES
(1, 1, '2026-01-15', 'Damaged product', 1),
(2, 2, '2026-01-20', 'Wrong product', 1),
(3, 3, '2026-02-15', 'Not satisfied', 1),
(4, 5, '2026-03-15', 'Size issue', 1)


SELECT * FROM Returns


CREATE TABLE Refunds
(
    RefundID INT PRIMARY KEY,
    ReturnID INT,
    RefundAmount DECIMAL(10,2),
    RefundDate DATE,

   FOREIGN KEY (ReturnID) REFERENCES Returns(ReturnID)
)


INSERT INTO Refunds
(RefundID, ReturnID, RefundAmount, RefundDate)
VALUES
(1, 1, 20000, '2026-01-18'),
(2, 2, 20000, '2026-01-25'),
(3, 3, 60000, '2026-02-20')


SELECT * FROM Refunds

-- 1) Find products with a return rate above 10%

SELECT
    P.ProductID,
    P.ProductName,
    SUM(S.Quantity) AS TotalSold,
    SUM(R.Quantity) AS TotalReturned,
    CAST(
        SUM(R.Quantity) * 100.0 / SUM(S.Quantity)
        AS DECIMAL(10,2)
    ) AS ReturnRate
FROM Products P
JOIN Sales S
    ON P.ProductID = S.ProductID
JOIN Returns R
    ON S.SaleID = R.SaleID
GROUP BY P.ProductID, P.ProductName
HAVING SUM(R.Quantity) * 100.0 / SUM(S.Quantity) > 10


-- 1 b) Find customers who returned products but did not receive a refund

SELECT
    C.CustomerID,
    C.CustomerName,
    R.ReturnID,
    RF.RefundID
FROM Customers C
JOIN Sales S
    ON C.CustomerID = S.CustomerID
JOIN Returns R
    ON S.SaleID = R.SaleID
LEFT JOIN Refunds RF
    ON R.ReturnID = RF.ReturnID
WHERE RF.RefundID IS NULL

-- 1c) Find the store with the highest refund value.

SELECT TOP 1
    ST.StoreID,
    ST.StoreName,
    SUM(RF.RefundAmount) AS TotalRefund
FROM Stores ST
JOIN Sales S
    ON ST.StoreID = S.StoreID
JOIN Returns R
    ON S.SaleID = R.SaleID
JOIN Refunds RF
    ON R.ReturnID = RF.ReturnID
GROUP BY ST.StoreID, ST.StoreName
ORDER BY TotalRefund DESC

--1 d) Display employees and their managers

SELECT
    E.EmployeeName AS Employee,
    M.EmployeeName AS Manager
FROM Employees E
LEFT JOIN Employees M
    ON E.ManagerID = M.EmployeeID

    -- 2) Demonstrate the NULL pitfall with NOT IN and fix it with NOT EXISTS
    SELECT *
FROM Customers
WHERE CustomerID NOT IN
(
    SELECT CustomerID
    FROM Sales
)

SELECT *
FROM Customers
WHERE CustomerID NOT IN
(
    SELECT CustomerID
    FROM Sales

    UNION ALL

    SELECT NULL
)
SELECT *
FROM Customers C
WHERE NOT EXISTS
(
    SELECT 1
    FROM Sales S
    WHERE S.CustomerID = C.CustomerID
)

-- 3)Rank products by return count within each category using ROW_NUMBER and return the top three per category.

WITH ProductReturns AS
(
-- -- First calculate product return counts
    SELECT
        C.CategoryName,
        P.ProductName,
        COUNT(R.ReturnID) AS ReturnCount
    FROM Products P
    JOIN Categories C
        ON P.CategoryID = C.CategoryID
    LEFT JOIN Sales S
        ON P.ProductID = S.ProductID
    LEFT JOIN Returns R
        ON S.SaleID = R.SaleID
    GROUP BY C.CategoryName, P.ProductName
),
RankedProducts AS
(
    SELECT
        CategoryName,
        ProductName,
        ReturnCount,
        ROW_NUMBER() OVER
        (
            PARTITION BY CategoryName
            ORDER BY ReturnCount DESC
        ) AS ProductRank
    FROM ProductReturns
)
SELECT *
FROM RankedProducts
WHERE ProductRank <= 3

WITH MonthlyRefunds AS
(
    SELECT
        MONTH(RefundDate) AS RefundMonth,
        SUM(RefundAmount) AS TotalRefund
    FROM Refunds
    GROUP BY MONTH(RefundDate)
)

--4 )Produce a month-on-month change in refunds with LAG and group totals using GROUPING SETS.

WITH MonthlyRefunds AS
(
    SELECT
        MONTH(RefundDate) AS RefundMonth,
        SUM(RefundAmount) AS TotalRefund
    FROM Refunds
    GROUP BY MONTH(RefundDate)
)
-- temporarly store MonthlyRefunds
SELECT
    RefundMonth,
    TotalRefund,
    LAG(TotalRefund) OVER (ORDER BY RefundMonth) AS PreviousMonth,  
    -- calculates the previous month
    TotalRefund - LAG(TotalRefund) OVER (ORDER BY RefundMonth) AS MonthlyChange
FROM MonthlyRefunds

-- grouping sets
SELECT
    MONTH(RefundDate) AS RefundMonth,
    SUM(RefundAmount) AS TotalRefund
FROM Refunds
GROUP BY GROUPING SETS
(
    (MONTH(RefundDate)),
    ()
)

-- 5)Write a recursive CTE for the product-category tree that shows the full category path of each product

WITH CategoryHierarchy AS
(
    -- Anchor member: Get root categories
    SELECT
        CategoryID,
        CategoryName,
        ParentCategoryID,
        CAST(CategoryName AS VARCHAR(500)) AS CategoryPath,
        0 AS Level
    FROM Categories
    WHERE ParentCategoryID IS NULL

    UNION ALL

    -- Recursive member: Get the next level
    SELECT
        C.CategoryID,
        C.CategoryName,
        C.ParentCategoryID,
        CAST(CH.CategoryPath + ' > ' + C.CategoryName AS VARCHAR(500)),
        CH.Level + 1
    FROM Categories C
    JOIN CategoryHierarchy CH
        ON C.ParentCategoryID = CH.CategoryID
)

SELECT
    P.ProductName,
    CH.CategoryPath,
    CH.Level
FROM Products P
JOIN CategoryHierarchy CH
    ON P.CategoryID = CH.CategoryID




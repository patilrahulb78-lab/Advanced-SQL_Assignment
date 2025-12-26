CREATE DATABASE Adavanced_SQL;
use  Adavanced_SQL;

CREATE TABLE Products(
	ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100), 
    Catagory VARCHAR (50),
    Price DECIMAL(10,2)
);
INSERT INTO Products VALUES
	(1,'Keyboard','Electronics',1200),
	(2,'Mouse', 'Electronics', 800),
	(3,'Chair', 'Furniture', 2500),
	(4,'Desk', 'Furniture', 5500);
CREATE TABLE Sales(
	SaleID 	INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
INSERT INTO Sales VALUES
	(1,1,4,'2024-01-05'),
    (2,2,10,'2024-01-06'),
    (3,3,2,'2024-01-10'),
    (4,4,1,'2024-01-11');
    
-- Q6. Write a CTE to calculate the total revenue for each product
-- (Revenues = Price × Quantity), and return only products where  revenue > 3000
WITH ProductRevenue AS (
        SELECT 
        p.ProductName,
        (p.Price * s.Quantity) AS TotalRevenue
		FROM Products p
		JOIN Sales s ON p.ProductID = s.ProductID
)
SELECT 
    ProductName, 
    TotalRevenue
	FROM ProductRevenue
	WHERE TotalRevenue > 3000;

-- Q7. Create a view named vw_CategorySummary that shows: Category, TotalProducts, AveragePrice.
CREATE VIEW vw_CategorySummary AS
SELECT 
    Catagory AS Category,
    COUNT(ProductID) AS TotalProducts,
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Catagory;
SELECT * FROM vw_CategorySummary;
-- Q8. Create an updatable view containing ProductID, ProductName, and Price.
-- Then update the price of ProductID = 1 using the view.
	CREATE OR REPLACE VIEW vw_ProductPrices AS
	SELECT 
    ProductID, 
    ProductName, 
    Price
	FROM Products;    
	UPDATE vw_ProductPrices
	SET Price = 1500
	WHERE ProductID = 1;
	SELECT * FROM Products WHERE ProductID = 1;
-- Q9. Create a stored procedure that accepts a category name and returns all products belonging to that 
-- category.
	DELIMITER //
CREATE PROCEDURE GetProductsByCategory(IN category_name VARCHAR(50))
	BEGIN
    SELECT 
        ProductID, 
        ProductName, 
        Price
		FROM Products
		WHERE Catagory = category_name;
	END //
	DELIMITER ;
	CALL GetProductsByCategory('Electronics');
	CALL GetProductsByCategory('Furniture');
-- Q10. Create an AFTER DELETE trigger on the  table ProductArchive timestamp.Products
-- table that archives deleted product rows into a new . 
-- The archive should store ProductID, ProductName, Category, Price, and DeletedAt timestamp

CREATE TABLE ProductArchive (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    DeletedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DELIMITER //

CREATE TRIGGER AfterProductDelete
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO ProductArchive (ProductID, ProductName, Category, Price)
    VALUES (OLD.ProductID, OLD.ProductName, OLD.Catagory, OLD.Price);
END //

DELIMITER ;

DELETE FROM Products WHERE ProductID = 1;

SELECT * FROM ProductArchive;

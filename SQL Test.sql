--Q1. List top 5 customers by total order amount.
--Retrieve the top 5 customers who have spent the most across all sales orders. 
--Show CustomerID, CustomerName, and TotalSpent.

SELECT top 5 c.Name CustomerName, SUM(so.TotalAmount) TotalSpent  FROM Customer c
INNER JOIN SalesOrder SO ON SO.CustomerID=c.CustomerID
GROUP BY c.CustomerID,c.Name
ORDER BY SUM(so.TotalAmount) desc


--Q2. Find the number of products supplied by each supplier.
--Display SupplierID, SupplierName, and ProductCount. 
--Only include suppliers that have more than 10 products.

SELECT s.SupplierID,s.Name SupplierName,
count(DISTINCT pod.ProductID) ProductCount 
FROM Supplier S
INNER JOIN PurchaseOrder po on po.SupplierID=s.SupplierID
INNER JOIN PurchaseOrderDetail pod on pod.OrderID=po.OrderID
GROUP BY s.SupplierID,s.Name 
having count(distinct  pod.ProductID)>10

---ADDED DISTINCT TO COUNT ONLY DISTINCT PRODUCT REASON 
---SAME SUPPLIER MAY SUPPLY SAME PRODUCT MULTIPLE TIMES SO I
---THOUGHT TO COUNT ONLY DISTINCT PRODUCT


--Q3. Identify products that have been ordered but never returned.
--Show ProductID, ProductName, and total order quantity.

SELECT po.ProductID,po.Name ProductName,
SUM(sod.Quantity) TotalOrderQuantity
FROM Product PO 
INNER JOIN SalesOrderDetail SOD ON SOD.ProductID=Po.ProductID
WHERE NOT EXISTS(
SELECT 1 from ReturnDetail rd where rd.ProductID=po.ProductID
)
GROUP BY  po.ProductID,po.Name 


--Q4. For each category, find the most expensive product.
--Display CategoryID, CategoryName, ProductName, 
--and Price. Use a subquery to get the max price per category.

SELECT
c.CategoryID,
c.name CategoryName,
p.name ProductName,
p.Price FROM Category c
INNER JOIN Product p ON c.CategoryID = p.CategoryID
WHERE p.Price IN (SELECT MAX(Price) FROM Product 
WHERE CategoryID = c.CategoryID GROUP BY CategoryID)

--Q5. List all sales orders with customer name, product name, category, and supplier.
--For each sales order, display:
--OrderID, CustomerName, ProductName, CategoryName, SupplierName, and Quantity.

SELECT  P.ProductID,so.OrderID,c.Name CustomerName,p.Name ProductName,
ct.Name CategoryName,S.Name SupplierName, sod.Quantity FROM SalesOrder SO 
INNER JOIN Customer C ON SO.CustomerID=C.CustomerID
INNER JOIN SalesOrderDetail SOD ON SOD.OrderID=so.OrderID
INNER JOIN Product P on P.ProductID=sod.ProductID
INNER JOIN Category CT ON CT.CategoryID=p.CategoryID
INNER JOIN PurchaseOrderDetail POD ON POD.ProductID=p.ProductID
INNER JOIN PurchaseOrder PO ON PO.OrderID=pod.OrderID
INNER JOIN Supplier S ON S.SupplierID=po.SupplierID

--NEED MORE CLARITY ABOUT SUPPLIER, FROM WHICH PROCESS SUPPLIER SHOULD PICK
--WHAT IS THE BUSINESS REQUIRMENT. RIGHT NOW PICKING IT FROM PURCHASE ORDER BUT 
--DUE TO SAME PRODUCT SUPPLIED BY MULTIPLE SUPPLIER IT'S INCREASING ROWS.


--Q6. Find all shipments with details of warehouse, manager, and products shipped.
--Display:
--ShipmentID, WarehouseName, ManagerName, ProductName, QuantityShipped,
--and TrackingNumber.

SELECT s.ShipmentID,l.Name WareHouseName,e.Name ManagerName,p.Name ProductName,
sd.Quantity QuantityShipped,s.TrackingNumber FROM Shipment S
INNER JOIN ShipmentDetail SD ON S.ShipmentID=sd.ShipmentID
INNER JOIN Warehouse W ON W.WarehouseID=s.WarehouseID
INNER JOIN Location L ON L.LocationID=w.LocationID
INNER JOIN Product P ON P.ProductID=sd.ProductID
INNER JOIN Employee E ON E.EmployeeID=w.ManagerID

--Q7. Find the top 3 highest-value orders per customer
--using RANK(). Display CustomerID, CustomerName, OrderID, and TotalAmount.

SELECT ab.CustomerID,ab.CustomerName,ab.OrderID,ab.TotalAmount FROM (
SELECT RANK () OVER ( PARTITION BY c.customerID ORDER BY so.TotalAmount DESC) rank_no  ,c.CustomerID,c.Name CustomerName,so.OrderID,
so.TotalAmount
FROM Customer C 
INNER JOIN SalesOrder SO ON SO.CustomerID=c.CustomerID
) ab where ab.rank_no <=3


--Q8. For each product, show its sales history with the previous and next sales 
--quantities (based on order date). Display ProductID, ProductName, OrderID, 
--OrderDate, Quantity, PrevQuantity, and NextQuantity.

SELECT p.ProductID,p.Name ProductName,so.OrderID,
so.OrderDate,sod.Quantity,
LAG(sod.Quantity) OVER (PARTITION BY p.productID ORDER BY orderdate) PrevQuantity,
LEAD(sod.Quantity)OVER (PARTITION BY p.productID ORDER BY orderdate) NextQuantity
FROM SalesOrder SO
INNER JOIN  SalesOrderDetail SOD ON SO.OrderID=sod.OrderID
INNER JOIN Product P ON P.ProductID=sod.ProductID
order by  P.ProductID

--Q9. Create a view named vw_CustomerOrderSummary that shows for each customer:
--CustomerID, CustomerName, TotalOrders, TotalAmountSpent, and LastOrderDate.

CREATE VIEW vw_CustomerOrderSummary
AS
SELECT c.CustomerID,c.Name CustomerName,
COUNT(so.OrderID) TotalOrder,
SUM(so.TotalAmount) TotalAmountSpent,
MAX(so.OrderDate) LastOrderDate
FROM Customer C
INNER JOIN SalesOrder SO ON SO.CustomerID=C.CustomerID
GROUP BY c.CustomerID,c.Name

SELECT *FROM vw_CustomerOrderSummary


--Q10. Write a stored procedure sp_GetSupplierSales that takes a SupplierID as
--input and returns the total sales amount for all products supplied by that 
--supplier.

CREATE PROC sp_GetSupplierSales
@SupplierID INT 
AS
BEGIN

SELECT sum(TotalAmount)TotalSalesAmount FROM SalesOrderDetail so
where exists(
SELECT 1 FROM PurchaseOrderDetail pod
INNER JOIN PurchaseOrder po on po.OrderID=pod.OrderID
where pod.ProductID=so.ProductID
and po.SupplierID=@SupplierID
)

END

exec sp_GetSupplierSales 2
-- 1) Row count should match order items (112,650)
SELECT COUNT(*) FROM FactSales;

-- 2) No broken keys (all should return 0)
SELECT COUNT(*) FROM FactSales WHERE DateKey NOT IN (SELECT DateKey FROM DimDate);

-- 3) Total revenue check: staging vs warehouse should match
SELECT SUM(TRY_CAST(price AS DECIMAL(10,2))) AS StagingRevenue
FROM ECommerce_Staging.dbo.Staging_OrderItems;
SELECT SUM(Price) AS WarehouseRevenue FROM FactSales;

-- 4) First business question: top 5 categories by revenue
SELECT TOP 5 p.ProductCategory, SUM(f.TotalAmount) AS Revenue
FROM FactSales f
JOIN DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.ProductCategory
ORDER BY Revenue DESC;
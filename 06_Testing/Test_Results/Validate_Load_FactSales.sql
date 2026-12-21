USE ECommerce_DW;

-- 1) Row count (expect 112,650)
SELECT COUNT(*) AS FactRows FROM FactSales;

-- 2) Revenue must match staging
SELECT SUM(TRY_CAST(price AS DECIMAL(10,2))) AS StagingRevenue
FROM ECommerce_Staging.dbo.Staging_OrderItems;
SELECT SUM(Price) AS WarehouseRevenue FROM FactSales;

-- 3) No orphan keys (all should be 0)
SELECT COUNT(*) FROM FactSales WHERE CustomerKey NOT IN (SELECT CustomerKey FROM DimCustomer);
SELECT COUNT(*) FROM FactSales WHERE ProductKey  NOT IN (SELECT ProductKey  FROM DimProduct);
SELECT COUNT(*) FROM FactSales WHERE SellerKey   NOT IN (SELECT SellerKey   FROM DimSeller);

-- 4) First business insight
SELECT TOP 5 p.ProductCategory, SUM(f.TotalAmount) AS Revenue
FROM FactSales f
JOIN DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.ProductCategory
ORDER BY Revenue DESC;
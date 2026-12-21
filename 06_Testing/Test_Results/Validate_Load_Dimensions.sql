USE ECommerce_DW;
SELECT 'DimDate'      AS TableName, COUNT(*) AS Rows FROM DimDate      UNION ALL
SELECT 'DimGeography',  COUNT(*) FROM DimGeography UNION ALL
SELECT 'DimProduct',    COUNT(*) FROM DimProduct   UNION ALL
SELECT 'DimCustomer',   COUNT(*) FROM DimCustomer  UNION ALL
SELECT 'DimSeller',     COUNT(*) FROM DimSeller    UNION ALL
SELECT 'FactSales',     COUNT(*) FROM FactSales;
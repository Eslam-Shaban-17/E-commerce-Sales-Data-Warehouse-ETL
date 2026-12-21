

--Seed the watermark
USE ETL_Control;

INSERT INTO ETL_Watermark (TableName, LastLoadDate)
SELECT 'FactSales', MAX(OrderPurchaseTimestamp)
FROM ECommerce_DW.dbo.FactSales;

SELECT * FROM ETL_Watermark;   -- should show the newest order date


--Simulate new data arriving:
-- Remove the last orders from the fact table...
DELETE FROM ECommerce_DW.dbo.FactSales
WHERE OrderPurchaseTimestamp > '2018-08-01';

-- ...and move the watermark back to match
UPDATE ETL_Control.dbo.ETL_Watermark
SET LastLoadDate = '2018-08-01'
WHERE TableName = 'FactSales';

SELECT COUNT(*) FROM ECommerce_DW.dbo.FactSales;   -- note this number -> should be #105,401


--Run the incremental package (F5). 
--The arrows should show only the rows after August 2018, not all 112,650.

SELECT COUNT(*) FROM ECommerce_DW.dbo.FactSales;   -- back to 112,650
SELECT * FROM ETL_Control.dbo.ETL_Watermark;       -- moved to the newest date



--TRUNCATE TABLE ECommerce_DW.dbo.FactSales;
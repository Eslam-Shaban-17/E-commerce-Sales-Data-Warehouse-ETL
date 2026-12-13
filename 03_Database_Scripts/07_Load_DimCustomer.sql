--07_Load_DimCustomer.sql 
USE ECommerce_DW;
GO

INSERT INTO DimCustomer (CustomerID, GeographyKey, EffectiveDate, ExpirationDate, IsCurrent)
SELECT
    c.customer_id,
    g.GeographyKey,
    '2016-01-01',
    '9999-12-31',
    1
FROM ECommerce_Staging.dbo.Staging_Customers c
LEFT JOIN DimGeography g ON g.ZipCodePrefix = c.customer_zip_code_prefix;
GO

SELECT COUNT(*) AS CustomerRows FROM DimCustomer;   -- expect 99,441



-- Recreate Dimcustomer table
delete from DimCustomer
drop table DimCustomer 

SELECT
    OBJECT_NAME(parent_object_id) AS ReferencingTable,
    name AS ForeignKeyName
FROM sys.foreign_keys
WHERE referenced_object_id = OBJECT_ID('DimCustomer');

ALTER TABLE FactSales
DROP CONSTRAINT FK_FactSales_Customer;
GO

DROP TABLE DimCustomer;
GO

-- run query that Create Dim Customer again

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_Customer
FOREIGN KEY (CustomerKey)
REFERENCES DimCustomer(CustomerKey);
GO
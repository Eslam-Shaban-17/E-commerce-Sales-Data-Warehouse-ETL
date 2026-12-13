--09_Load_DimSeller.sql 
USE ECommerce_DW;
GO

INSERT INTO DimSeller (SellerID, GeographyKey)
SELECT s.seller_id, g.GeographyKey
FROM ECommerce_Staging.dbo.Staging_Sellers s
LEFT JOIN DimGeography g ON g.ZipCodePrefix = s.seller_zip_code_prefix;
GO

SELECT COUNT(*) AS SellerRows FROM DimSeller;   -- expect 3,095
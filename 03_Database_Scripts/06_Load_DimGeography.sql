--06_Load_DimGeography.sql 
USE ECommerce_DW;
GO

-- 1) One row per zip prefix from the geolocation file
INSERT INTO DimGeography (ZipCodePrefix, City, State, Latitude, Longitude)
SELECT
    geolocation_zip_code_prefix,
    MAX(geolocation_city),
    MAX(geolocation_state),
    CAST(AVG(TRY_CAST(geolocation_lat AS FLOAT)) AS DECIMAL(10,8)),
    CAST(AVG(TRY_CAST(geolocation_lng AS FLOAT)) AS DECIMAL(11,8))
FROM ECommerce_Staging.dbo.Staging_Geolocation
GROUP BY geolocation_zip_code_prefix;

-- 2) Add zip codes used by customers/sellers that are missing from the geolocation file
INSERT INTO DimGeography (ZipCodePrefix, City, State)
SELECT customer_zip_code_prefix, MAX(customer_city), MAX(customer_state)
FROM ECommerce_Staging.dbo.Staging_Customers c
WHERE NOT EXISTS (SELECT 1 FROM DimGeography g WHERE g.ZipCodePrefix = c.customer_zip_code_prefix)
GROUP BY customer_zip_code_prefix;

INSERT INTO DimGeography (ZipCodePrefix, City, State)
SELECT seller_zip_code_prefix, MAX(seller_city), MAX(seller_state)
FROM ECommerce_Staging.dbo.Staging_Sellers s
WHERE NOT EXISTS (SELECT 1 FROM DimGeography g WHERE g.ZipCodePrefix = s.seller_zip_code_prefix)
GROUP BY seller_zip_code_prefix;
GO

SELECT COUNT(*) AS GeoRows FROM DimGeography;   -- roughly 19,000

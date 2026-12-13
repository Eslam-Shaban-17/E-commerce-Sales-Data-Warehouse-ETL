USE ECommerce_Staging;
GO

BULK INSERT Staging_Customers
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_customers_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_Orders
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_orders_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_OrderItems
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_order_items_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_Products
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_products_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_Sellers
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_sellers_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_Payments
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_order_payments_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_Geolocation
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\olist_geolocation_dataset.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);

BULK INSERT Staging_CategoryTranslation
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\product_category_name_translation.csv'
WITH (
FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
	);
	
GO

//---- validate and troubleshooting the errors

SELECT @@VERSION;

EXEC xp_fileexist
'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\product_category_name_translation.csv';


SELECT
    @@VERSION AS SQLServerVersion,
    SERVERPROPERTY('ProductVersion') AS ProductVersion,
    SERVERPROPERTY('Edition') AS Edition;


USE ECommerce_Staging;
GO

CREATE TABLE dbo.BulkTest
(
    category_name VARCHAR(255),
    category_name_english VARCHAR(255)
);
GO

BULK INSERT dbo.BulkTest
FROM 'E:\Study files\Data Scientist & Analysis\Data Analytics\projects\myprojects\ECommerce_DataWarehouse_ETL_Project\02_Source_Data\Raw_CSV_Files\product_category_name_translation.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO

SELECT TOP 10 * FROM dbo.BulkTest;

delete dbo.BulkTest
drop table BulkTest

EXEC sp_help 'dbo.Staging_Customers';
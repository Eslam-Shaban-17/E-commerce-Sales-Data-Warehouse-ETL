USE ECommerce_Staging;
GO

DROP TABLE IF EXISTS Staging_Customers;
DROP TABLE IF EXISTS Staging_Orders;
DROP TABLE IF EXISTS Staging_OrderItems;
DROP TABLE IF EXISTS Staging_Products;
DROP TABLE IF EXISTS Staging_Sellers;
DROP TABLE IF EXISTS Staging_Payments;
DROP TABLE IF EXISTS Staging_Geolocation;
DROP TABLE IF EXISTS Staging_CategoryTranslation;
GO

CREATE TABLE Staging_Customers (
    customer_id               NVARCHAR(100),
    customer_unique_id        NVARCHAR(100),
    customer_zip_code_prefix  NVARCHAR(20),
    customer_city             NVARCHAR(100),
    customer_state            NVARCHAR(10)
);

CREATE TABLE Staging_Orders (
    order_id                       NVARCHAR(100),
    customer_id                    NVARCHAR(100),
    order_status                   NVARCHAR(30),
    order_purchase_timestamp       NVARCHAR(30),
    order_approved_at              NVARCHAR(30),
    order_delivered_carrier_date   NVARCHAR(30),
    order_delivered_customer_date  NVARCHAR(30),
    order_estimated_delivery_date  NVARCHAR(30)
);

CREATE TABLE Staging_OrderItems (
    order_id             NVARCHAR(100),
    order_item_id        NVARCHAR(10),
    product_id           NVARCHAR(100),
    seller_id            NVARCHAR(100),
    shipping_limit_date  NVARCHAR(30),
    price                NVARCHAR(30),
    freight_value        NVARCHAR(30)
);

CREATE TABLE Staging_Products (
    product_id                   NVARCHAR(100),
    product_category_name        NVARCHAR(100),
    product_name_lenght          NVARCHAR(20),
    product_description_lenght   NVARCHAR(20),
    product_photos_qty           NVARCHAR(20),
    product_weight_g             NVARCHAR(20),
    product_length_cm            NVARCHAR(20),
    product_height_cm            NVARCHAR(20),
    product_width_cm             NVARCHAR(20)
);

CREATE TABLE Staging_Sellers (
    seller_id                NVARCHAR(100),
    seller_zip_code_prefix   NVARCHAR(20),
    seller_city              NVARCHAR(100),
    seller_state             NVARCHAR(10)
);

CREATE TABLE Staging_Payments (
    order_id               NVARCHAR(100),
    payment_sequential     NVARCHAR(10),
    payment_type           NVARCHAR(30),
    payment_installments   NVARCHAR(10),
    payment_value          NVARCHAR(30)
);

CREATE TABLE Staging_Geolocation (
    geolocation_zip_code_prefix  NVARCHAR(20),
    geolocation_lat              NVARCHAR(30),
    geolocation_lng              NVARCHAR(30),
    geolocation_city             NVARCHAR(100),
    geolocation_state            NVARCHAR(10)
);

CREATE TABLE Staging_CategoryTranslation (
    product_category_name          NVARCHAR(100),
    product_category_name_english  NVARCHAR(100)
);
GO


USE ECommerce_Staging;
SELECT 'Customers'  AS TableName, COUNT(*) AS Rows FROM Staging_Customers UNION ALL
SELECT 'Orders',       COUNT(*) FROM Staging_Orders UNION ALL
SELECT 'OrderItems',   COUNT(*) FROM Staging_OrderItems UNION ALL
SELECT 'Products',     COUNT(*) FROM Staging_Products UNION ALL
SELECT 'Sellers',      COUNT(*) FROM Staging_Sellers UNION ALL
SELECT 'Payments',     COUNT(*) FROM Staging_Payments UNION ALL
SELECT 'Geolocation',  COUNT(*) FROM Staging_Geolocation UNION ALL
SELECT 'Translation',  COUNT(*) FROM Staging_CategoryTranslation;
USE ECommerce_Staging;
GO

-- Drop tables if they already exist (so you can re-run safely)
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
    customer_id               VARCHAR(100),
    customer_unique_id        VARCHAR(100),
    customer_zip_code_prefix  VARCHAR(20),
    customer_city             VARCHAR(100),
    customer_state            VARCHAR(10)
);

CREATE TABLE Staging_Orders (
    order_id                       VARCHAR(100),
    customer_id                    VARCHAR(100),
    order_status                   VARCHAR(30),
    order_purchase_timestamp       VARCHAR(30),
    order_approved_at              VARCHAR(30),
    order_delivered_carrier_date   VARCHAR(30),
    order_delivered_customer_date  VARCHAR(30),
    order_estimated_delivery_date  VARCHAR(30)
);

CREATE TABLE Staging_OrderItems (
    order_id             VARCHAR(100),
    order_item_id        VARCHAR(10),
    product_id           VARCHAR(100),
    seller_id            VARCHAR(100),
    shipping_limit_date  VARCHAR(30),
    price                VARCHAR(30),
    freight_value        VARCHAR(30)
);

CREATE TABLE Staging_Products (
    product_id                   VARCHAR(100),
    product_category_name        VARCHAR(100),
    product_name_lenght          VARCHAR(20),   -- (sic) the spelling in the CSV
    product_description_lenght   VARCHAR(20),   -- (sic) the spelling in the CSV
    product_photos_qty           VARCHAR(20),
    product_weight_g             VARCHAR(20),
    product_length_cm            VARCHAR(20),
    product_height_cm            VARCHAR(20),
    product_width_cm             VARCHAR(20)
);

CREATE TABLE Staging_Sellers (
    seller_id                VARCHAR(100),
    seller_zip_code_prefix   VARCHAR(20),
    seller_city              VARCHAR(100),
    seller_state             VARCHAR(10)
);

CREATE TABLE Staging_Payments (
    order_id               VARCHAR(100),
    payment_sequential     VARCHAR(10),
    payment_type           VARCHAR(30),
    payment_installments   VARCHAR(10),
    payment_value          VARCHAR(30)
);

CREATE TABLE Staging_Geolocation (
    geolocation_zip_code_prefix  VARCHAR(20),
    geolocation_lat              VARCHAR(30),
    geolocation_lng              VARCHAR(30),
    geolocation_city             VARCHAR(100),
    geolocation_state            VARCHAR(10)
);

CREATE TABLE Staging_CategoryTranslation (
    product_category_name          VARCHAR(100),
    product_category_name_english  VARCHAR(100)
);
GO

PRINT 'Staging tables created successfully!';
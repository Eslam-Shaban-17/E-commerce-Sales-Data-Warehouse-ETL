-- =============================================
-- STEP 5: CREATE STAR SCHEMA
-- File: 03_Database_Scripts/04_Create_Dimensions.sql
-- =============================================

USE ECommerce_DW;
GO

-- =============================================
-- 1. CREATE DimDate (Date Dimension)
-- =============================================
-- This table has ALL dates from 2016 to 2020
-- We can easily analyze by Year, Quarter, Month, Week

IF OBJECT_ID('DimDate', 'U') IS NOT NULL DROP TABLE DimDate;
GO

CREATE TABLE DimDate (
    -- Primary Key
    DateKey INT PRIMARY KEY,                    -- Format: 20170115 (Jan 15, 2017)

    -- Full Date
    FullDate DATE NOT NULL,                     -- Actual date: 2017-01-15

    -- Year Level
    Year INT NOT NULL,                          -- 2017
    YearName VARCHAR(10) NOT NULL,              -- 'Year 2017'

    -- Quarter Level
    Quarter INT NOT NULL,                       -- 1, 2, 3, or 4
    QuarterName VARCHAR(10) NOT NULL,           -- 'Q1', 'Q2', 'Q3', 'Q4'
    YearQuarter VARCHAR(10) NOT NULL,           -- '2017-Q1'

    -- Month Level
    Month INT NOT NULL,                         -- 1 to 12
    MonthName VARCHAR(20) NOT NULL,             -- 'January', 'February'
    MonthNameShort VARCHAR(3) NOT NULL,         -- 'Jan', 'Feb'
    YearMonth VARCHAR(10) NOT NULL,             -- '2017-01'

    -- Week Level
    WeekOfYear INT NOT NULL,                    -- 1 to 53
    WeekName VARCHAR(20) NOT NULL,              -- 'Week 1', 'Week 2'

    -- Day Level
    Day INT NOT NULL,                           -- 1 to 31
    DayOfWeek INT NOT NULL,                     -- 1=Sunday, 7=Saturday
    DayOfWeekName VARCHAR(20) NOT NULL,         -- 'Monday', 'Tuesday'
    DayOfWeekShort VARCHAR(3) NOT NULL,         -- 'Mon', 'Tue'

    -- Special Flags
    IsWeekend BIT NOT NULL,                     -- 1 if Saturday/Sunday, else 0
    IsHoliday BIT NOT NULL DEFAULT 0,           -- 1 if holiday (you can update later)

    -- Audit Columns
    CreatedDate DATETIME DEFAULT GETDATE()
);
GO

-- Add Index for faster queries
CREATE INDEX IX_DimDate_FullDate ON DimDate(FullDate);
CREATE INDEX IX_DimDate_YearMonth ON DimDate(YearMonth);
GO

PRINT '✓ DimDate table created successfully!';
GO

-- =============================================
-- 2. CREATE DimGeography (Location Dimension)
-- =============================================
-- Stores: Country > State > City > ZipCode (Hierarchy)

IF OBJECT_ID('DimGeography', 'U') IS NOT NULL DROP TABLE DimGeography;
GO

CREATE TABLE DimGeography (
    -- Primary Key
    GeographyKey INT IDENTITY(1,1) PRIMARY KEY,

    -- Location Details
    ZipCodePrefix VARCHAR(10) NOT NULL,         -- First 5 digits of zip
    City VARCHAR(100),                          -- City name
    State VARCHAR(2),                           -- State code (SP, RJ, MG)
    StateName VARCHAR(100),                     -- Full state name
    Country VARCHAR(50) DEFAULT 'Brazil',       -- Always Brazil in this dataset

    -- Geographic Coordinates (for mapping)
    Latitude DECIMAL(10, 8),
    Longitude DECIMAL(11, 8),

    -- Audit Columns
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE()
);
GO

-- Add Index
CREATE INDEX IX_DimGeography_ZipCode ON DimGeography(ZipCodePrefix);
CREATE INDEX IX_DimGeography_State ON DimGeography(State);
GO

PRINT '✓ DimGeography table created successfully!';
GO

-- =============================================
-- 3. CREATE DimCustomer (Customer Dimension with SCD Type 2)
-- =============================================
-- SCD Type 2 = We track HISTORY of customer changes

IF OBJECT_ID('DimCustomer', 'U') IS NOT NULL DROP TABLE DimCustomer;
GO

CREATE TABLE DimCustomer (
    -- Surrogate Key (our internal ID)
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,

    -- Business Key (ID from source system)
    CustomerID VARCHAR(50) NOT NULL,            -- Original customer ID from CSV

    -- Customer Details
    GeographyKey INT,                           -- Foreign Key to DimGeography

    -- SCD Type 2 Columns (for tracking history)
    EffectiveDate DATE NOT NULL,                -- When this record became active
    ExpirationDate DATE NOT NULL,               -- When this record expired (9999-12-31 = current)
    IsCurrent BIT NOT NULL DEFAULT 1,           -- 1 = Current record, 0 = Historical

    -- Audit Columns
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE(),

    -- Foreign Key Constraint
    CONSTRAINT FK_DimCustomer_Geography
        FOREIGN KEY (GeographyKey) REFERENCES DimGeography(GeographyKey)
);
GO

-- Add Indexes
CREATE INDEX IX_DimCustomer_CustomerID ON DimCustomer(CustomerID);
CREATE INDEX IX_DimCustomer_IsCurrent ON DimCustomer(IsCurrent);
GO

PRINT '✓ DimCustomer table created successfully!';
GO

-- =============================================
-- 4. CREATE DimProduct (Product Dimension with SCD Type 2)
-- =============================================

IF OBJECT_ID('DimProduct', 'U') IS NOT NULL DROP TABLE DimProduct;
GO

CREATE TABLE DimProduct (
    -- Surrogate Key
    ProductKey INT IDENTITY(1,1) PRIMARY KEY,

    -- Business Key
    ProductID VARCHAR(50) NOT NULL,             -- Original product ID from CSV

    -- Product Details
    ProductCategory VARCHAR(100),               -- English category name
    ProductCategoryPortuguese VARCHAR(100),     -- Portuguese category name

    -- Product Dimensions (for shipping calculations)
    ProductWeightGrams INT,
    ProductLengthCM INT,
    ProductHeightCM INT,
    ProductWidthCM INT,

    -- Photos
    ProductPhotosQty INT,

    -- SCD Type 2 Columns
    EffectiveDate DATE NOT NULL,
    ExpirationDate DATE NOT NULL,
    IsCurrent BIT NOT NULL DEFAULT 1,

    -- Audit Columns
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE()
);
GO

-- Add Indexes
CREATE INDEX IX_DimProduct_ProductID ON DimProduct(ProductID);
CREATE INDEX IX_DimProduct_Category ON DimProduct(ProductCategory);
CREATE INDEX IX_DimProduct_IsCurrent ON DimProduct(IsCurrent);
GO

PRINT '✓ DimProduct table created successfully!';
GO

-- =============================================
-- 5. CREATE DimSeller (Seller Dimension)
-- =============================================
-- No SCD Type 2 needed (seller info rarely changes)

IF OBJECT_ID('DimSeller', 'U') IS NOT NULL DROP TABLE DimSeller;
GO

CREATE TABLE DimSeller (
    -- Surrogate Key
    SellerKey INT IDENTITY(1,1) PRIMARY KEY,

    -- Business Key
    SellerID VARCHAR(50) NOT NULL,              -- Original seller ID from CSV

    -- Seller Location
    GeographyKey INT,                           -- Foreign Key to DimGeography

    -- Audit Columns
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE(),

    -- Foreign Key Constraint
    CONSTRAINT FK_DimSeller_Geography
        FOREIGN KEY (GeographyKey) REFERENCES DimGeography(GeographyKey)
);
GO

-- Add Index
CREATE INDEX IX_DimSeller_SellerID ON DimSeller(SellerID);
GO

PRINT '✓ DimSeller table created successfully!';
GO

-- =============================================
-- 6. CREATE FactSales (Fact Table)
-- =============================================
-- This is the CENTER of our star schema
-- Stores actual transactions/measurements

IF OBJECT_ID('FactSales', 'U') IS NOT NULL DROP TABLE FactSales;
GO

CREATE TABLE FactSales (
    -- Primary Key
    SalesKey BIGINT IDENTITY(1,1) PRIMARY KEY,

    -- Foreign Keys (connecting to dimensions)
    DateKey INT NOT NULL,                       -- When was the order?
    CustomerKey INT NOT NULL,                   -- Who bought it?
    ProductKey INT NOT NULL,                    -- What was bought?
    SellerKey INT NOT NULL,                     -- Who sold it?

    -- Business Keys (from source)
    OrderID VARCHAR(50) NOT NULL,               -- Original order ID
    OrderItemID INT NOT NULL,                   -- Item number within order

    -- Measurements (Metrics we want to analyze)
    Price DECIMAL(10, 2) NOT NULL,              -- Product price
    FreightValue DECIMAL(10, 2) NOT NULL,       -- Shipping cost
    Quantity INT NOT NULL DEFAULT 1,            -- Usually 1 item per line
    TotalAmount DECIMAL(10, 2) NOT NULL,        -- Price + Freight

    -- Order Status Information
    OrderStatus VARCHAR(20),                    -- delivered, shipped, cancelled

    -- Date/Time Information
    OrderPurchaseTimestamp DATETIME,            -- When order was placed
    OrderApprovedAt DATETIME,                   -- When payment approved
    OrderDeliveredTimestamp DATETIME,           -- When delivered
    OrderEstimatedDelivery DATE,                -- Expected delivery date

    -- Calculated Metrics (derived columns)
    DeliveryDays INT,                           -- Days to deliver
    IsLateDelivery BIT,                         -- 1 if late, 0 if on time

    -- Audit Columns
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE(),

    -- Foreign Key Constraints
    CONSTRAINT FK_FactSales_Date
        FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
    CONSTRAINT FK_FactSales_Customer
        FOREIGN KEY (CustomerKey) REFERENCES DimCustomer(CustomerKey),
    CONSTRAINT FK_FactSales_Product
        FOREIGN KEY (ProductKey) REFERENCES DimProduct(ProductKey),
    CONSTRAINT FK_FactSales_Seller
        FOREIGN KEY (SellerKey) REFERENCES DimSeller(SellerKey)
);
GO

-- Add Indexes for FAST queries
CREATE INDEX IX_FactSales_DateKey ON FactSales(DateKey);
CREATE INDEX IX_FactSales_CustomerKey ON FactSales(CustomerKey);
CREATE INDEX IX_FactSales_ProductKey ON FactSales(ProductKey);
CREATE INDEX IX_FactSales_SellerKey ON FactSales(SellerKey);
CREATE INDEX IX_FactSales_OrderID ON FactSales(OrderID);
GO

PRINT '✓ FactSales table created successfully!';
GO

PRINT '========================================';
PRINT '✓✓✓ ALL TABLES CREATED SUCCESSFULLY! ✓✓✓';
PRINT '========================================';
GO



-- Run this to verify
USE ECommerce_DW;
GO

SELECT 
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
ORDER BY TABLE_NAME;
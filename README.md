# 🛒 E-Commerce Sales Data Warehouse (SSIS + SQL Server + Power BI)

> End-to-end BI project: raw CSV files → staging → star-schema data warehouse → Power BI dashboard, built entirely with free tools.

![Dashboard](07_Presentations/Sales_Dashboard.png)

## 🧠 Business Scenario

An online marketplace keeps its sales data in separate CSV exports. This makes it hard to:

- Combine orders, customers, products and sellers in one place
- Track how product attributes change over time
- Get reliable KPIs (revenue, delivery performance, regional demand)
- Re-run data loads safely without creating duplicates

_The scenario is simulated with the public Olist Brazilian e-commerce dataset._

## 🚀 Solution

- **Staging layer** that lands the raw CSV data unchanged
- **Star-schema warehouse** with one fact table and five dimensions
- **SSIS packages** for the full load, an incremental load and SCD Type 2
- **ETL control database** that logs every run (start, end, status, rows, error)
- **Power BI dashboard** for sales, product, regional and delivery questions

## 🏗️ Architecture

```
CSV files ──► ECommerce_Staging ──► ECommerce_DW (star schema) ──► Power BI
 (8 files)     (raw, NVARCHAR)       1 fact + 5 dimensions
                       ▲
               ETL_Control (run log, watermark)
```

![Star schema](01_Documentation/Screenshots/Star_Schema.png)

## 🌟 Data Model

| Type      | Table          | Notes                                        |
| --------- | -------------- | -------------------------------------------- |
| Fact      | `FactSales`    | One row per order item, **112,650 rows**     |
| Dimension | `DimDate`      | 2016–2020, 1,827 days                        |
| Dimension | `DimProduct`   | 32,951 products, **SCD Type 2** on category  |
| Dimension | `DimCustomer`  | 99,441 customer records, linked to geography |
| Dimension | `DimSeller`    | 3,095 sellers, linked to geography           |
| Dimension | `DimGeography` | One row per zip prefix, 19,177 rows          |

## ⚙️ What Is Implemented

**1. Staging load (`Load_Staging.dtsx`)**
Flat File → OLE DB for 8 CSV files. It truncates and reloads, so it is safe to re-run. Staging columns are `NVARCHAR` to avoid code-page conflicts with the UTF-8 source files.

**2. Initial dimension load (`Load_Dimensions.dtsx`)**
Loads geography, product, customer and seller. Customers and sellers use a **Lookup** to get their `GeographyKey`.

**3. Fact load (`Load_FactSales.dtsx`)**
Four Lookups (date, customer, product, seller) replace business IDs with surrogate keys. A missing key fails the package instead of loading wrong data. Derived metrics: `TotalAmount`, `DeliveryDays`, `IsLateDelivery`.

**4. SCD Type 2 (`Load_DimProduct_SCD2.dtsx`)**
A category change expires the old row (`IsCurrent = 0`, `ExpirationDate` set) and inserts a new current row. Weight and size changes overwrite the existing row (Type 1). Demo script: `06_Testing/Test_Results/SCD Type 2 Demo on DimProduct.sql`.

![SCD Type 2 before and after](01_Documentation/Screenshots/SCD2_Before_After.png)

**5. Incremental load (`Load_FactSales_Incremental.dtsx`)**
A watermark in `ETL_Control` stores the newest loaded order date. Each run first removes rows after the watermark, then loads only newer orders and moves the watermark forward. Re-runs never create duplicates.

**6. Master package and logging (`Master_Package.dtsx`)**
Runs staging → dimensions → facts as a full load. Every run is written to `ETL_Control.ETL_Log`, and an `OnError` handler records failures with the error message.

![Master package](01_Documentation/Screenshots/Master_Package.png)

## ✅ Validation (measured)

| Check                              | Result                                                                                            |
| ---------------------------------- | ------------------------------------------------------------------------------------------------- |
| Fact rows vs source order items    | 112,650 = 112,650                                                                                 |
| Item revenue, staging vs warehouse | 13,591,643.70 = 13,591,643.70                                                                     |
| Orphan product keys in `FactSales` | 0                                                                                                 |
| Customers without a geography      | 0                                                                                                 |
| **Full load** (`Master_Package`)   | **14 seconds**, 112,650 rows, logged as Success                                                   |
| **Incremental load**               | ~1.3 seconds; the first run loaded only rows after the watermark and the second run loaded 0 rows |

The load is fast because the dataset is small and everything runs on one local machine. Test scripts are in `06_Testing/Test_Results/`.

![Validation results](01_Documentation/Screenshots/Validation.png)

| SCD Type 2 package                                         | Incremental load                                                 | ETL run log                                           |
| ---------------------------------------------------------- | ---------------------------------------------------------------- | ----------------------------------------------------- |
| ![](01_Documentation/Screenshots/Load_DimProduct_SCD2.png) | ![](01_Documentation/Screenshots/Load_FactSales_Incremental.png) | ![](01_Documentation/Screenshots/ETL_Log_Success.png) |

## 📊 Business Results

Taken from the warehouse (item price, all order statuses):

**Top 5 product categories by revenue**

| Category              | Revenue      |
| --------------------- | ------------ |
| health_beauty         | 1,258,681.34 |
| watches_gifts         | 1,205,005.68 |
| bed_bath_table        | 1,036,988.68 |
| sports_leisure        | 988,048.97   |
| computers_accessories | 911,954.32   |

**Top 5 states by orders**

| State | Orders | Revenue      |
| ----- | ------ | ------------ |
| SP    | 41,375 | 5,202,955.05 |
| RJ    | 12,762 | 1,824,092.67 |
| MG    | 11,544 | 1,585,308.03 |
| RS    | 5,443  | 752,498.89   |
| PR    | 4,985  | 682,022.90   |

São Paulo alone accounts for about 42% of all orders (41,375 of 98,666).

**Volumes:** 98,666 distinct orders, 96,096 unique customers (99,441 customer-order records), 3,095 sellers, 32,951 products.

### Queries used

```sql
-- Top 5 categories by revenue
SELECT TOP 5 p.ProductCategory, SUM(f.Price) AS Revenue
FROM FactSales f
JOIN DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.ProductCategory
ORDER BY Revenue DESC;

-- Top 5 states by orders
SELECT TOP 5 g.State, COUNT(DISTINCT f.OrderID) AS Orders, SUM(f.Price) AS Revenue
FROM FactSales f
JOIN DimCustomer c  ON c.CustomerKey = f.CustomerKey
JOIN DimGeography g ON g.GeographyKey = c.GeographyKey
GROUP BY g.State
ORDER BY Orders DESC;
```

## 📈 Dashboard

Power BI report on top of the warehouse: revenue and order KPIs, monthly revenue trend, top product categories, orders and delivery time by state, and late-delivery rate.
Files: `07_Presentations/Sales_Dashboard.pdf` and `.png`. The `.pbix` is excluded from Git.

## 🛠️ Technologies

SQL Server 2022 Developer · SSIS (Visual Studio 2022) · SSMS · T-SQL · Power BI Desktop · DAX · Git/GitHub

##

--10_Load_FactSales
USE ECommerce_DW;
GO

INSERT INTO FactSales (DateKey, CustomerKey, ProductKey, SellerKey,
                       OrderID, OrderItemID, Price, FreightValue, Quantity, TotalAmount,
                       OrderStatus, OrderPurchaseTimestamp, OrderApprovedAt,
                       OrderDeliveredTimestamp, OrderEstimatedDelivery,
                       DeliveryDays, IsLateDelivery)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), TRY_CAST(o.order_purchase_timestamp AS DATE), 112)) AS DateKey,
    dc.CustomerKey,
    dp.ProductKey,
    ds.SellerKey,
    oi.order_id,
    TRY_CAST(oi.order_item_id AS INT),
    TRY_CAST(oi.price AS DECIMAL(10,2)),
    TRY_CAST(oi.freight_value AS DECIMAL(10,2)),
    1,
    TRY_CAST(oi.price AS DECIMAL(10,2)) + TRY_CAST(oi.freight_value AS DECIMAL(10,2)),
    o.order_status,
    TRY_CAST(o.order_purchase_timestamp AS DATETIME),
    TRY_CAST(NULLIF(o.order_approved_at, '') AS DATETIME),
    TRY_CAST(NULLIF(o.order_delivered_customer_date, '') AS DATETIME),
    TRY_CAST(NULLIF(o.order_estimated_delivery_date, '') AS DATE),
    DATEDIFF(DAY,
             TRY_CAST(o.order_purchase_timestamp AS DATETIME),
             TRY_CAST(NULLIF(o.order_delivered_customer_date, '') AS DATETIME)),
    CASE
        WHEN NULLIF(o.order_delivered_customer_date, '') IS NULL THEN NULL
        WHEN TRY_CAST(o.order_delivered_customer_date AS DATETIME)
           > TRY_CAST(o.order_estimated_delivery_date AS DATETIME) THEN 1
        ELSE 0
    END
FROM ECommerce_Staging.dbo.Staging_OrderItems oi
JOIN ECommerce_Staging.dbo.Staging_Orders o  ON o.order_id = oi.order_id
JOIN DimCustomer dc ON dc.CustomerID = o.customer_id AND dc.IsCurrent = 1
JOIN DimProduct  dp ON dp.ProductID  = oi.product_id AND dp.IsCurrent = 1
JOIN DimSeller   ds ON ds.SellerID   = oi.seller_id;
GO

SELECT COUNT(*) AS FactRows FROM FactSales;   -- expect 112,650
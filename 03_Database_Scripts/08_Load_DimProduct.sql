--08_Load_DimProduct.sql 
USE ECommerce_DW;
GO


INSERT INTO DimProduct (ProductID, ProductCategory, ProductCategoryPortuguese,
                        ProductWeightGrams, ProductLengthCM, ProductHeightCM, ProductWidthCM,
                        ProductPhotosQty, EffectiveDate, ExpirationDate, IsCurrent)
SELECT
    p.product_id,
    COALESCE(NULLIF(t.product_category_name_english, ''), NULLIF(p.product_category_name, ''), 'unknown'),
    NULLIF(p.product_category_name, ''),
    TRY_CAST(p.product_weight_g AS INT),
    TRY_CAST(p.product_length_cm AS INT),
    TRY_CAST(p.product_height_cm AS INT),
    TRY_CAST(p.product_width_cm AS INT),
    TRY_CAST(p.product_photos_qty AS INT),
    '2016-01-01',
    '9999-12-31',
    1
FROM ECommerce_Staging.dbo.Staging_Products p
LEFT JOIN ECommerce_Staging.dbo.Staging_CategoryTranslation t
       ON t.product_category_name = p.product_category_name;
GO

SELECT COUNT(*) AS ProductRows FROM DimProduct;   -- expect 32,951

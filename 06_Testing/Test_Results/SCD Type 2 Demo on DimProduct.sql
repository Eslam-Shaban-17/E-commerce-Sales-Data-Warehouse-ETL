
--Test 1, Run with no changes
use ECommerce_DW
SELECT COUNT(*) FROM ECommerce_DW.dbo.DimProduct;   -- still 32,951

--Pick a product and write down its current state:
SELECT TOP 1 product_id, product_category_name
FROM ECommerce_Staging.dbo.Staging_Products
WHERE product_category_name = 'perfumaria';

--Test 2, Change a category: Copy the product_id, then change its category in staging:
UPDATE ECommerce_Staging.dbo.Staging_Products
SET product_category_name = 'esporte_lazer'
WHERE product_id = '02ee0862685e90b57cc241b7c9885f95';

--Test 4, See the history
SELECT ProductKey, ProductID, ProductCategory,
       EffectiveDate, ExpirationDate, IsCurrent
FROM ECommerce_DW.dbo.DimProduct
WHERE ProductID = '02ee0862685e90b57cc241b7c9885f95'
ORDER BY ProductKey;

--Expected result: 2 rows, DimProduct now has 32,952 rows.
use ECommerce_DW
SELECT COUNT(*) FROM ECommerce_DW.dbo.DimProduct;   --  32,952

--Test 5, Changing attribute (Type 1)
UPDATE ECommerce_Staging.dbo.Staging_Products
SET product_weight_g = '9999'
WHERE product_id = '02ee0862685e90b57cc241b7c9885f95';

--Run the package again. This time there should be no new row: the weight is overwritten on the current row.
--Being able to explain Type 1 versus Type 2 in an interview is worth a lot.


use ECommerce_DW
select * from FactSales


select *
from FactSales f join DimProduct p
on f.ProductKey = p.ProductKey
where p.ProductID='02ee0862685e90b57cc241b7c9885f95'

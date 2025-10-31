use project ;
CREATE OR REPLACE VIEW sales_kpi_view AS
SELECT 
    TRIM(s.Brand) AS Brand,
    TRIM(s.Description) AS Description,
    TRIM(s.Size) AS Size,
    DATE_FORMAT(STR_TO_DATE(TRIM(s.SalesDate), '%Y-%m-%d'), '%Y-%m') AS Month,

    SUM(
      CAST(
        NULLIF(
          REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesDollars),'$',''),',',''),'USD',''), '(', '-'
          ), ''
        ) AS DECIMAL(12,2)
      )
    ) AS TotalSales,

    SUM(
      CAST(NULLIF(TRIM(REPLACE(s.SalesQuantity, ',', '')), '') AS DECIMAL(12,2))
    ) AS TotalUnitsSold,

    SUM(
      CAST(NULLIF(TRIM(REPLACE(s.SalesQuantity, ',', '')), '') AS DECIMAL(12,2))
      *
      (
        CAST(
          NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesPrice),'$',''),',',''),'USD',''), '(', '-')
          , '') AS DECIMAL(12,2)
        )
        -
        CAST(
          NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(COALESCE(pp.PurchasePrice,'')),'$',''),',',''),'USD',''), '(', '-')
          , '') AS DECIMAL(12,2)
        )
      )
    ) AS TotalProfit,

    ROUND(
      CASE WHEN SUM(
          CAST(
            NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesDollars),'$',''),',',''),'USD',''), '(', '-')
            , '') AS DECIMAL(12,2)
          )
        ) = 0 THEN 0
      ELSE
        ( SUM(
          CAST(NULLIF(TRIM(REPLACE(s.SalesQuantity, ',', '')), '') AS DECIMAL(12,2))
          * (
            CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesPrice),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))
            - CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(COALESCE(pp.PurchasePrice,'')),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))
          )
        ) ) / NULLIF(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesDollars),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))),0)
      END
    , 2) * 100 AS ProfitMarginPercent,

    ROUND(
      SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesDollars),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)))
      / NULLIF(COUNT(*),0)
    ,2) AS AvgOrderValue

FROM sales s
LEFT JOIN purchase_prices pp
  ON LOWER(TRIM(s.Brand)) = LOWER(TRIM(pp.Brand))
  AND LOWER(TRIM(s.Description)) = LOWER(TRIM(pp.Description))
  AND LOWER(TRIM(s.Size)) = LOWER(TRIM(pp.Size))
GROUP BY TRIM(s.Brand), TRIM(s.Description), TRIM(s.Size), DATE_FORMAT(STR_TO_DATE(TRIM(s.SalesDate), '%Y-%m-%d'), '%Y-%m');

CREATE OR REPLACE VIEW purchases_kpi_view AS
SELECT 
    TRIM(p.Brand) AS Brand,
    TRIM(p.Description) AS Description,
    TRIM(p.Size) AS Size,
    DATE_FORMAT(STR_TO_DATE(TRIM(p.ReceivingDate), '%Y-%m-%d'), '%Y-%m') AS Month,

    SUM(
      CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(p.Dollars),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))
    ) AS TotalPurchaseCost,

    SUM(CAST(NULLIF(REPLACE(TRIM(p.Quantity), ',', ''), '') AS DECIMAL(12,2))) AS TotalUnitsPurchased,

    AVG(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(p.PurchasePrice),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))) AS AvgPurchasePrice,

    (SUM(CAST(NULLIF(REPLACE(TRIM(p.Quantity), ',', ''), '') AS DECIMAL(12,2)))
      / NULLIF(COUNT(DISTINCT TRIM(p.PONumber)),0)) AS AvgUnitsPerPO,

    100 AS VendorFulfillmentRate, -- still placeholder if ordered qty not present

    AVG(
      DATEDIFF(
        STR_TO_DATE(TRIM(v.PayDate),'%Y-%m-%d'),
        STR_TO_DATE(TRIM(v.InvoiceDate),'%Y-%m-%d')
      )
    ) AS AvgPaymentDelayDays

FROM purchases p
LEFT JOIN vendor_invoice v
  ON TRIM(p.VendorNumber) = TRIM(v.VendorNumber)
  AND TRIM(p.PONumber) = TRIM(v.PONumber)
GROUP BY TRIM(p.Brand), TRIM(p.Description), TRIM(p.Size), DATE_FORMAT(STR_TO_DATE(TRIM(p.ReceivingDate), '%Y-%m-%d'), '%Y-%m');

CREATE OR REPLACE VIEW inventory_kpi_view AS
SELECT
    TRIM(bi.Brand) AS Brand,
    TRIM(bi.Description) AS Description,
    TRIM(bi.Size) AS Size,
    DATE_FORMAT(STR_TO_DATE(TRIM(bi.startDate), '%Y-%m-%d'), '%Y-%m') AS Month,

    ((COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(bi.Price),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * COALESCE(bi.onHand,0)),0)
      + COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(ei.Price),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * COALESCE(ei.onHand,0)),0)
    ) / 2) AS AvgInventoryValue,

    ( COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesQuantity),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * 
                 CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(pp.PurchasePrice),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))
           ),0)
      / NULLIF( ( (COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(bi.Price),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * COALESCE(bi.onHand,0)),0)
                  + COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(ei.Price),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * COALESCE(ei.onHand,0)),0)
                 ) / 2), 0)
    ) AS InventoryTurnoverRatio,

    (365 / NULLIF(
       ( COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(s.SalesQuantity),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * 
                   CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(pp.PurchasePrice),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2))
               ),0)
         / NULLIF( ( (COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(bi.Price),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * COALESCE(bi.onHand,0)),0)
                     + COALESCE(SUM(CAST(NULLIF(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(ei.Price),'$',''),',',''),'USD',''), '(', '-'), '') AS DECIMAL(12,2)) * COALESCE(ei.onHand,0)),0)
                   ) / 2), 0)
       ), 0)
    ) AS StockHoldingDays

FROM begin_inventory bi
LEFT JOIN end_inventory ei ON TRIM(bi.InventoryId) = TRIM(ei.InventoryId)
LEFT JOIN sales s
  ON LOWER(TRIM(bi.Brand)) = LOWER(TRIM(s.Brand))
  AND LOWER(TRIM(bi.Description)) = LOWER(TRIM(s.Description))
  AND LOWER(TRIM(bi.Size)) = LOWER(TRIM(s.Size))
LEFT JOIN purchase_prices pp
  ON LOWER(TRIM(bi.Brand)) = LOWER(TRIM(pp.Brand))
  AND LOWER(TRIM(bi.Description)) = LOWER(TRIM(pp.Description))
  AND LOWER(TRIM(bi.Size)) = LOWER(TRIM(pp.Size))

GROUP BY TRIM(bi.Brand), TRIM(bi.Description), TRIM(bi.Size), DATE_FORMAT(STR_TO_DATE(TRIM(bi.startDate), '%Y-%m-%d'), '%Y-%m');

select * from purchases_kpi_view limit 10;


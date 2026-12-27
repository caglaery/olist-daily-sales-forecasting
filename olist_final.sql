CREATE OR ALTER VIEW vw_Olist_Master_Data AS
WITH Tek_Yorum AS (
    -- Her siparişin en son yorumu
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC) AS Sira_No
    FROM olist_order_review_last
)
-- Her satır bir siparişteki bir üründür
SELECT
    o.["order_id"],
    c.["customer_unique_id"],
    o.["order_purchase_timestamp"],
    YEAR(o.["order_purchase_timestamp"]) AS order_year,
    MONTH(o.["order_purchase_timestamp"]) AS order_month,
    DAY(o.["order_purchase_timestamp"]) AS order_day,
    DATEDIFF(day, o.["order_purchase_timestamp"], o.["order_delivered_customer_date"]) AS delivery_days,
    r.review_score,
    oi.["price"],
    oi.["freight_value"],
    p.["product_weight_g"],
    (p.["product_length_cm"] * p.["product_height_cm"] * p.["product_width_cm"]) AS product_volume_cm3,
    p.["product_category_name"],
    CASE WHEN c.["customer_state"] = s.["seller_state"] THEN 1 ELSE 0 END AS is_same_state,
    oi.["order_item_id"]
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.["customer_id"] = c.["customer_id"]
JOIN olist_order_items_dataset oi ON o.["order_id"] = oi.["order_id"]
JOIN olist_products_dataset p ON oi.["product_id"] = p.["product_id"]
JOIN olist_sellers_dataset s ON oi.["seller_id"] = s.["seller_id"]
-- Id'lerdeki tırnak ve satır sonu karakterleri temizlenerek eşleştirilir
LEFT JOIN Tek_Yorum r
    ON LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(o.["order_id"], '"', ''), CHAR(13), ''), CHAR(10), ''))) =
       LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(r.order_id, '"', ''), CHAR(13), ''), CHAR(10), '')))
    AND r.Sira_No = 1
WHERE (o.["order_status"] = 'delivered' OR o.["order_status"] = '"delivered"')
  -- Teslim tarihi boş olanlar 1900 yılı gibi okunabiliyor, onları da dışarıda bırakır
  AND o.["order_delivered_customer_date"] >= o.["order_purchase_timestamp"];
GO

SELECT * FROM vw_Olist_Master_Data;

-- Kontrol: en küçük teslimat günü eksi olmamalı
SELECT
    MIN(delivery_days) AS min_gun,
    AVG(CAST(delivery_days AS FLOAT)) AS ort_gun,
    COUNT(*) AS satir,
    COUNT(DISTINCT ["order_id"]) AS siparis
FROM vw_Olist_Master_Data;
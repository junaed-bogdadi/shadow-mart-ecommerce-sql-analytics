





-- ==========================================================
-- SHADOW MART LTD. CAPSTONE PROJECT
-- PostgreSQL Query Pack for all 27 questions
-- ==========================================================
-- Core metric rules:
-- Orders   = COUNT(DISTINCT CustomerOrderCode)
-- Packages = COUNT(DISTINCT OrderPackageCode)
-- GMV      = Quantity * SellingPrice
-- COGS     = Quantity * CostPrice
-- ==========================================================

select * from public."CampaignDate"
select * from public."DimCustomer"
select * from public."DimProduct"
select * from public."DimRider"
select * from public."DimShop"
select * from public."FactOrderDetails"
select * from public."Forecasting2502"
select * from public."OrderForecast"

-- ==========================================================
-- DEPARTMENT 1: COMMERCIAL
-- ==========================================================
-- Q1A. Product Pareto 80/20 Analysis
WITH product_sales AS (
    SELECT
        f."ProductId",
        p."ProductName",
        p."Category",
        SUM(f."Quantity") AS volume,
        SUM(f."Quantity" * p."SellingPrice") AS revenue
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    GROUP BY f."ProductId", p."ProductName", p."Category"
),
ranked AS (
    SELECT
        *,
        SUM(revenue) OVER (ORDER BY revenue DESC, "ProductId") AS cumulative_revenue,
        SUM(volume) OVER (ORDER BY revenue DESC, "ProductId") AS cumulative_volume,
        SUM(revenue) OVER () AS total_revenue
    FROM product_sales
)
SELECT
    *,
    cumulative_revenue / NULLIF(total_revenue, 0) AS cumulative_gmv_share
FROM ranked
ORDER BY revenue DESC;

-- Q1A (seller interpretation of the wording)
WITH seller_sales AS (
    SELECT
        f."ShopId",
        s."ShopName",
        SUM(f."Quantity") AS volume,
        SUM(f."Quantity" * p."SellingPrice") AS revenue
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    LEFT JOIN "DimShop" s ON f."ShopId" = s."ShopId"
    GROUP BY f."ShopId", s."ShopName"
),
ranked AS (
    SELECT *,
        SUM(revenue) OVER (ORDER BY revenue DESC, "ShopId") AS cumulative_revenue,
        SUM(revenue) OVER () AS total_revenue
    FROM seller_sales
)
SELECT *,
       cumulative_revenue / NULLIF(total_revenue, 0) AS cumulative_gmv_share
FROM ranked
ORDER BY revenue DESC;

-- Q1B. Category Summary
SELECT
    p."Category",
    SUM(f."Quantity") AS total_sales_volume,
    SUM(f."Quantity" * p."SellingPrice") AS total_revenue,
    COUNT(DISTINCT f."CustomerOrderCode") AS total_orders
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
GROUP BY p."Category"
ORDER BY total_revenue DESC;


-- Q2. Seller Performance + RTS SLA + Valid Return Ratio
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("ShopId") AS "ShopId",
        MIN("Pending") AS "Pending",
        MIN("RTS") AS "RTS",
        MAX(CASE WHEN "QC_Passed" IS NOT NULL THEN 1 ELSE 0 END) AS valid_return
    FROM "FactOrderDetails"
    GROUP BY "OrderPackageCode"
),
seller_score AS (
    SELECT
        p."ShopId",
        s."ShopName",
        COUNT(*) AS total_packages,
        SUM(CASE
              WHEN EXTRACT(EPOCH FROM (p."RTS" - p."Pending"))/3600.0 > 24
              THEN 1 ELSE 0
            END) AS breached_packages,
        100.0 * SUM(CASE
              WHEN EXTRACT(EPOCH FROM (p."RTS" - p."Pending"))/3600.0 > 24
              THEN 1 ELSE 0
            END) / COUNT(*) AS rts_breach_pct,
        SUM(valid_return) AS valid_return_packages,
        100.0 * SUM(valid_return) / COUNT(*) AS valid_return_pct
    FROM package_level p
    LEFT JOIN "DimShop" s ON p."ShopId" = s."ShopId"
    GROUP BY p."ShopId", s."ShopName"
)
SELECT *,
    CASE
      WHEN (rts_breach_pct > 50 AND breached_packages >= 100)
        OR valid_return_pct > 15
      THEN 'FLAG'
      ELSE 'OK'
    END AS seller_status
FROM seller_score
ORDER BY seller_status DESC, rts_breach_pct DESC, valid_return_pct DESC;

-- Q3. Daily Fulfillment Type Trend
SELECT
    f."OrderDate",
    f."FulfillmentBy",
    COUNT(DISTINCT f."CustomerOrderCode") AS total_orders,
    SUM(f."Quantity") AS total_quantity,
    SUM(f."Quantity" * p."SellingPrice") AS total_gmv,
    COUNT(DISTINCT CASE
        WHEN f."Return_Confirm" IS NOT NULL THEN f."CustomerOrderCode"
    END) AS total_returns
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
GROUP BY f."OrderDate", f."FulfillmentBy"
ORDER BY f."OrderDate", f."FulfillmentBy";


-- Q4A. Retail vs Consignment Profitability
SELECT
    f."FulfillmentBy",
    SUM(f."Quantity") AS units,
    SUM(f."Quantity" * p."SellingPrice") AS gmv,
    SUM(f."Quantity" * p."CostPrice") AS cogs,
    SUM(f."Quantity" * (p."SellingPrice" - p."CostPrice")) AS gross_profit,
    SUM(f."Quantity" * (p."SellingPrice" - p."CostPrice"))
        / NULLIF(SUM(f."Quantity"), 0) AS profit_per_unit,
    100.0 * SUM(f."Quantity" * (p."SellingPrice" - p."CostPrice"))
        / NULLIF(SUM(f."Quantity" * p."SellingPrice"), 0) AS gross_margin_pct
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
WHERE f."FulfillmentBy" IN ('Retail', 'Consignment')
GROUP BY f."FulfillmentBy";


-- Q4B. Merchant Churn Engine
WITH max_date AS (
    SELECT MAX("OrderDate")::date AS d FROM "FactOrderDetails"
),
weekly AS (
    SELECT
        "ShopId",
        DATE_TRUNC('week', "OrderDate")::date AS week_start,
        COUNT(DISTINCT "CustomerOrderCode") AS orders
    FROM "FactOrderDetails"
    GROUP BY "ShopId", DATE_TRUNC('week', "OrderDate")::date
),
avg_weekly AS (
    SELECT "ShopId", AVG(orders::numeric) AS avg_weekly_orders
    FROM weekly
    GROUP BY "ShopId"
),
periods AS (
    SELECT
        f."ShopId",
        COUNT(DISTINCT CASE
            WHEN f."OrderDate"::date BETWEEN m.d - INTERVAL '13 day' AND m.d
            THEN f."CustomerOrderCode" END) AS last_14_orders,
        COUNT(DISTINCT CASE
            WHEN f."OrderDate"::date BETWEEN m.d - INTERVAL '27 day' AND m.d - INTERVAL '14 day'
            THEN f."CustomerOrderCode" END) AS previous_14_orders
    FROM "FactOrderDetails" f
    CROSS JOIN max_date m
    GROUP BY f."ShopId"
)
SELECT
    p."ShopId",
    s."ShopName",
    a.avg_weekly_orders,
    p.previous_14_orders,
    p.last_14_orders,
    100.0 * (p.previous_14_orders - p.last_14_orders)
        / NULLIF(p.previous_14_orders, 0) AS decline_pct
FROM periods p
JOIN avg_weekly a ON p."ShopId" = a."ShopId"
LEFT JOIN "DimShop" s ON p."ShopId" = s."ShopId"
-- এখানে শর্ত শিথিল করা হয়েছে যাতে আসল পরিবর্তনগুলো চোখে পড়ে:
WHERE a.avg_weekly_orders >= 5
  AND p.previous_14_orders > 0
ORDER BY decline_pct DESC NULLS LAST;


-- Q5. Thin-Margin Campaign Sensitivity
WITH thin_products AS (
    SELECT "ProductId"
    FROM "DimProduct"
    WHERE "SellingPrice" > 0
      AND ("SellingPrice" - "CostPrice")::numeric / "SellingPrice" < 0.10
)
SELECT
    f."OrderDate",
    CASE WHEN c."CampaignDate" IS NULL THEN 'Regular' ELSE 'Campaign' END AS day_group,
    COUNT(DISTINCT f."CustomerOrderCode") AS orders,
    SUM(f."Quantity") AS quantity,
    SUM(f."Quantity" * p."SellingPrice") AS gmv
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
JOIN thin_products t ON f."ProductId" = t."ProductId"
LEFT JOIN "CampaignDate" c ON f."OrderDate" = c."CampaignDate"
GROUP BY f."OrderDate",
         CASE WHEN c."CampaignDate" IS NULL THEN 'Regular' ELSE 'Campaign' END
ORDER BY f."OrderDate";

-- Q6. Geographic Merchant Acquisition / Hub Expansion
WITH geo AS (
    SELECT
        "ShippingState",
        SUM("Quantity") AS demand_qty,
        COUNT(DISTINCT "CustomerOrderCode") AS orders,
        COUNT(DISTINCT "ShopId") AS active_sellers,
        SUM("Quantity")::numeric / NULLIF(COUNT(DISTINCT "ShopId"), 0) AS qty_per_seller
    FROM "FactOrderDetails"
    GROUP BY "ShippingState"
),
threshold AS (
    SELECT PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY demand_qty) AS demand_q75
    FROM geo
)
SELECT g.*
FROM geo g
CROSS JOIN threshold t
WHERE g.demand_qty >= t.demand_q75
ORDER BY g.qty_per_seller DESC, g.demand_qty DESC;


-- Q7. Dispatch Delay vs Return Correlation
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("CustomerOrderCode") AS "CustomerOrderCode",
        MIN("Pending") AS "Pending",
        MIN("RTS") AS "RTS",
        MAX(CASE WHEN "Return_Confirm" IS NOT NULL THEN 1 ELSE 0 END) AS has_return
    FROM "FactOrderDetails"
    GROUP BY "OrderPackageCode"
),
order_level AS (
    SELECT
        "CustomerOrderCode",
        MAX(CASE
            WHEN EXTRACT(EPOCH FROM ("RTS" - "Pending"))/3600.0 > 24
            THEN 1 ELSE 0 END) AS breached,
        MAX(has_return) AS has_return
    FROM package_level
    GROUP BY "CustomerOrderCode"
)
SELECT
    CASE WHEN breached = 1 THEN 'SLA Breached' ELSE 'Met <=24h' END AS dispatch_group,
    COUNT(*) AS orders,
    SUM(has_return) AS returned_orders,
    100.0 * SUM(has_return) / COUNT(*) AS return_rate_pct
FROM order_level
GROUP BY breached;


-- ==========================================================
-- DEPARTMENT 2: FINANCE
-- ==========================================================

-- Q1. Daily Recognized Revenue vs Locked Working Capital
WITH package_level AS (
    SELECT
        f."OrderPackageCode",
        SUM(f."Quantity" * p."SellingPrice") AS gmv,
        SUM(f."Quantity" * p."CostPrice") AS cogs,
        MIN(f."Pending") AS pending,
        MIN(f."In_Transit_To_Sort") AS in_transit_to_sort,
        MIN(f."Pending_At_Sort") AS pending_at_sort,
        MIN(f."In_Transit_To_LM") AS in_transit_to_lm,
        MIN(f."Pending_At_LM") AS pending_at_lm,
        MIN(f."Delivered") AS delivered
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    GROUP BY f."OrderPackageCode"
),
date_bounds AS (
    SELECT
        MIN(pending)::date AS min_date,
        MAX(COALESCE(delivered, pending_at_lm, in_transit_to_lm,
                     pending_at_sort, in_transit_to_sort, pending))::date AS max_date
    FROM package_level
),
dates AS (
    SELECT generate_series(min_date, max_date, INTERVAL '1 day')::date AS d
    FROM date_bounds
),
recognized AS (
    SELECT delivered::date AS d,
           SUM(gmv) AS recognized_revenue,
           SUM(cogs) AS recognized_cost
    FROM package_level
    WHERE delivered IS NOT NULL
    GROUP BY delivered::date
)
SELECT
    d.d,
    COALESCE(r.recognized_revenue, 0) AS recognized_revenue,
    COALESCE(r.recognized_cost, 0) AS recognized_cost,
    SUM(
      CASE WHEN p.in_transit_to_sort <= d.d + INTERVAL '1 day'
             AND (p.pending_at_sort IS NULL OR p.pending_at_sort > d.d + INTERVAL '1 day')
           THEN p.gmv ELSE 0 END
      +
      CASE WHEN p.in_transit_to_lm <= d.d + INTERVAL '1 day'
             AND (p.pending_at_lm IS NULL OR p.pending_at_lm > d.d + INTERVAL '1 day')
           THEN p.gmv ELSE 0 END
    ) AS locked_selling_value,
    SUM(
      CASE WHEN p.in_transit_to_sort <= d.d + INTERVAL '1 day'
             AND (p.pending_at_sort IS NULL OR p.pending_at_sort > d.d + INTERVAL '1 day')
           THEN p.cogs ELSE 0 END
      +
      CASE WHEN p.in_transit_to_lm <= d.d + INTERVAL '1 day'
             AND (p.pending_at_lm IS NULL OR p.pending_at_lm > d.d + INTERVAL '1 day')
           THEN p.cogs ELSE 0 END
    ) AS locked_cost_value
FROM dates d
CROSS JOIN package_level p
LEFT JOIN recognized r ON r.d = d.d
GROUP BY d.d, r.recognized_revenue, r.recognized_cost
ORDER BY d.d;


-- Q2A. Weekly Category Financial Matrix
SELECT
    DATE_TRUNC('week', f."OrderDate")::date AS week_start,
    p."Category",
    SUM(f."Quantity" * p."SellingPrice") AS total_revenue,
    SUM(f."Quantity" * p."CostPrice") AS cogs,
    SUM(f."Quantity" * (p."SellingPrice" - p."CostPrice")) AS gross_profit
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
GROUP BY DATE_TRUNC('week', f."OrderDate")::date, p."Category"
ORDER BY week_start, p."Category";

-- Q2B. Campaign Margin Dilution after discount
SELECT
    CASE WHEN c."CampaignDate" IS NULL THEN 'Regular' ELSE 'Campaign' END AS day_group,
    SUM(f."Quantity" * p."SellingPrice") AS gross_gmv,
    SUM(f."Quantity" * p."CostPrice") AS cogs,
    SUM(f."Quantity" * p."SellingPrice" * (1 - COALESCE(c."DiscountRate", 0))) AS net_revenue,
    SUM(f."Quantity" * p."SellingPrice" * (1 - COALESCE(c."DiscountRate", 0))
        - f."Quantity" * p."CostPrice") AS profit_after_discount,
    100.0 * SUM(f."Quantity" * p."SellingPrice" * (1 - COALESCE(c."DiscountRate", 0))
        - f."Quantity" * p."CostPrice")
      / NULLIF(SUM(f."Quantity" * p."SellingPrice" * (1 - COALESCE(c."DiscountRate", 0))), 0)
      AS margin_pct
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
LEFT JOIN "CampaignDate" c ON f."OrderDate" = c."CampaignDate"
GROUP BY CASE WHEN c."CampaignDate" IS NULL THEN 'Regular' ELSE 'Campaign' END;

-- Q3. Reverse Logistics + Scrapped Loss
-- Part 1: Scrapped Loss
SELECT
    COUNT(DISTINCT CASE WHEN f."Scrapped" IS NOT NULL THEN f."OrderPackageCode" END) AS scrapped_packages,
    SUM(CASE WHEN f."Scrapped" IS NOT NULL THEN f."Quantity" * p."CostPrice" ELSE 0 END) AS scrapped_loss_cost,
    SUM(CASE WHEN f."Scrapped" IS NOT NULL THEN f."Quantity" * p."SellingPrice" ELSE 0 END) AS scrapped_gmv
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId";

-- Part 2: QC Outcome Summary
SELECT
    CASE
      WHEN f."QC_Passed" IS NOT NULL THEN 'QC Passed'
      WHEN f."QC_Rejected" IS NOT NULL THEN 'QC Rejected'
    END AS qc_outcome,
    COUNT(DISTINCT f."OrderPackageCode") AS packages,
    SUM(f."Quantity" * p."CostPrice") AS merchandise_cost,
    SUM(f."Quantity" * p."SellingPrice") AS merchandise_gmv
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
WHERE f."QC_Passed" IS NOT NULL OR f."QC_Rejected" IS NOT NULL
GROUP BY qc_outcome;


-- Q4. 3PL vs Own Fleet
WITH package_level AS (
    SELECT
        f."OrderPackageCode",
        MIN(f."DestinationHub") AS DestinationHub,
        MAX(CASE WHEN f."Delivered" IS NOT NULL THEN 1 ELSE 0 END) AS delivered,
        MAX(CASE WHEN f."Delivery_Failed" IS NOT NULL THEN 1 ELSE 0 END) AS failed,
        SUM(f."Quantity" * p."SellingPrice") AS gmv,
        SUM(f."Quantity" * p."CostPrice") AS cogs
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    GROUP BY f."OrderPackageCode"
),
x AS (
    SELECT *,
      CASE WHEN DestinationHub IN ('3PL', 'CB Hub', 'Parabot')
           THEN '3PL' ELSE 'Own Fleet' END AS mode
    FROM package_level
)
SELECT
    mode,
    COUNT(*) AS total_packages,
    SUM(delivered) AS delivered_packages,
    100.0 * SUM(delivered) / SUM(SUM(delivered)) OVER () AS successful_volume_share_pct,
    SUM(failed) AS failed_packages,
    100.0 * SUM(failed) / COUNT(*) AS failure_rate_pct,
    SUM(CASE WHEN failed = 1 THEN gmv ELSE 0 END) AS failed_gmv,
    SUM(CASE WHEN failed = 1 THEN cogs ELSE 0 END) AS failed_cost_exposure
FROM x
GROUP BY mode;


-- Q5. Regional COD/RTO risk
-- IMPORTANT: uploaded FactOrderDetails does not contain PaymentMethod.
-- Therefore an exact COD-only analysis is impossible from the supplied dataset.
-- Closest supported proxy: overall failed-order / failed-GMV risk by geography.
WITH order_geo AS (
    SELECT
        f."CustomerOrderCode",
        MIN(f."ShippingState") AS ShippingState,
        MIN(f."ShippingCity") AS ShippingCity,
        SUM(f."Quantity" * p."SellingPrice") AS gmv,
        MAX(CASE WHEN f."Delivery_Failed" IS NOT NULL THEN 1 ELSE 0 END) AS failed
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    GROUP BY f."CustomerOrderCode"
)
SELECT
    ShippingState,
    COUNT(*) AS orders,
    SUM(failed) AS failed_orders,
    100.0 * SUM(failed) / COUNT(*) AS failure_rate_pct,
    SUM(CASE WHEN failed = 1 THEN gmv ELSE 0 END) AS failed_gmv,
    SUM(gmv) AS total_gmv,
    100.0 * SUM(CASE WHEN failed = 1 THEN gmv ELSE 0 END)
       / NULLIF(SUM(gmv), 0) AS failed_gmv_ratio_pct
FROM order_geo
GROUP BY ShippingState
HAVING COUNT(*) >= 500
ORDER BY failed_gmv_ratio_pct DESC;


-- Q6. Monthly Contribution Margin P&L
SELECT
    DATE_TRUNC('month', f."OrderDate")::date AS month,
    SUM(f."Quantity" * p."SellingPrice") AS gmv,
    SUM(f."Quantity" * p."CostPrice") AS cogs,
    SUM(f."Quantity" * (p."SellingPrice" - p."CostPrice")) AS gross_profit,
    SUM(CASE WHEN f."Scrapped" IS NOT NULL
             THEN f."Quantity" * p."CostPrice" ELSE 0 END) AS scrapped_loss,
    SUM(f."Quantity" * (p."SellingPrice" - p."CostPrice"))
      - SUM(CASE WHEN f."Scrapped" IS NOT NULL
                 THEN f."Quantity" * p."CostPrice" ELSE 0 END) AS net_contribution
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
GROUP BY DATE_TRUNC('month', f."OrderDate")::date
ORDER BY month;


-- ==========================================================
-- DEPARTMENT 3: SUPPLY CHAIN / OPERATIONS / LOGISTICS
-- ==========================================================

-- Q1. Hourly Hub Heatmap
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("SourceHub") AS "SourceHub",
        MIN("DestinationHub") AS "DestinationHub",
        MIN("RTS") AS "RTS",
        MIN("Pending_At_FM") AS PendingAtFM,
        MIN("In_Transit_To_Sort") AS InTransitToSort,
        MIN("Pending_At_LM") AS PendingAtLM,
        MIN("Assigned_Delivery_Man") AS AssignedDeliveryMan
    FROM "FactOrderDetails"
    GROUP BY "OrderPackageCode"
),
events AS (
    SELECT "SourceHub" AS hub,
           EXTRACT(HOUR FROM COALESCE(PendingAtFM, "RTS"))::int AS hour,
           'Source Intake' AS event_type
    FROM package_level
    WHERE COALESCE(PendingAtFM, "RTS") IS NOT NULL

    UNION ALL
    SELECT "SourceHub",
           EXTRACT(HOUR FROM InTransitToSort)::int,
           'Source Dispatch'
    FROM package_level
    WHERE InTransitToSort IS NOT NULL

    UNION ALL
    SELECT "DestinationHub",
           EXTRACT(HOUR FROM PendingAtLM)::int,
           'Destination Intake'
    FROM package_level
    WHERE PendingAtLM IS NOT NULL

    UNION ALL
    SELECT "DestinationHub",
           EXTRACT(HOUR FROM AssignedDeliveryMan)::int,
           'Destination Dispatch'
    FROM package_level
    WHERE AssignedDeliveryMan IS NOT NULL
)
SELECT hub, hour, event_type, COUNT(*) AS package_events
FROM events
GROUP BY hub, hour, event_type
ORDER BY hub, hour, event_type;


-- Q2. ISD vs OSD Package Volume
SELECT
    CASE WHEN "ShippingState" IN ('Dhaka North', 'Dhaka South')
         THEN 'ISD' ELSE 'OSD' END AS region,
    "ShippingState",
    "ShippingCity",
    COUNT(DISTINCT "OrderPackageCode") AS packages
FROM "FactOrderDetails"
GROUP BY region, "ShippingState", "ShippingCity"
ORDER BY region, packages DESC;


-- Q3. E2E Forward Timeline
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("ShippingState") AS "ShippingState",
        MIN("Pending") AS "Pending",
        MIN("RTS") AS "RTS",
        MIN("Pending_At_FM") AS "PendingAtFM",
        MIN("In_Transit_To_Sort") AS "InTransitToSort",
        MIN("Pending_At_Sort") AS "PendingAtSort",
        MIN("In_Transit_To_LM") AS "InTransitToLM",
        MIN("Pending_At_LM") AS "PendingAtLM",
        MIN("Delivered") AS "Delivered"
    FROM "FactOrderDetails"
    GROUP BY "OrderPackageCode"
)
SELECT
    "OrderPackageCode",
    EXTRACT(EPOCH FROM ("Delivered" - "Pending")) / 3600.0 AS full_journey_hours,
    EXTRACT(EPOCH FROM ("InTransitToSort" - "PendingAtFM")) / 3600.0 AS fm_processing_hours,
    EXTRACT(EPOCH FROM ("InTransitToLM" - "PendingAtSort")) / 3600.0 AS sort_processing_hours,
    EXTRACT(EPOCH FROM ("Delivered" - "PendingAtLM")) / 3600.0 AS lm_processing_hours,
    EXTRACT(EPOCH FROM ("PendingAtFM" - "RTS")) / 3600.0 AS rts_to_fm_hours,
    "ShippingState"
FROM package_level;


-- Q4. Reverse Logistics Timeline
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("Return_Confirm") AS "ReturnConfirm",
        MIN("QC_Passed") AS "QCPassed",
        MIN("QC_Rejected") AS "QCRejected",
        MIN("Returned_To_Seller") AS "ReturnedToSeller",
        MIN("CR_Returned_To_Customer") AS "CRReturnedToCustomer"
    FROM "FactOrderDetails"
    GROUP BY "OrderPackageCode"
)
SELECT
    AVG(EXTRACT(EPOCH FROM ("QCPassed" - "ReturnConfirm")) / 3600.0)
        FILTER (WHERE "QCPassed" IS NOT NULL) AS avg_qc_pass_hours,
    AVG(EXTRACT(EPOCH FROM ("QCRejected" - "ReturnConfirm")) / 3600.0)
        FILTER (WHERE "QCRejected" IS NOT NULL) AS avg_qc_reject_hours,
    AVG(EXTRACT(EPOCH FROM ("ReturnedToSeller" - "QCPassed")) / 3600.0)
        FILTER (WHERE "ReturnedToSeller" IS NOT NULL AND "QCPassed" IS NOT NULL)
        AS avg_pass_to_seller_hours,
    AVG(EXTRACT(EPOCH FROM ("CRReturnedToCustomer" - "QCRejected")) / 3600.0)
        FILTER (WHERE "CRReturnedToCustomer" IS NOT NULL AND "QCRejected" IS NOT NULL)
        AS avg_reject_to_customer_hours
FROM package_level;


-- Q5. Rider Performance
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("DeliveryRiderId") AS "DeliveryRiderId",
        MIN("Assigned_Delivery_Man") AS "AssignedDeliveryMan",
        MIN("Delivered") AS "Delivered",
        MIN("Delivery_Failed") AS "DeliveryFailed",
        MIN("Scrapped") AS "Scrapped"
    FROM "FactOrderDetails"
    GROUP BY "OrderPackageCode"
)
SELECT
    p."DeliveryRiderId",
    r."RiderName",
    r."AssignedHub",
    COUNT(*) AS assigned_packages,
    COUNT(*) FILTER (WHERE p."Delivered" IS NOT NULL) AS delivered_packages,
    100.0 * COUNT(*) FILTER (WHERE p."Delivered" IS NOT NULL)
       / NULLIF(COUNT(*), 0) AS completion_rate_pct,
    AVG(EXTRACT(EPOCH FROM (p."Delivered" - p."AssignedDeliveryMan")) / 3600.0)
       FILTER (WHERE p."Delivered" IS NOT NULL AND p."AssignedDeliveryMan" IS NOT NULL)
       AS avg_transit_hours,
    COUNT(*) FILTER (WHERE p."DeliveryFailed" IS NOT NULL) AS failed_packages,
    COUNT(*) FILTER (WHERE p."Scrapped" IS NOT NULL) AS scrapped_packages,
    100.0 * COUNT(*) FILTER (
       WHERE p."DeliveryFailed" IS NOT NULL OR p."Scrapped" IS NOT NULL
    ) / NULLIF(COUNT(*), 0) AS exception_rate_pct
FROM package_level p
LEFT JOIN "DimRider" r ON p."DeliveryRiderId" = r."RiderId"
WHERE p."DeliveryRiderId" IS NOT NULL
GROUP BY p."DeliveryRiderId", r."RiderName", r."AssignedHub"
ORDER BY exception_rate_pct DESC;


-- Q6A. January Forecast Totals
-- Assumes Forecasting2502 workbook Forecast sheet is imported as table Forecasting2502
SELECT
    SUM(predictedorders) AS predicted_orders,
    SUM("Pkg") AS predicted_packages,
    SUM("ISDPkg") AS isd_packages,
    SUM("OSDPkg") AS osd_packages,
    SUM("3PLPkg") AS third_party_packages,
    SUM("OwnfleetPkg") AS own_fleet_packages
FROM "Forecasting2502";

-- Q6B. LM-wise estimate using historical destination-hub share
WITH hist AS (
    SELECT
        "DestinationHub",
        COUNT(DISTINCT "OrderPackageCode") AS historical_packages
    FROM "FactOrderDetails"
    GROUP BY "DestinationHub"
),
tot AS (
    SELECT SUM(historical_packages) AS total_historical_packages FROM hist
),
forecast AS (
    SELECT SUM("Pkg") AS jan_forecast_packages FROM "Forecasting2502"
)
SELECT
    h."DestinationHub",
    h.historical_packages,
    h.historical_packages::numeric / NULLIF(t.total_historical_packages, 0) AS historical_share,
    f.jan_forecast_packages *
      (h.historical_packages::numeric / NULLIF(t.total_historical_packages, 0))
      AS estimated_january_landing
FROM hist h
CROSS JOIN tot t
CROSS JOIN forecast f
ORDER BY estimated_january_landing DESC;


-- Q7. Days of Supply / Inventory Health
WITH sales AS (
    SELECT "ProductId", SUM("Quantity") AS sold_qty
    FROM "FactOrderDetails"
    GROUP BY "ProductId"
),
x AS (
    SELECT
        p."ProductId",
        p."ProductName",
        p."Category",
        p."CurrentStockQty",
        COALESCE(s.sold_qty, 0) AS sold_qty,
        CASE WHEN COALESCE(s.sold_qty, 0) > 0
             THEN p."CurrentStockQty" * 120.0 / s.sold_qty
        END AS days_of_supply
    FROM "DimProduct" p
    LEFT JOIN sales s USING ("ProductId")
),
classified AS (
    SELECT *,
      CASE
        WHEN sold_qty > 0 AND days_of_supply < 10
          THEN 'Stockout Risk'
        WHEN (sold_qty = 0 AND "CurrentStockQty" > 0)
             OR days_of_supply > 120
          THEN 'Overstock / Dead Stock'
        ELSE 'Normal / Healthy'
      END AS inventory_health
    FROM x
)
SELECT inventory_health, COUNT(*) AS items
FROM classified
GROUP BY inventory_health
ORDER BY items DESC;


-- ==========================================================
-- DEPARTMENT 4: MARKETING / MARKET OPS
-- ==========================================================

-- Q1. RFM Segmentation
WITH customer_rfm AS (
    SELECT
        f."CustomerId",
        (DATE '2025-12-31' - MAX(f."OrderDate")::date) AS recency_days,
        COUNT(DISTINCT f."CustomerOrderCode") AS frequency,
        SUM(f."Quantity" * p."SellingPrice") AS monetary
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    GROUP BY f."CustomerId"
),
scored AS (
    SELECT *,
      NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
      NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,
      NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm
),
segmented AS (
    SELECT *,
      r_score + f_score + m_score AS rfm_score,
      CASE
        WHEN r_score + f_score + m_score >= 10 THEN 'Champions'
        WHEN r_score + f_score + m_score >= 8 THEN 'Loyal Customers'
        WHEN r_score + f_score + m_score >= 6 THEN 'At Risk'
        ELSE 'Churned'
      END AS segment
    FROM scored
),
order_level AS (
    SELECT
        f."CustomerOrderCode",
        MIN(f."CustomerId") AS "CustomerId",
        SUM(f."Quantity" * p."SellingPrice") AS gmv,
        MAX(CASE WHEN f."Return_Confirm" IS NOT NULL THEN 1 ELSE 0 END) AS has_return
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    GROUP BY f."CustomerOrderCode"
),
customer_orders AS (
    SELECT "CustomerId", COUNT(*) AS orders, SUM(gmv) AS gmv, SUM(has_return) AS returns
    FROM order_level
    GROUP BY "CustomerId"
)
SELECT
    s.segment,
    COUNT(*) AS unique_customers,
    100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS customer_distribution_pct,
    SUM(o.orders) AS total_orders,
    SUM(o.gmv) AS total_gmv,
    SUM(o.gmv) / NULLIF(SUM(o.orders), 0) AS aov,
    SUM(o.returns) AS total_returns
FROM segmented s
JOIN customer_orders o ON s."CustomerId" = o."CustomerId"
GROUP BY s.segment
ORDER BY CASE s.segment
           WHEN 'Champions' THEN 1
           WHEN 'Loyal Customers' THEN 2
           WHEN 'At Risk' THEN 3
           ELSE 4
         END;


-- Q2. Campaign Cohort: Big November Hunt
WITH campaign_buyers AS (
    SELECT DISTINCT f."CustomerId"
    FROM "FactOrderDetails" f
    JOIN "CampaignDate" c ON f."OrderDate" = c."CampaignDate"
    WHERE c."CampaignName" = 'Big November Hunt'
),
repeaters AS (
    SELECT DISTINCT f."CustomerId"
    FROM "FactOrderDetails" f
    JOIN campaign_buyers cb ON f."CustomerId" = cb."CustomerId"
    LEFT JOIN "CampaignDate" cd ON f."OrderDate" = cd."CampaignDate"
    WHERE f."OrderDate"::date > DATE '2025-12-04'
      AND cd."CampaignDate" IS NULL
)
SELECT
    (SELECT COUNT(*) FROM campaign_buyers) AS campaign_customers,
    (SELECT COUNT(*) FROM repeaters) AS repeat_customers,
    100.0 * (SELECT COUNT(*) FROM repeaters)
      / NULLIF((SELECT COUNT(*) FROM campaign_buyers), 0) AS repeat_purchase_rate_pct;


-- Q3. Telecom Operator Partnership
WITH x AS (
    SELECT
        f."CustomerOrderCode",
        f."CustomerId",
        f."Quantity" * p."SellingPrice" AS line_gmv,
        SUBSTRING(c."PhoneNumber"::text FROM 4 FOR 3) AS prefix
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
    JOIN "DimCustomer" c ON f."CustomerId" = c."CustomerId"
),
mapped AS (
    SELECT *,
      CASE
        WHEN prefix IN ('017','013') THEN 'Grameenphone'
        WHEN prefix = '018' THEN 'Robi'
        WHEN prefix = '019' THEN 'Banglalink'
        WHEN prefix = '016' THEN 'Airtel'
        ELSE 'Other'
      END AS operator
    FROM x
)
SELECT
    operator,
    COUNT(DISTINCT "CustomerOrderCode") AS orders,
    SUM(line_gmv) AS gmv,
    COUNT(DISTINCT "CustomerId") AS unique_customers,
    SUM(line_gmv) / NULLIF(COUNT(DISTINCT "CustomerId"), 0) AS gmv_per_customer
FROM mapped
GROUP BY operator
ORDER BY gmv DESC;


-- Q4A. Weekly New vs Repeat Customers
WITH first_order AS (
    SELECT 
        "CustomerId", 
        MIN("OrderDate")::date AS first_order_date
    FROM "FactOrderDetails"
    GROUP BY "CustomerId"
),
customer_week AS (
    SELECT DISTINCT
        "CustomerId",
        DATE_TRUNC('week', "OrderDate")::date AS week_start
    FROM "FactOrderDetails"
)
SELECT
    cw.week_start,
    COUNT(*) FILTER (
      WHERE DATE_TRUNC('week', f.first_order_date)::date = cw.week_start
    ) AS new_customers,
    COUNT(*) FILTER (
      WHERE DATE_TRUNC('week', f.first_order_date)::date <> cw.week_start
    ) AS repeat_customers,
    100.0 * COUNT(*) FILTER (
      WHERE DATE_TRUNC('week', f.first_order_date)::date = cw.week_start
    ) / NULLIF(COUNT(*), 0) AS new_pct,
    100.0 * COUNT(*) FILTER (
      WHERE DATE_TRUNC('week', f.first_order_date)::date <> cw.week_start
    ) / NULLIF(COUNT(*), 0) AS repeat_pct
FROM customer_week cw
JOIN first_order f ON cw."CustomerId" = f."CustomerId"
GROUP BY cw.week_start
ORDER BY cw.week_start;

-- Q4B. Demographic AOV
SELECT
    c."Gender",
    c."CustomerState",
    COUNT(DISTINCT f."CustomerOrderCode") AS orders,
    SUM(f."Quantity" * p."SellingPrice") AS revenue,
    SUM(f."Quantity" * p."SellingPrice")
      / NULLIF(COUNT(DISTINCT f."CustomerOrderCode"), 0) AS aov
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
JOIN "DimCustomer" c ON f."CustomerId" = c."CustomerId"
GROUP BY c."Gender", c."CustomerState"
ORDER BY revenue DESC;


-- Q5. Market Basket Category Affinity
WITH order_category AS (
    SELECT DISTINCT f."CustomerOrderCode", p."Category"
    FROM "FactOrderDetails" f
    JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
),
pairs AS (
    SELECT
        a."Category" AS cat_a,
        b."Category" AS cat_b,
        COUNT(*) AS pair_orders
    FROM order_category a
    JOIN order_category b
      ON a."CustomerOrderCode" = b."CustomerOrderCode"
     AND a."Category" < b."Category"
    GROUP BY a."Category", b."Category"
),
tot AS (
    SELECT COUNT(DISTINCT "CustomerOrderCode") AS total_orders
    FROM order_category
),
cat AS (
    SELECT "Category", COUNT(*) AS cat_orders
    FROM order_category
    GROUP BY "Category"
)
SELECT
    p.cat_a,
    p.cat_b,
    p.pair_orders,
    100.0 * p.pair_orders / NULLIF(t.total_orders, 0) AS support_pct,
    (p.pair_orders::numeric / NULLIF(t.total_orders, 0))
      / NULLIF(((ca.cat_orders::numeric / NULLIF(t.total_orders, 0))
         * (cb.cat_orders::numeric / NULLIF(t.total_orders, 0))), 0) AS lift
FROM pairs p
CROSS JOIN tot t
JOIN cat ca ON p.cat_a = ca."Category"
JOIN cat cb ON p.cat_b = cb."Category"
ORDER BY lift DESC
LIMIT 3;


-- Q6. Fraudulent Return Exposure
WITH customer_returns AS (
    SELECT
        "CustomerId",
        COUNT(DISTINCT CASE
            WHEN "Return_Confirm" IS NOT NULL THEN "OrderPackageCode" END) AS return_requests,
        COUNT(DISTINCT CASE
            WHEN "QC_Rejected" IS NOT NULL THEN "OrderPackageCode" END) AS qc_rejected_packages
    FROM "FactOrderDetails"
    GROUP BY "CustomerId"
)
SELECT
    c."CustomerId",
    d."FirstName" || ' ' || d."LastName" AS customer_name,
    c.return_requests,
    c.qc_rejected_packages,
    100.0 * c.qc_rejected_packages / NULLIF(c.return_requests, 0) AS failed_return_pct
FROM customer_returns c
LEFT JOIN "DimCustomer" d ON c."CustomerId" = d."CustomerId"
WHERE c.return_requests > 0
ORDER BY qc_rejected_packages DESC, failed_return_pct DESC, return_requests DESC;

-- Q7. Campaign ROAS / Promo Efficiency
SELECT
    c."CampaignName",
    SUM(f."Quantity" * p."SellingPrice") AS campaign_gmv,
    SUM(f."Quantity" * p."SellingPrice" * c."DiscountRate") AS total_discount_cost,
    SUM(f."Quantity" * p."SellingPrice")
      / NULLIF(SUM(f."Quantity" * p."SellingPrice" * c."DiscountRate"), 0) AS roas
FROM "FactOrderDetails" f
JOIN "DimProduct" p ON f."ProductId" = p."ProductId"
JOIN "CampaignDate" c ON f."OrderDate" = c."CampaignDate"
GROUP BY c."CampaignName"
ORDER BY roas DESC;
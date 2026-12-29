
<div align="center">

# Shadow Mart Ltd.
## E-Commerce Business Intelligence Capstone

### Commercial | Finance | Supply Chain | Marketing Analytics

Transforming interconnected e-commerce operations into actionable business intelligence through Advanced SQL, PostgreSQL and Metabase.

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Metabase](https://img.shields.io/badge/Metabase-509EE3?style=for-the-badge&logo=metabase&logoColor=white)
![Advanced SQL](https://img.shields.io/badge/SQL-Advanced_Analytics-172554?style=for-the-badge)
![Business Intelligence](https://img.shields.io/badge/Business-Intelligence-059669?style=for-the-badge)
![Capstone](https://img.shields.io/badge/Project-Capstone-D97706?style=for-the-badge)

</div>

---

## Executive Summary

Shadow Mart Ltd. is a cross-functional e-commerce business intelligence capstone designed to address 27 business questions across four major functional departments.

The project applies PostgreSQL and Metabase to commercial performance, financial exposure, logistics, inventory management, customer segmentation and marketing efficiency.

It demonstrates advanced analytical SQL, relational data integration, business-oriented KPI development and management reporting.

The repository contains the original SQL query pack, four Metabase dashboard exports and documented analytical improvements.

---

## Project at a Glance

| Project Attribute | Details |
|---|---|
| Project Type | Cross-Functional Business Intelligence Capstone |
| Business Domain | E-Commerce |
| Historical Period | September–December 2025 |
| Core Business Questions | 27 |
| Functional Departments | 4 |
| Referenced Database Tables | 8 |
| Metabase Dashboard Reports | 4 |
| Reported GMV | 150,220,049 |
| Reported Distinct Orders | 124,515 |
| Reported Unique Customers | 63,466 |
| Reported Average GMV per Order | 1,206.44 |
| Forecast Application | January Operational Capacity Planning |

Historical numerical results are reported from the published dashboard artifacts and existing project documentation.

The underlying raw datasets are not included in the repository. Revised query outputs require execution against the original data before they can be independently validated.

---

## Business Departments

| Department | Questions | Analytical Focus |
|---|---:|---|
| Commercial | 7 | Product, seller and commercial performance |
| Finance | 6 | Merchandise value, modeled margin and financial exposure |
| Supply Chain and Operations | 7 | Logistics, inventory and capacity planning |
| Marketing and Market Operations | 7 | Customer behavior and promotional efficiency |
| **Total** | **27** | **Cross-functional business analytics** |

---

## Technology Stack

- PostgreSQL
- Advanced SQL
- Metabase
- Relational Data Modeling
- GitHub
- Business Intelligence
- Business KPI Development

---

## Database Architecture

| Table | Description |
|---|---|
| FactOrderDetails | Order-line, package and fulfillment information |
| DimCustomer | Customer information and demographics |
| DimProduct | Product attributes, prices, costs and inventory |
| DimShop | Merchant and seller information |
| DimRider | Delivery rider and assigned hub information |
| CampaignDate | Campaign dates and discount assumptions |
| Forecasting2502 | Predicted order and package volumes |
| OrderForecast | Additional referenced forecast data |

### Conceptual Analytical Model

```mermaid
flowchart TD
    A[FactOrderDetails]
    B[DimCustomer] --> A
    C[DimProduct] --> A
    D[DimShop] --> A
    E[DimRider] --> A
    F[CampaignDate] --> A
    A --> G[Business Analytics]
    H[Forecasting2502] --> I[Capacity Planning]
    J[OrderForecast] --> I
    G --> K[Metabase Reports]
    I --> K
```

The conceptual model reflects the relationships used in the analytical queries.

Actual primary-key uniqueness, foreign-key constraints and join cardinality require validation against the source database.

---

## Analytical Workflow

```mermaid
flowchart LR
    A[Business Questions] --> B[Data Integration]
    B --> C[Data Quality Validation]
    C --> D[Advanced SQL]
    D --> E[KPI Calculation]
    E --> F[Departmental Analysis]
    F --> G[Metabase Dashboards]
    G --> H[Business Insights]
    H --> I[Management Recommendations]
```

---

## KPI Definitions

| KPI | Calculation |
|---|---|
| Distinct Orders | COUNT(DISTINCT CustomerOrderCode) |
| Distinct Packages | COUNT(DISTINCT OrderPackageCode) |
| Distinct Customers | COUNT(DISTINCT CustomerId) |
| GMV | SUM(Quantity × SellingPrice) |
| Merchandise Cost | SUM(Quantity × CostPrice) |
| Modeled Gross Merchandise Profit | GMV − Merchandise Cost |
| Modeled Merchandise Margin | Merchandise Profit / GMV × 100 |
| Average GMV per Order | GMV / Distinct Orders |
| Order Return Rate | Orders with confirmed returns / Eligible orders |
| SLA Breach Rate | Breached packages / Measurable packages |
| Delivery Completion Rate | Delivered packages / Assigned packages |
| Days of Supply | Available stock / Estimated daily demand |
| Observed Repeat Purchase Rate | Returning cohort customers / Cohort customers |
| Promotional Efficiency | Campaign GMV / Estimated discount cost |

### Financial Interpretation

GMV calculated using product selling prices is not automatically recognized accounting revenue, realized cash collection or platform income.

Similarly, modeled merchandise profit is not a complete measure of accounting gross profit, contribution margin or net income.

These distinctions are particularly important for retail and consignment business models.

---

# Department 01 — Commercial Analytics

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | Product and seller Pareto analysis |
| Q2 | Seller performance, RTS SLA and return ratios |
| Q3 | Daily fulfillment trends |
| Q4 | Retail versus Consignment and merchant activity |
| Q5 | Thin-margin product campaign sensitivity |
| Q6 | Geographic merchant acquisition and hub expansion |
| Q7 | Dispatch delays and observed return rates |

---

## Category Performance

| Category | Reported GMV | Sales Volume |
|---|---:|---:|
| FMCG | 49.4M | 134.7K |
| Electronics | 42.7M | 37.0K |
| Lifestyle | 30.8M | 54.6K |
| Fashion | 27.3M | 32.2K |

FMCG contributes the highest reported merchandise value and sales volume.

Category-level distinct order counts must not be added together because individual orders may contain products from multiple categories.

---

## Retail vs Consignment Performance

| Metric | Retail | Consignment |
|---|---:|---:|
| Units | 87,270 | 33,934 |
| GMV | 28,132,009 | 13,154,399 |
| Modeled Merchandise Cost | 21,920,131 | 8,525,125 |
| Modeled Merchandise Profit | 6,211,878 | 4,629,274 |
| Modeled Merchandise Margin | 22.08% | 35.19% |

Retail contributes higher absolute modeled profit, while Consignment produces a higher modeled merchandise margin.

Actual financial performance requires confirmation of merchant settlement terms, commissions and principal-versus-agent accounting treatment.

---

## Corrected Dispatch SLA Analysis

The original SQL classifies packages without measurable Pending or RTS timestamps as non-breached.

The revised methodology separates confirmed compliance, confirmed breach and unknown SLA status.

```sql
WITH package_level AS (
    SELECT
        "OrderPackageCode",
        MIN("Pending") AS pending_at,
        MIN("RTS") AS rts_at,

        BOOL_OR(
            "Return_Confirm" IS NOT NULL
        ) AS has_return

    FROM "FactOrderDetails"

    WHERE "OrderPackageCode" IS NOT NULL

    GROUP BY "OrderPackageCode"
),

classified AS (
    SELECT
        *,

        CASE
            WHEN pending_at IS NULL
              OR rts_at IS NULL
              OR rts_at < pending_at

                THEN 'Unknown SLA'

            WHEN rts_at - pending_at
                 > INTERVAL '24 hours'

                THEN 'SLA Breached'

            ELSE 'SLA Met'
        END AS sla_status

    FROM package_level
)

SELECT
    sla_status,

    COUNT(*) AS total_packages,

    COUNT(*) FILTER (
        WHERE has_return
    ) AS returned_packages,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE has_return
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS package_return_rate_pct

FROM classified

GROUP BY sla_status

ORDER BY sla_status;
```

This query measures return activity at package level. Order-level reporting requires aggregation by CustomerOrderCode using the same validated SLA policy.

### Original Reported Return Rates

| Dispatch Group | Original Return Rate |
|---|---:|
| Categorized as Within 24 Hours | 2.06% |
| SLA Breached | 2.55% |

The difference of 0.49 percentage points represents an observed association rather than evidence of causation.

These historical order-level figures are not the results of the revised package-level query.

[View Commercial Analytics Dashboard](./1.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

# Department 02 — Finance Analytics

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | Delivered merchandise value and inventory in transit |
| Q2 | Category financial performance and campaign margins |
| Q3 | Reverse logistics and scrapped inventory |
| Q4 | Third-party logistics versus own-fleet exposure |
| Q5 | Regional failed-order exposure |
| Q6 | Monthly modeled merchandise contribution |

---

## Delivered Merchandise Value

The original implementation describes delivered GMV as recognized revenue.

The following query uses terminology that accurately reflects the available operational data.

```sql
WITH package_level AS (
    SELECT
        f."OrderPackageCode",

        MIN(f."Delivered") AS delivered_at,

        SUM(
            f."Quantity" * p."SellingPrice"
        ) AS package_gmv,

        SUM(
            f."Quantity" * p."CostPrice"
        ) AS package_cost

    FROM "FactOrderDetails" AS f

    JOIN "DimProduct" AS p
        ON f."ProductId" = p."ProductId"

    WHERE f."OrderPackageCode" IS NOT NULL

    GROUP BY f."OrderPackageCode"
)

SELECT
    delivered_at::date AS delivery_date,

    COUNT(*) AS delivered_packages,

    SUM(package_gmv) AS delivered_gmv,

    SUM(package_cost)
        AS delivered_merchandise_cost,

    SUM(package_gmv - package_cost)
        AS modeled_merchandise_profit

FROM package_level

WHERE delivered_at IS NOT NULL

GROUP BY delivered_at::date

ORDER BY delivery_date;
```

The calculation assumes valid package-level delivery timestamps and product-price relationships.

Delivered GMV does not establish accounting revenue recognition or cash collection.

Inventory-in-transit value should also be distinguished from total working capital. Receivables, payables and other working-capital components are not captured by that calculation.

---

## Campaign Profitability

| Metric | Campaign Days | Regular Days |
|---|---:|---:|
| Reported GMV | 75.1M | 75.2M |
| Modeled Merchandise Cost | 53.3M | 48.9M |
| Discount-Adjusted Merchandise Value | 53.0M | 75.2M |
| Modeled Merchandise Profit | -309.4K | 26.3M |
| Modeled Merchandise Margin | -0.58% | 35% |

The original results suggest that campaign discount assumptions may materially reduce merchandise margins.

These calculations are scenario-based merchandise estimates, not complete or audited financial statements.

Before using the campaign findings, validate the following:

- One-to-one campaign-date join cardinality.
- Correct discount-rate units.
- Whether selling prices already include discounts.
- Actual transaction eligibility and order outcomes.
- Refunds, merchant settlements and fulfillment expenses.

### Campaign Date Duplication Check

```sql
SELECT
    "CampaignDate"::date AS campaign_day,
    COUNT(*) AS campaign_records

FROM "CampaignDate"

GROUP BY "CampaignDate"::date

HAVING COUNT(*) > 1

ORDER BY campaign_records DESC;
```

Multiple campaign records for the same date may duplicate transaction values when joined directly to order details.

If overlapping campaigns exist, the business attribution policy must be defined before calculating promotional margins.

---

## Reverse Logistics and Inventory Loss

| KPI | Reported Result |
|---|---:|
| Scrapped Packages | 53 |
| Scrapped Merchandise Cost | 31,734 |
| Scrapped Merchandise GMV | 56,802 |
| QC-Rejected Packages | 141 |

Scrapped merchandise GMV represents a selling-value estimate rather than realized financial loss.

Actual inventory loss requires consideration of recorded inventory write-offs, salvage value and recoveries.

---

## Own-Fleet Performance

| Metric | Reported Result |
|---|---:|
| Total Packages | 47,875 |
| Packages with Delivered Event | 44,512 |
| Packages with Failed Event | 2,888 |
| Failed Event Rate | 6.03% |
| GMV Associated with Failed Packages | 3,625,249 |
| Merchandise Cost Exposure | 2,191,381 |

Failed-event and delivered-event categories may overlap if a package experiences multiple delivery attempts.

The failed GMV represents commercial exposure rather than confirmed permanent revenue loss.

Payment method information is unavailable. Exact COD-only financial exposure cannot be calculated.

[View Finance Analytics Dashboard](./2.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

# Department 03 — Supply Chain and Operations

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | Hourly hub workload |
| Q2 | Inside Dhaka versus Outside Dhaka package volume |
| Q3 | Forward logistics timeline |
| Q4 | Reverse logistics timeline |
| Q5 | Delivery rider performance |
| Q6 | January forecast and destination-hub allocation |
| Q7 | Inventory health and days of supply |

---

## Reverse Logistics Performance

| Process | Reported Average Duration |
|---|---:|
| Return Confirmation to QC Pass | 105.23 Hours |
| Return Confirmation to QC Rejection | 151.25 Hours |
| QC Pass to Seller Return | 44.95 Hours |
| QC Rejection to Customer Return | 146.40 Hours |

These figures identify potential operational bottlenecks.

Missing timestamps, invalid event sequences and negative processing durations should be investigated before operational SLA comparisons.

---

## January Capacity Planning

| Forecast Metric | Estimated Volume |
|---|---:|
| Predicted Orders | 42,459 |
| Predicted Packages | 53,228.91 |
| Inside Dhaka Packages | 15,031.37 |
| Outside Dhaka Packages | 38,197.53 |
| Third-Party Logistics Packages | 36,456.90 |
| Own-Fleet Packages | 16,772.01 |

The project aggregates existing forecast values and uses historical destination-hub shares for capacity allocation.

It does not independently train or validate a forecasting model.

Forecast values represent expected volumes rather than completed transactions.

---

## Corrected Inventory Health Analysis

The original inventory logic uses an assumed 120-day demand period and can classify products with zero demand and zero stock as healthy.

The revised query uses the explicitly defined 122-day historical reporting period and introduces separate classifications for missing stock information and inactive products.

```sql
WITH parameters AS (
    SELECT
        DATE '2025-09-01' AS start_date,
        DATE '2025-12-31' AS end_date
),

historical_demand AS (
    SELECT
        f."ProductId",

        SUM(f."Quantity") AS demand_qty

    FROM "FactOrderDetails" AS f

    CROSS JOIN parameters AS d

    WHERE f."OrderDate"::date
        BETWEEN d.start_date AND d.end_date

    GROUP BY f."ProductId"
),

inventory AS (
    SELECT
        p."ProductId",
        p."ProductName",
        p."Category",
        p."CurrentStockQty",

        COALESCE(h.demand_qty, 0)
            AS historical_demand,

        p."CurrentStockQty"::numeric
            * (d.end_date - d.start_date + 1)
            / NULLIF(h.demand_qty, 0)

            AS days_of_supply

    FROM "DimProduct" AS p

    LEFT JOIN historical_demand AS h
        ON p."ProductId" = h."ProductId"

    CROSS JOIN parameters AS d
)

SELECT
    *,

    CASE
        WHEN "CurrentStockQty" IS NULL
          OR "CurrentStockQty" < 0
          OR historical_demand < 0

            THEN 'Data Quality Review'

        WHEN historical_demand = 0
         AND "CurrentStockQty" = 0

            THEN 'No Recorded Demand or Stock'

        WHEN historical_demand = 0
         AND "CurrentStockQty" > 0

            THEN 'No-Demand Stock'

        WHEN "CurrentStockQty" = 0

            THEN 'Out of Stock'

        WHEN days_of_supply < 10

            THEN 'Stockout Risk'

        WHEN days_of_supply > 120

            THEN 'Overstock Risk'

        ELSE 'Normal Stock Coverage'

    END AS inventory_health

FROM inventory;
```

The demand calculation uses recorded order quantities as a proxy.

For operational inventory planning, validate the stock snapshot date and whether historical order quantities include cancelled, failed or returned transactions.

The thresholds are project-specific monitoring assumptions, not universal inventory standards.

[View Supply Chain and Operations Dashboard](./3.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

# Department 04 — Marketing Analytics

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | RFM customer segmentation |
| Q2 | Campaign cohort repeat purchasing |
| Q3 | Telecom numbering-prefix analysis |
| Q4 | Weekly new versus repeat customers and demographic AOV |
| Q5 | Market basket category affinity |
| Q6 | Return quality exception screening |
| Q7 | Campaign promotional efficiency |

---

## Original RFM Results

| Segment | Customers | GMV |
|---|---:|---:|
| Champions | 14,825 | 83,228,910 |
| Loyal Customers | 14,046 | 35,632,691 |
| At Risk | 19,958 | 21,043,500 |
| Low RFM — Originally Churned | 14,637 | 10,314,948 |
| **Total** | **63,466** | **150,220,049** |

The original dashboard uses NTILE(4) scoring.

Customers with identical purchasing behavior may receive different scores under that method.

The original Churned label does not establish actual or permanent customer loss.

---

## Revised RFM Methodology

The following proposed methodology uses a fixed historical reference date and CUME_DIST to preserve equal scores for identical metric values.

```sql
WITH customer_rfm AS (
    SELECT
        f."CustomerId",

        DATE '2025-12-31'
            - MAX(f."OrderDate")::date
            AS recency_days,

        COUNT(
            DISTINCT f."CustomerOrderCode"
        ) AS frequency,

        SUM(
            f."Quantity" * p."SellingPrice"
        ) AS monetary

    FROM "FactOrderDetails" AS f

    JOIN "DimProduct" AS p
        ON f."ProductId" = p."ProductId"

    WHERE f."CustomerId" IS NOT NULL

      AND f."CustomerOrderCode" IS NOT NULL

      AND f."OrderDate"::date BETWEEN
          DATE '2025-09-01'
          AND DATE '2025-12-31'

    GROUP BY f."CustomerId"
),

scored AS (
    SELECT
        *,

        CEIL(4 * CUME_DIST() OVER (
            ORDER BY recency_days DESC
        ))::integer AS r_score,

        CEIL(4 * CUME_DIST() OVER (
            ORDER BY frequency ASC
        ))::integer AS f_score,

        CEIL(4 * CUME_DIST() OVER (
            ORDER BY monetary ASC
        ))::integer AS m_score

    FROM customer_rfm
),

segmented AS (
    SELECT
        *,

        r_score + f_score + m_score
            AS combined_score,

        CASE
            WHEN r_score + f_score
                 + m_score >= 10

                THEN 'Champions'

            WHEN r_score + f_score
                 + m_score >= 8

                THEN 'Loyal Customers'

            WHEN r_score + f_score
                 + m_score >= 6

                THEN 'Mid-RFM Customers'

            ELSE 'Low-RFM Customers'

        END AS customer_segment

    FROM scored
)

SELECT
    customer_segment,

    COUNT(*) AS customers,

    SUM(frequency) AS orders,

    SUM(monetary) AS gmv,

    ROUND(
        SUM(monetary)::numeric
        / NULLIF(SUM(frequency), 0),
        2
    ) AS avg_gmv_per_order

FROM segmented

GROUP BY customer_segment

ORDER BY gmv DESC;
```

This methodology measures historical recorded order activity.

A fulfilled-purchase RFM model would require verified transaction eligibility and appropriate treatment of returned and cancelled orders.

The revised segment counts remain pending until the original datasets are available.

---

## Campaign Cohort Analysis

### Big November Hunt

| Metric | Reported Value |
|---|---:|
| Campaign Customers | 15,860 |
| Observed Returning Customers | 3,592 |
| Observed Repeat Purchase Rate | 22.65% |

The historical calculation identifies campaign customers who subsequently placed recorded orders on non-campaign dates after December 4, 2025.

This is an observed repeat-order measure within the available data horizon.

It does not establish long-term retention or confirmed repeat fulfilled purchases.

---

## Telecom Numbering-Prefix Analysis

The original dashboard assigns all reported orders to the Other category.

The source query uses a fixed substring position that may not match different phone-number formats.

### Proposed Phone Normalization Query

```sql
WITH cleaned AS (
    SELECT
        "CustomerId",

        REGEXP_REPLACE(
            "PhoneNumber"::text,
            '[^0-9]',
            '',
            'g'
        ) AS digits

    FROM "DimCustomer"
),

normalized AS (
    SELECT
        "CustomerId",

        CASE
            WHEN digits ~ '^8801[0-9]{9}$'

                THEN '0' || SUBSTRING(digits FROM 4)

            WHEN digits ~ '^01[0-9]{9}$'

                THEN digits

            WHEN digits ~ '^1[0-9]{9}$'

                THEN '0' || digits

            ELSE NULL

        END AS local_number

    FROM cleaned
)

SELECT
    CASE
        WHEN local_number IS NULL

            THEN 'Unknown Format'

        ELSE SUBSTRING(local_number FROM 1 FOR 3)

    END AS phone_prefix,

    COUNT(DISTINCT "CustomerId")
        AS customers

FROM normalized

GROUP BY 1

ORDER BY customers DESC;
```

The revised query validates the distribution of normalized numbering prefixes without exposing phone numbers.

Numbering prefixes should not be treated as verified current telecom operator identities.

Operator mapping requires separately validated reference information.

---

## Return Quality Exception Analysis

Rejected return requests or failed quality-control assessments are operational exceptions.

They do not independently establish fraudulent customer behavior.

A customer-level return exception rate should use a consistent package population and be combined with minimum sample-size requirements before manual review.

Automated fraud labeling is outside the validated scope of this project.

---

## Campaign Promotional Efficiency

| Campaign | Reported GMV | Estimated Discount Cost | GMV-to-Discount Ratio |
|---|---:|---:|---:|
| Super September | 13,827,090 | 2,765,418.00 | 5.00x |
| October Splash | 17,343,412 | 3,877,954.40 | 4.47x |
| Year End Sales | 10,686,526 | 2,608,270.20 | 4.10x |
| Big November Hunt | 33,208,652 | 12,815,866.90 | 2.59x |

### Corrected Metric

```sql
SELECT
    c."CampaignName",

    SUM(
        f."Quantity" * p."SellingPrice"
    ) AS campaign_gmv,

    SUM(
        f."Quantity" * p."SellingPrice"
        * c."DiscountRate"
    ) AS estimated_discount_cost,

    SUM(
        f."Quantity" * p."SellingPrice"
    )::numeric

    / NULLIF(
        SUM(
            f."Quantity" * p."SellingPrice"
            * c."DiscountRate"
        ),
        0
    ) AS gmv_to_discount_ratio

FROM "FactOrderDetails" AS f

JOIN "DimProduct" AS p
    ON f."ProductId" = p."ProductId"

JOIN "CampaignDate" AS c
    ON f."OrderDate" = c."CampaignDate"

GROUP BY c."CampaignName"

ORDER BY gmv_to_discount_ratio DESC;
```

This query assumes validated campaign-date join uniqueness, compatible date types and fractional discount rates.

The calculation represents GMV-to-discount efficiency.

It is not advertising ROAS, incremental marketing ROI or campaign profit.

---

## Market Basket Analysis

| Category Pair | Pair Orders | Support | Lift |
|---|---:|---:|---:|
| Fashion and Lifestyle | 2,389 | 1.92% | 0.47 |
| Electronics and Lifestyle | 2,623 | 2.11% | 0.42 |
| FMCG and Lifestyle | 6,060 | 4.87% | 0.38 |

All displayed lift values are below 1.

The category combinations occur together less frequently than expected under independence.

Product bundle recommendations would require additional customer analysis, commercial context and controlled testing.

[View Marketing Analytics Dashboard](./4.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

## Key Business Insights

### Commercial Performance

FMCG contributes the highest reported category GMV.

Retail and Consignment show different modeled profit and margin characteristics.

### Financial Performance

The original campaign model indicates materially lower merchandise margins on promotional days.

Discount policy and realized transaction outcomes require further financial validation.

### Operational Performance

Historical dispatch and reverse logistics results highlight potential bottlenecks in fulfillment and return processing.

### Inventory Management

The original inventory analysis suggests overstock exposure under its defined demand assumptions.

The revised methodology separates missing stock information, out-of-stock products and products without recorded demand.

### Customer Value

Under the original RFM methodology, Champions and Loyal Customers collectively represent approximately 45.49% of customers and 79.13% of reported GMV.

These results describe the original behavioral scoring model and may change under revised scoring.

### Marketing Efficiency

Big November Hunt generated the highest reported campaign GMV, while Super September achieved the highest modeled GMV-to-discount ratio.

---

## Strategic Business Recommendations

| Department | Recommended Action |
|---|---|
| Commercial | Validate seller SLA and product contribution metrics |
| Finance | Reconcile delivered GMV, realized revenue and actual campaign costs |
| Supply Chain | Investigate processing delays and stock coverage |
| Operations | Use validated forecast volumes for capacity planning |
| Marketing | Evaluate customer segments and campaign effectiveness |
| Management | Establish standardized cross-functional KPI definitions |

The recommendations represent potential business actions and are not measured intervention outcomes.

---

## Data Quality and Validation Framework

Before reproducing the analysis, validate:

- Uniqueness of product, customer, merchant and rider identifiers.
- Consistency of order and package relationships.
- Missing or invalid order and package codes.
- Missing fulfillment timestamps.
- Chronological consistency of logistics events.
- Product price and cost completeness.
- Campaign-date duplication and discount-rate units.
- Transaction eligibility and fulfillment outcomes.
- Inventory snapshot timing.
- Forecast reporting period and forecast accuracy.

### Product Dimension Uniqueness Check

```sql
SELECT
    "ProductId",
    COUNT(*) AS occurrences

FROM "DimProduct"

GROUP BY "ProductId"

HAVING COUNT(*) > 1;
```

Duplicate dimension identifiers may cause financial and operational values to be overstated after joins.

---

## Repository Contents

| Resource | Description |
|---|---|
| [PostgreSQL Query Pack](./Shadow_Mart_27_Questions_PostgreSQL%202%20.sql) | Original analytical implementation |
| [Dashboard 01](./1.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Commercial Analytics |
| [Dashboard 02](./2.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Finance Analytics |
| [Dashboard 03](./3.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Supply Chain and Operations |
| [Dashboard 04](./4.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Marketing Analytics |
| README.md | Documentation and proposed analytical corrections |

> The original Metabase PDFs are preserved as historical portfolio artifacts. The revised SQL examples and KPI definitions are documented separately. Original dashboard figures must not be represented as recalculated results.

---

## How to Reproduce the Project

1. Create a dedicated PostgreSQL database.
2. Obtain authorized access to the original Shadow Mart datasets.
3. Import the necessary fact, dimension, campaign and forecasting tables.
4. Validate column types, keys and relationships.
5. Download the original SQL query pack.
6. Execute the required analytical queries individually.
7. Apply the documented revised SQL methodology.
8. Reconcile revised results with the original dashboard outputs.
9. Connect PostgreSQL to Metabase.
10. Regenerate the departmental dashboards.

The original datasets are required for complete analytical reproduction.

---

## Project Limitations

- Raw datasets are not included in the repository.
- Published numerical results cannot all be independently reproduced from the available files.
- Revised SQL examples have been reviewed against the referenced schema but have not been executed against the original database.
- GMV does not automatically represent accounting revenue.
- Modeled merchandise margins exclude several financial and operating cost components.
- Order activity is not equivalent to completed purchases.
- RFM classifications do not establish actual customer churn.
- Return quality exceptions do not independently establish fraud.
- Telecom prefixes do not verify current operator identity.
- Forecast aggregation does not constitute forecasting model development.
- Original Metabase dashboards are static PDF exports.
- Original SQL and PDF artifacts remain unchanged.

Customer, merchant and rider information should be anonymized before public disclosure if the records represent real individuals.

---

## Future Enhancements

- Executive Management KPI Dashboard
- Transaction-Level Revenue Reconciliation
- Automated Data Quality Monitoring
- Customer Lifetime Value Modeling
- Validated Customer Retention Analytics
- Inventory Optimization
- Forecast Model Development and Accuracy Evaluation
- Merchant Risk Monitoring
- Campaign Incrementality Analysis
- Advertising ROAS Analysis
- Automated Business Intelligence Reporting

---

## Technical Skills Demonstrated

- Advanced PostgreSQL
- Common Table Expressions
- Analytical Window Functions
- Conditional Aggregation
- Relational Data Modeling
- Financial Analytics
- Commercial Analytics
- Supply Chain Analytics
- Inventory Management Analytics
- RFM Customer Segmentation
- Cohort Analysis
- Market Basket Analysis
- Forecast Data Analysis
- Metabase Dashboard Development
- Business KPI Design
- Data Quality Validation
- Cross-Functional Business Problem Solving

---

## Author

**Junaed Bogdadi**

Data Analytics | Advanced SQL | Business Intelligence

[GitHub Profile](https://github.com/junaed-bogdadi)

---

<div align="center">

**Connecting Commercial, Financial, Operational and Customer Intelligence**

</div>

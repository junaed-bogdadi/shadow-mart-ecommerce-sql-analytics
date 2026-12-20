# Shadow Mart Ltd. | E-Commerce Business Intelligence Capstone

![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/Language-Advanced%20SQL-orange)
![Metabase](https://img.shields.io/badge/Visualization-Metabase-509EE3?logo=metabase&logoColor=white)
![Capstone](https://img.shields.io/badge/Project-Capstone-success)
![Business Analytics](https://img.shields.io/badge/Domain-E--Commerce-purple)

## Project Overview

Shadow Mart Ltd. is an e-commerce business analytics capstone project designed to solve 27 core business questions across four major functional departments using PostgreSQL and Metabase.

The project focuses on transforming transactional, financial, customer, merchant, inventory, and logistics data into actionable business intelligence.

It demonstrates advanced SQL techniques, cross-functional business understanding, KPI development, customer analytics, financial performance evaluation, and operational decision support.

---

## Project at a Glance

| Metric | Overview |
|---|---|
| Core Business Questions | 27 |
| Business Departments | 4 |
| Database Tables Referenced | 8 |
| Metabase Dashboard Reports | 4 |
| Dashboard Report Pages | 14 |
| Reported Total GMV | 150,220,049 |
| Reported Unique Orders | 124,515 |
| Reported Unique Customers | 63,466 |
| Historical Analysis Period | September – December 2025 |

The project also incorporates January forecast data for operational capacity planning.

---

## Business Departments Covered

| Department | Core Questions | Analytical Focus |
|---|---:|---|
| Commercial | 7 | Product, merchant and profitability analysis |
| Finance | 6 | Revenue, cost, margin and financial exposure |
| Supply Chain & Operations | 7 | Logistics, inventory and capacity planning |
| Marketing & Market Operations | 7 | Customer segmentation and campaign performance |
| **Total** | **27** | **Cross-functional business analytics** |

Several core questions include additional analytical sub-questions.

---

## Tools & Technologies

| Tool | Purpose |
|---|---|
| PostgreSQL | Relational Database Management |
| SQL | Advanced Business Analysis |
| Metabase | Business Intelligence and Data Visualization |
| GitHub | Project Documentation and Version Control |

---

## Database Architecture

The project uses a fact-and-dimension analytical data structure supported by campaign and forecasting tables.

| Table Name | Description |
|---|---|
| FactOrderDetails | Transaction-level order and fulfillment information |
| DimCustomer | Customer information and demographics |
| DimProduct | Product, category, selling price, cost and inventory |
| DimShop | Merchant and seller information |
| DimRider | Delivery rider and assigned hub information |
| CampaignDate | Marketing campaign dates and discount rates |
| Forecasting2502 | Predicted order and package volumes |
| OrderForecast | Additional forecast table referenced during exploration |

### Analytical Data Model

```text
                     DimCustomer
                          |
DimShop -------- FactOrderDetails -------- DimProduct
                          |
                       DimRider
                          |
                     CampaignDate

       Forecasting2502     OrderForecast
```

Forecast data is used alongside historical transaction patterns for operational planning.

---

## Advanced SQL Concepts Applied

- Common Table Expressions (CTEs)
- Window Functions
- NTILE()
- Cumulative Aggregation
- CASE WHEN
- INNER JOIN
- LEFT JOIN
- CROSS JOIN
- COUNT(DISTINCT)
- Conditional Aggregation
- FILTER Clauses
- DATE_TRUNC()
- EXTRACT()
- Date and Timestamp Arithmetic
- GENERATE_SERIES()
- PERCENTILE_CONT()
- COALESCE()
- NULLIF()
- Self Joins
- Cohort Analysis
- RFM Segmentation
- Market Basket Analysis

---

## Core KPI Definitions

| KPI | Calculation |
|---|---|
| Total Orders | COUNT(DISTINCT CustomerOrderCode) |
| Total Packages | COUNT(DISTINCT OrderPackageCode) |
| Gross Merchandise Value (GMV) | Quantity × Selling Price |
| Cost of Goods Sold (COGS) | Quantity × Cost Price |
| Gross Profit | GMV - COGS |
| Gross Margin | Gross Profit / GMV × 100 |
| Average Order Value | GMV / Unique Orders |
| Return Rate | Returned Orders / Relevant Orders × 100 |
| Delivery Completion Rate | Delivered Packages / Assigned Packages × 100 |
| Days of Supply | Current Stock / Estimated Daily Sales |
| Repeat Purchase Rate | Returning Cohort Customers / Total Cohort Customers × 100 |
| Promotional Efficiency | Campaign GMV / Estimated Discount Cost |

Distinct order and package identifiers are used according to the required analytical grain to reduce double counting.

---

# Department 01 — Commercial Analytics

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | Product and seller Pareto analysis, category performance |
| Q2 | Seller performance, RTS SLA and valid return ratio |
| Q3 | Daily fulfillment type trends |
| Q4 | Retail vs Consignment profitability and merchant churn risk |
| Q5 | Thin-margin product sensitivity during campaigns |
| Q6 | Geographic merchant acquisition and hub expansion |
| Q7 | Relationship between dispatch delays and return rates |

---

## Category-Wise Business Performance

| Category | Reported GMV | Sales Volume | Category Orders |
|---|---:|---:|---:|
| FMCG | 49.4M | 134.7K | 63.5K |
| Electronics | 42.7M | 37.0K | 25.0K |
| Lifestyle | 30.8M | 54.6K | 31.3K |
| Fashion | 27.3M | 32.2K | 20.4K |

FMCG generated the highest reported category GMV and sales volume.

Category-level order counts should not be added together to calculate overall orders because one order may contain multiple categories.

---

## Retail vs Consignment Profitability

| Metric | Retail | Consignment |
|---|---:|---:|
| Units | 87,270 | 33,934 |
| GMV | 28,132,009 | 13,154,399 |
| COGS | 21,920,131 | 8,525,125 |
| Gross Profit | 6,211,878 | 4,629,274 |
| Gross Margin | 22.08% | 35.19% |

Retail generated greater absolute gross profit, while Consignment achieved a higher gross margin.

---

## Dispatch Delay & Return Analysis

| Dispatch Group | Return Rate |
|---|---:|
| Categorized as Within 24 Hours | 2.06% |
| SLA Breached | 2.55% |

The SLA-breached group recorded a return rate approximately 0.49 percentage points higher than the comparison group.

This represents an observed association, not proof that dispatch delays caused the returns.

### Seller Monitoring Rules

A seller is flagged when:

- The RTS breach rate exceeds 50% and at least 100 packages breach the SLA; or
- The valid return package ratio exceeds 15%.

These are project-specific monitoring thresholds.

[View Commercial Analytics Dashboard](./1.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

# Department 02 — Finance Analytics

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | Daily recognized revenue and locked working capital |
| Q2 | Weekly category financial matrix and campaign margin dilution |
| Q3 | Reverse logistics, quality control and scrapped inventory loss |
| Q4 | Third-party logistics vs own-fleet financial exposure |
| Q5 | Regional failed-order and failed-GMV risk |
| Q6 | Monthly contribution margin analysis |

---

## Campaign Profitability Analysis

| Metric | Campaign Days | Regular Days |
|---|---:|---:|
| Gross GMV | 75.1M | 75.2M |
| COGS | 53.3M | 48.9M |
| Modeled Net Revenue | 53.0M | 75.2M |
| Profit After Discount | -309.4K | 26.3M |
| Margin | -0.58% | 35% |

The campaign analysis demonstrates that high merchandise sales value does not necessarily translate into higher profitability.

Under the project's discount assumptions, campaign days generated a negative merchandise margin despite substantial sales volume.

---

## Reverse Logistics & Scrapped Inventory

| KPI | Reported Result |
|---|---:|
| Scrapped Packages | 53 |
| Scrapped Merchandise Cost | 31,734 |
| Scrapped Merchandise GMV | 56,802 |
| QC-Rejected Packages | 141 |

These metrics support the identification of inventory losses and reverse logistics improvement opportunities.

---

## Own-Fleet Performance

| KPI | Reported Result |
|---|---:|
| Total Packages | 47,875 |
| Delivered Packages | 44,512 |
| Failed Packages | 2,888 |
| Failure Rate | 6.03% |
| Failed GMV | 3,625,249 |
| Failed Cost Exposure | 2,191,381 |

[View Finance Analytics Dashboard](./2.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

# Department 03 — Supply Chain, Operations & Logistics

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | Hourly hub workload and package events |
| Q2 | Inside Dhaka vs Outside Dhaka package volumes |
| Q3 | End-to-end forward logistics timeline |
| Q4 | Reverse logistics processing timeline |
| Q5 | Delivery rider performance |
| Q6 | January forecast totals and destination-hub allocation |
| Q7 | Days of supply, stockout risk and inventory health |

---

## Reverse Logistics Timeline

| Process | Average Duration |
|---|---:|
| Return Confirmation to QC Pass | 105.23 Hours |
| Return Confirmation to QC Rejection | 151.25 Hours |
| QC Pass to Seller Return | 44.95 Hours |
| QC Rejection to Customer Return | 146.40 Hours |

The results indicate opportunities to investigate processing delays within the reverse logistics workflow.

---

## January Forecast & Capacity Planning

| Forecast Metric | Estimated Volume |
|---|---:|
| Predicted Orders | 42,459 |
| Predicted Packages | 53,228.91 |
| Inside Dhaka Packages | 15,031.37 |
| Outside Dhaka Packages | 38,197.53 |
| Third-Party Logistics Packages | 36,456.90 |
| Own-Fleet Packages | 16,772.01 |

The forecast values represent estimates rather than completed transactions. Fractional package estimates can be rounded for operational planning.

---

## Inventory Health Analysis

Inventory health is evaluated using estimated days of supply.

| Inventory Classification | Project Rule |
|---|---|
| Stockout Risk | Positive historical sales and less than 10 days of supply |
| Overstock / Dead Stock | More than 120 days of supply, or positive stock with no recorded sales |
| Normal / Healthy | Remaining inventory records |

The dashboard indicates that Overstock / Dead Stock is the largest inventory classification under these rules.

The calculation uses an assumed 120-day historical demand period.

[View Supply Chain & Logistics Dashboard](./3.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

# Department 04 — Marketing & Market Operations

## Business Questions

| Question | Analytical Focus |
|---|---|
| Q1 | RFM customer segmentation |
| Q2 | Big November Hunt campaign cohort retention |
| Q3 | Telecom operator partnership analysis |
| Q4 | Weekly new vs repeat customers and demographic AOV |
| Q5 | Market basket category affinity |
| Q6 | Rejected-return risk screening |
| Q7 | Campaign promotional efficiency |

---

## RFM Customer Segmentation

Customers are classified using Recency, Frequency and Monetary scores.

The analysis uses NTILE(4) to assign individual scores between 1 and 4, with December 31, 2025 as the reference date.

| Segment | Customers | Customer Share | GMV | AOV |
|---|---:|---:|---:|---:|
| Champions | 14,825 | 23.36% | 83,228,910 | 1,291.05 |
| Loyal Customers | 14,046 | 22.13% | 35,632,691 | 1,526.09 |
| At Risk | 19,958 | 31.45% | 21,043,500 | 959.23 |
| Churned | 14,637 | 23.06% | 10,314,948 | 698.75 |
| **Total** | **63,466** | **100%** | **150,220,049** | — |

### RFM Scoring Rules

| Combined Score | Segment |
|---|---|
| 10–12 | Champions |
| 8–9 | Loyal Customers |
| 6–7 | At Risk |
| 3–5 | Churned |

These are behavioral segments derived from historical scores. The Churned label does not establish permanent customer loss.

---

## Campaign Cohort Analysis

### Big November Hunt

| Metric | Result |
|---|---:|
| Campaign Customers | 15,860 |
| Returning Customers | 3,592 |
| Observed Repeat Purchase Rate | 22.65% |

The analysis identifies campaign customers who placed additional orders on non-campaign dates after December 4, 2025.

This helps evaluate observed post-campaign purchasing behavior.

---

## Campaign Promotional Efficiency

| Campaign | GMV | Estimated Discount Cost | GMV-to-Discount Ratio |
|---|---:|---:|---:|
| Super September | 13,827,090 | 2,765,418 | 5.00x |
| October Splash | 17,343,412 | 3,877,954.40 | 4.47x |
| Year End Sales | 10,686,526 | 2,608,270.20 | 4.10x |
| Big November Hunt | 33,208,652 | 12,815,866.90 | 2.59x |

Super September achieved the highest GMV-to-discount ratio, while Big November Hunt generated the highest campaign GMV.

The ratio measures promotional efficiency based on estimated discount costs, not conventional advertising ROAS.

---

## Market Basket Analysis

| Category Pair | Pair Orders | Support | Lift |
|---|---:|---:|---:|
| Fashion + Lifestyle | 2,389 | 1.92% | 0.47 |
| Electronics + Lifestyle | 2,623 | 2.11% | 0.42 |
| FMCG + Lifestyle | 6,060 | 4.87% | 0.38 |

All displayed lift values are below 1, suggesting that these category pairs occur together less frequently than expected under independence.

Further analysis and controlled testing are necessary before recommending product bundles.

[View Marketing & Market Operations Dashboard](./4.Metabase%20-%20Shadow_Mart_project_Analysis.pdf)

---

## Key Business Insights

### Commercial Performance

FMCG is the largest category by reported GMV, while Consignment delivers a higher gross margin than Retail.

### Financial Performance

Campaign days generated substantial sales volume but recorded a negative modeled merchandise margin after discount costs.

### Operational Performance

Reverse logistics processing times and the elevated return rate in the SLA-breached group indicate opportunities for operational investigation.

### Inventory Management

The inventory classification shows substantial overstock exposure under the defined days-of-supply thresholds.

### Customer Value

Champions and Loyal Customers collectively account for approximately 79% of total GMV while representing approximately 45.49% of analyzed customers.

### Marketing Effectiveness

The Big November Hunt campaign generated the highest GMV among the four campaigns but had the lowest GMV-to-discount ratio.

---

## Business Recommendations

| Department | Recommended Action |
|---|---|
| Commercial | Monitor high-performing products and improve seller SLA compliance |
| Finance | Evaluate campaign discount structures and merchandise profitability |
| Supply Chain | Review hub capacity, reverse logistics delays and inventory allocation |
| Operations | Use forecast volumes to support staffing and delivery capacity planning |
| Marketing | Develop targeted customer retention and re-engagement campaigns |
| Management | Establish consistent KPI definitions across departments |

---

## Project Limitations

- The original raw datasets are not included in this repository. The reported numerical findings are based on the exported Metabase dashboards.
- GMV is calculated from quantity and selling price and should not automatically be interpreted as recognized accounting revenue.
- The regional COD analysis uses overall failed-order and failed-GMV risk as a proxy because a payment method field is unavailable.
- The campaign ROAS query measures GMV divided by estimated discounts rather than actual advertising expenditure.
- Telecom prefix classification returns only the Other category in the dashboard and requires validation of phone number formatting and operator mapping.
- QC-rejected returns indicate return quality exceptions, not confirmed customer fraud.
- Missing RTS or Pending timestamps require explicit handling before the comparison group can be treated as confirmed SLA compliance.
- The forecasting queries aggregate existing predictions and allocate them using historical hub shares; they do not train a forecasting model.
- The contribution margin calculation excludes several potential operating and fulfillment costs and is not a complete accounting profit and loss statement.
- The exported dashboards are static PDF reports.

Customer-level and rider-level information should be anonymized before public sharing if the underlying records represent real individuals.

---

## Repository Contents

| File | Description |
|---|---|
| [PostgreSQL Query Pack](./Shadow_Mart_27_Questions_PostgreSQL%202%20.sql) | SQL queries addressing 27 core business questions |
| [Dashboard 01](./1.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Commercial Analytics |
| [Dashboard 02](./2.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Finance Analytics |
| [Dashboard 03](./3.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Supply Chain, Operations & Logistics |
| [Dashboard 04](./4.Metabase%20-%20Shadow_Mart_project_Analysis.pdf) | Marketing & Market Operations |

---

## How to Run This Project

1. Set up a PostgreSQL database.
2. Obtain and import the corresponding Shadow Mart datasets.
3. Ensure all required table names, column names and data types match the SQL script.
4. Download the PostgreSQL query pack.
5. Execute the department-specific analytical queries individually.
6. Validate the KPI definitions and query results.
7. Connect PostgreSQL to Metabase.
8. Recreate the four departmental dashboards.

The underlying datasets are required to reproduce the complete analysis.

---

## Future Improvements

- Automated Data Quality Validation
- Executive KPI Dashboard
- Customer Lifetime Value Prediction
- Predictive Customer Churn Analysis
- Forecast Accuracy Evaluation
- Demand Forecasting Model Development
- Automated Merchant Risk Monitoring
- Inventory Optimization
- Advertising ROAS and Customer Acquisition Cost Analysis
- Automated Business Intelligence Reporting

---

## Skills Demonstrated

- Advanced PostgreSQL and SQL
- E-Commerce Business Analytics
- Commercial Analytics
- Financial Analytics
- Supply Chain Analytics
- Inventory Management Analytics
- Customer Segmentation
- Cohort Retention Analysis
- Market Basket Analysis
- Forecast Data Analysis
- Business Intelligence
- KPI Development
- Dashboard Development
- Business Data Storytelling
- Cross-Functional Problem Solving

---

## Conclusion

This capstone project demonstrates a comprehensive approach to solving cross-functional e-commerce business problems using PostgreSQL and Metabase.

By integrating commercial, financial, operational and marketing perspectives, the project highlights the ability to analyze interconnected business processes, define relevant KPIs, interpret analytical results and present actionable recommendations.

It represents a practical application of advanced SQL and business intelligence in supporting data-driven organizational decision-making.

---

## Author

**Junaed Bogdadi**

Data Analytics | Advanced SQL | Business Intelligence

[GitHub Profile](https://github.com/junaed-bogdadi)

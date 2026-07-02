QuickKart Analytics — Dark-Store Performance \& Unit Economics

Analyzing why a fast-growing 10-minute grocery delivery business is losing money — and what's actually driving it.

An end-to-end data analysis project using SQL (MySQL) for analysis, Excel for validation, and Power BI for the dashboard. Built on \~107K orders across 40 dark stores over 12 months.



The Business Question

QuickKart is a quick-commerce company: 10-minute grocery delivery from 40 small "dark stores" (warehouses with no walk-in customers). Framed from the perspective of a COO asking one question:



"We're growing — but are we growing profitably, and where are we quietly bleeding money?"



That question breaks into five:



Which dark stores are profitable, and which are losing money?

What's causing late deliveries, and where are they worst?

Does a bad first delivery make customers stop ordering?

Who are the most valuable customers, and do new customers come back?

Are discounts and coupons actually worth the money spent?





Key Findings

\#QuestionFinding1Store profitabilityAll 40 stores are unprofitable. Even the best store earns \~₹6.6L after goods + rider costs but owes ₹48–72L in annual rent. Rent — a fixed cost that doesn't scale with orders — is the structural killer. Company-wide: ₹82.7M revenue against a \~₹112.8M loss.2Delivery performanceLate deliveries are not store-driven (uniform 9.6–13.6% across stores). They spike at lunch/dinner rushes, but the dominant driver is weather: breach rate goes from \~11% baseline → 35% in light rain → 75.5% in heavy rain (n=3,053, robust sample).3First-delivery impactA late first delivery roughly doubles churn: 54% of those customers never return, vs 21% for on-time first deliveries. It also costs \~2 lifetime orders per customer (3.56 vs 5.60).4Customer valueRevenue is concentrated in repeat customers. One-time buyers are 25% of the base but \~5% of revenue; the top two tiers (Regular + Loyal) are \~54% of customers but \~80% of revenue.5Discount efficiencyCoupon users order 72% more and spend 67% more — but on tiny discounts (₹169 avg), suggesting correlation, not causation. Discounts are modest and not the profit leak. Rent is.

The connected story: Rain breaks the 10-minute promise → bad first deliveries churn customers before they mature into the repeat buyers who fund the business → while every store already can't cover its rent. Operations, customer behavior, and unit economics are one problem, not three.



Tools \& Skills Demonstrated



SQL (MySQL): multi-table joins, CTEs, conditional aggregation, customer segmentation, time-based joins (matching orders to hourly weather by city + hour), unit-economics modeling.

Data validation: independently reproduced the SQL customer segmentation in Excel pivot tables — counts matched exactly (5,045 / 4,097 / 8,835 / 1,842).

Data quality / rigor: verified referential integrity, caught and fixed a fan-out bug (joining line-items inflated order-level revenue; fixed by computing each metric at its own grain in separate CTEs and reconciling to the ₹82.7M control total), confirmed all stores were open the full period before trusting the profitability finding.

Power BI: executive dashboard with intentional color-coding (red = loss/danger, teal = healthy), KPI strip, and finding-led titles.





Repository Structure

quickkart-analytics/

├── data/raw/              # source CSVs (8 tables)

├── sql/

│   ├── 01\_schema.sql           # database schema

│   ├── 02\_load\_data.sql        # data loading

│   ├── 01\_data\_profiling.sql   # data quality \& validation checks

│   └── 02\_analysis.sql         # the 5 business questions + findings

├── excel/

│   └── q4\_validation.xlsx      # pivot-table cross-check of SQL

├── dashboard/

│   ├── data/                   # summary CSVs feeding the dashboard

│   └── quickkart\_dashboard.pbix

├── docs/

│   ├── learnings.md            # findings write-up per question

│   └── decisions-log.md        # judgment calls \& why

└── README.md



A Note on Method

Every finding in this project was validated before being trusted: totals reconciled against control figures, a second tool (Excel) used to confirm the primary tool (SQL), and confounding factors (store age, sample size, correlation vs. causation) explicitly checked and noted. The goal was not just to produce numbers, but to produce numbers that survive scrutiny.


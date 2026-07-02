QuickKart, a 10-min grocery delivery company, is unprofitable at every store — rent (a fixed cost) is the structural killer. Late deliveries, driven mainly by rain (75% breach), create bad first impressions that double customer churn — choking off the repeat customers who actually fund the business. Discounts are modest and not the leak. Core recommendation: fix the rent/volume equation and protect the first-delivery experience, especially in bad weather.



Entry 1 — Q1: Store Profitability



Question: Which dark stores are profitable once all direct costs (goods, riders, rent) are subtracted?

How: Built revenue, product cost, and rider cost as separate CTEs — each at its own grain — then subtracted annual rent (monthly ×12) from dark\_stores.

The catch I handled: Joining order\_items to get product cost fanned out (inflated) order-level revenue by repeating it per line item. Fixed by computing revenue in its own CTE from orders alone, then joining costs in. Verified revenue reconciled to ₹8.27 cr.

Checks: confirmed rents were realistic (₹4–6 lakh/mo); confirmed all 40 stores were open the full 12 months, so rent wasn't unfairly charged to new stores.

Finding: All 40 stores have negative contribution margin. Even the best (store 35) earns \~₹6.6 lakh after goods+riders but owes ₹48–72 lakh annual rent. Rent — a fixed cost that doesn't scale with orders — is the structural killer.



Entry 2 — Q2: Delivery / SLA Breaches



Question: What drives the 11.4% SLA breach rate, and where is it worst?

How: Sliced the breach rate (AVG(sla\_breached)\*100) three ways — by store, by hour, by weather — comparing each against the 11.4% baseline. Weather join was the tricky one: matched orders to the weather log on city + hour (no shared ID), truncating order timestamps to the hour.

Findings, layered:



By store: uniform (9.6–13.6%) → not location-driven.

By hour: spikes at lunch (12–1pm) and dinner (7–9pm) with volume → peak-capacity effect. Noticed 6pm vs 7pm have equal volume but very different breach rates → volume alone doesn't explain it.

By weather: the dominant driver. Clear ≈ baseline, light rain 35%, heavy rain 75.5% (n=3,053, solid sample). Rain makes a breach \~7× more likely and explains the 7pm spike (evening rain + dinner volume).





Q2 answer: Breaches are weather-driven, not store-driven; the 10-minute promise collapses in rain.



Entry 3 — Q3: Does a bad first delivery cost customers?



Question: Does a late first delivery make customers stop ordering?

How: Three CTEs — find each customer's first order (MIN(order\_timestamp)), attach whether that first order was late (sla\_breached), and count their lifetime orders. Then compared churn between the two groups.

Finding: First order late → 54% never return, avg 3.56 lifetime orders. First order on-time → 21% never return, avg 5.60 orders. A bad first delivery roughly 2.5× the churn rate and costs \~2 lifetime orders per customer.

Caveat I'd state: strong correlation, not proven causation — but large and operationally plausible.

Why it matters: links Q2→Q1 — rain-driven late deliveries silently churn customers and feed the profitability hole.



Entry 4 — Q4: Customer value \& segments



Question: Who are the valuable customers, and how is revenue distributed?

How: Bucketed customers by order frequency using CASE WHEN (One-time / Casual / Regular / Loyal), then measured headcount, avg spend, and total revenue per segment. (Chose CASE WHEN over NTILE deliberately — simpler and just as clear.)

Finding: One-time = 25% of customers but only \~5% of revenue (₹836 each). Regular (8,835 custs) drives \~60% of revenue (₹4.96 cr) — the engine. Loyal = highest value/person (₹9,457). Top two tiers = 54% of customers, \~80% of revenue.

Caveat I'd state: segments partly reflect customer age — brand-new customers haven't had time to become Loyal, so some "One-time" are just new, not churned.

Why it matters: connects to Q3 — a bad first delivery traps a potential ₹5,000+ customer at ₹836.



Entry 5 — Q5: Discount efficiency



Question: Are coupons/discounts worth the money?

How: Classified each customer as ever/never having used a coupon (MAX(CASE WHEN coupon\_code IS NOT NULL...)), then compared orders and spend between the groups.

Finding: Coupon users order 72% more (6.7 vs 3.9) and spend 67% more (₹5,566 vs ₹3,334) on just ₹169 avg discount.

Caveat I'd state: likely correlation, not causation — more orders means more coupon exposure, and ₹169 is too small to plausibly drive ₹2,000+ extra spend.

Takeaway: discount spend is modest and not the profit leak — rent (Q1) is.





Cross-validated Q4 segments in Excel: rebuilt the frequency segmentation with a pivot table (IF-formula tiers + Count of customer\_id). All four segment counts matched SQL exactly (5,045 / 4,097 / 8,835 / 1,842), confirming the SQL logic.


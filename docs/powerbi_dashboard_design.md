# Power BI Dashboard Design — Sales Performance

Four-page interactive report. Source: `data/sales_clean.csv` (+ `rfm_segments.csv`, `cohort_retention.csv`).

## Data model

- Fact table: `sales_clean` (one row per order line).
- Dimension: a **Date table** (`Calendar`) marked for time intelligence, related on `order_date`.
- Optional: a `Customer` dimension built from `rfm_segments.csv` related on `customer_id`.

## Page 1 — Executive Overview

- KPI cards: Total Revenue, Gross Margin %, AOV, Customers, Revenue per Customer, YoY Growth %.
- Line: Monthly revenue with a 3-month moving average.
- Column: Revenue by year with YoY labels.
- Map: Revenue by region.
- Slicers: Year, Channel, Category.

## Page 2 — Channel & Product Profitability

- 100% stacked bar: Revenue share by channel.
- Scatter: Revenue (x) vs Margin % (y) by category, bubble = units.
- Matrix: Channel × Category revenue heatmap.
- Bar: Top 15 products by revenue.

## Page 3 — Customer Segmentation (RFM)

- Treemap / bar: Revenue by RFM segment.
- Card: "$ at risk" from At-Risk high-value segment.
- Table: Segment, customers, revenue, avg customer value, revenue share.
- Scatter: Frequency vs Monetary, coloured by segment.

## Page 4 — Cohort Retention

- Matrix heatmap: Cohort (rows) × months-since-first-order (cols), values = % retained, conditional formatting.
- Line: Average retention curve across cohorts.
- Card: Month-1 and Month-6 average retention.

## Key DAX measures

```DAX
Total Revenue = SUM(sales_clean[revenue])
Gross Margin = SUM(sales_clean[gross_margin])
Gross Margin % = DIVIDE([Gross Margin], [Total Revenue])
AOV = DIVIDE([Total Revenue], DISTINCTCOUNT(sales_clean[order_id]))
Customers = DISTINCTCOUNT(sales_clean[customer_id])
Revenue per Customer = DIVIDE([Total Revenue], [Customers])

Revenue PY = CALCULATE([Total Revenue], DATEADD('Calendar'[Date], -1, YEAR))
YoY Growth % = DIVIDE([Total Revenue] - [Revenue PY], [Revenue PY])

Revenue 3M Avg =
AVERAGEX(DATESINPERIOD('Calendar'[Date], MAX('Calendar'[Date]), -3, MONTH), [Total Revenue])

Channel Revenue Share % =
DIVIDE([Total Revenue], CALCULATE([Total Revenue], ALL(sales_clean[channel])))
```

## Power Query notes

- Trim & proper-case `channel`; replace blank `region` with "Unknown".
- Remove zero-unit rows and discounts > 1.
- Set numeric/date types explicitly; create the `Calendar` table with `CALENDARAUTO()`.

# Sales Performance Analytics — Northwind Outfitters

An advanced, end-to-end analysis of an omnichannel retailer's sales: KPIs, growth trend, channel and category profitability, **RFM customer segmentation**, and **cohort retention**. Designed to mirror a commercial analytics engagement and to demonstrate professional-level analytical depth.

> **Stack:** Python (pandas, NumPy, Matplotlib) · SQL (PostgreSQL, window functions) · Power BI
> **Role:** Business/Data Analyst
> **Data:** 5,274 cleaned orders · 1,599 customers · 5 categories · 4 channels (2023–2025)

---

## 1. Business case

Northwind Outfitters (fictional outdoor-gear retailer) has grown fast across four channels — Online, Retail Store, Marketplace, and B2B Wholesale. Leadership has revenue dashboards but no clear read on **where profit actually comes from, which customers drive it, and whether newly acquired customers stick around.** The CFO and Head of Commercial need a single analysis that connects growth, profitability, and retention.

## 2. Objectives

- Build a trustworthy KPI baseline (revenue, margin, AOV, revenue/customer, orders/customer).
- Quantify growth and seasonality (YoY, MoM, Q4 lift).
- Compare channels and categories on **revenue and margin**, not revenue alone.
- Segment customers (RFM) to find where revenue concentrates and what's at risk.
- Run cohort retention to see whether acquisition quality is improving.
- Convert findings into commercial recommendations with a clear retention focus.

## 3. Data quality assessment

The raw file (`data/sales_orders.csv`, 5,341 rows) was profiled before analysis:

| Issue | Count | Treatment |
|---|---|---|
| Exact duplicate orders | 25 | Removed |
| Missing `region` | 214 | Filled `Unknown` |
| Missing `revenue` | 30 | Rows dropped (cannot analyse) |
| Zero-unit orders | 12 | Removed (anomalies) |
| Impossible discount (>100%) | 8 | Coerced to null → median imputed |
| Inconsistent channel casing | ~160 | Standardised |
| Missing `sales_rep` | 3,218 | **Expected** — Online/Marketplace have no rep; left null |

Result: **5,341 → 5,274 clean rows.** Full field reference in [`docs/data_dictionary.md`](docs/data_dictionary.md).

## 4. Headline KPIs

| KPI | Value |
|---|---|
| Total revenue | **$1.66M** |
| Gross margin | $745K (**44.8%**) |
| Orders / Customers | 5,274 / 1,599 |
| Average order value | **$315** |
| Revenue per customer | $1,040 |
| Orders per customer | 3.3 |

## 5. Trend analysis

Revenue scaled from **$126K (2023) → $467K (2024, +271%) → $1.07M (2025, +130%)** — a high-growth period off a small 2023 base. Monthly revenue shows a consistent **Q4 lift** (Nov–Dec) and a summer bump in Equipment/Footwear, confirming seasonality the merchandising team can plan against.

## 6. Channel & category profitability

| Channel | Orders | Revenue | Share | AOV | Margin % |
|---|---|---|---|---|---|
| B2B Wholesale | 693 | $1.29M | **77.6%** | $1,861 | ~40% |
| Online | 2,376 | $198K | 11.9% | $83 | — |
| Retail Store | 1,404 | $109K | 6.5% | $77 | — |
| Marketplace | 801 | $67K | 4.0% | $83 | — |

**The defining insight:** B2B Wholesale is just 13% of orders but **~78% of revenue.** Online/Retail/Marketplace drive customer *volume* and brand reach but contribute a small slice of revenue. The business is, financially, a B2B company with a DTC front end.

By category, **Equipment** leads revenue ($742K) but at the **lowest margin (38%)**, while **Accessories** carry the **highest margin (60%)** on modest revenue — a clear margin-mix opportunity.

## 7. Customer segmentation (RFM)

| Segment | Customers | Revenue | Revenue share |
|---|---|---|---|
| Champions | 381 | $757K | **45.5%** |
| Loyal | 322 | $409K | 24.6% |
| Needs Attention | 246 | $166K | 10.0% |
| At Risk (high value) | 123 | $156K | 9.4% |
| Hibernating | 383 | $141K | 8.5% |
| New / Promising | 144 | $34K | 2.0% |

**~44% of customers (Champions + Loyal) generate ~70% of revenue.** Meanwhile **123 high-value customers are lapsing — $156K of revenue at risk** that targeted retention could defend.


## 8. Cohort retention

Monthly acquisition cohorts show **first-month repeat at ~17%, settling to ~15% by month 6.** Most churn happens immediately after the first order, then a loyal core stabilises — typical for retail, and a signal that **onboarding/second-purchase nudges** are the highest-leverage retention play.


## 9. Recommendations

1. **Protect and grow B2B.** It is the revenue engine; assign dedicated account management and a B2B-specific retention motion. A small B2B churn reduction dwarfs DTC gains in dollar terms.
2. **Win back the 123 At-Risk high-value customers** ($156K at stake) with a targeted re-engagement campaign before they hibernate.
3. **Shift mix toward high-margin Accessories** through bundling and cross-sell at checkout, lifting blended margin without new traffic.
4. **Fix the second-purchase gap.** Retention is decided in month 1 — invest in post-purchase onboarding and a timed second-order offer.
5. **Plan inventory around the confirmed Q4 + summer-Equipment seasonality.**

## 10. Executive presentation

A board-ready narrative (situation → findings → actions → impact) is in [`docs/executive_presentation.md`](docs/executive_presentation.md), structured for a 6–8 slide deck.

## 11. Power BI dashboard

A four-page interactive design (Executive Overview, Channel & Product Profitability, Customer Segmentation, Cohort Retention) with DAX measures is specified in [`docs/powerbi_dashboard_design.md`](docs/powerbi_dashboard_design.md).

## 12. Repository structure

```
02_sales_performance_analytics/
├── data/
│   ├── sales_orders.csv          # raw (with quality issues)
│   ├── sales_clean.csv           # analysis-ready
│   ├── rfm_segments.csv          # per-customer RFM output
│   └── cohort_retention.csv      # cohort retention matrix
├── sql/
│   ├── 01_schema.sql
│   ├── 02_kpi_and_trend.sql
│   └── 03_segmentation_and_cohort.sql
├── src/
│   ├── generate_dataset.py
│   └── analysis.ipynb               # QA, cleaning, KPIs, RFM, cohort, charts
├── docs/
│   ├── data_dictionary.md
│   ├── executive_presentation.md
│   ├── powerbi_dashboard_design.md
└── README.md
```

## 13. How to run

### Option A: Run Interactively in Your Web Browser (Recommended)
You can run individual code sections and view the interactive charts instantly without installing anything locally:

[![Open In Colab](https://google.com)](https://github.com/heryttage/sales_performance_analytics/blob/main/src/analysis.ipynb)

---

### Option B: Run Locally on Your Machine
If you prefer to download and run the project locally, open your terminal and run the following commands:

```bash
# 1. Install necessary dependencies
pip install pandas numpy matplotlib notebook

# 2. Generate the underlying dataset 
python src/generate_dataset.py       # creates data/recruitment_applications.csv

# 3. Open and run the interactive notebook
jupyter notebook src/analysis.ipynb   # launches interface to execute cells and view charts

# SQL: load data/recruitment_clean.csv then run sql/02_analysis_queries.sql
```

---

*Synthetic data generated. Northwind Outfitters is fictional.*

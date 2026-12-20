# Sales Performance Analytics

**Where does a retailer's profit really come from, and which customers keep coming back?**

![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white) ![SQL](https://img.shields.io/badge/SQL-4479A1?logo=postgresql&logoColor=white) ![pandas](https://img.shields.io/badge/pandas-150458?logo=pandas&logoColor=white) ![Power BI](https://img.shields.io/badge/Power%20BI%20(design)-F2C811?logo=powerbi&logoColor=black)

> Synthetic data for a fictional outdoor-gear retailer (Northwind Outfitters). No real customer information.

---

## The short version

**The problem.** Northwind sells through four channels (Online, Retail Store, Marketplace, B2B Wholesale). Leadership has revenue dashboards but can't see where **profit** comes from, which customers drive it, or whether new customers stay.

**What I did.** Cleaned 5,341 raw orders down to 5,274, then analysed sales growth, channel and product profitability, customer segments (RFM) and customer retention over time (2023-2025).

**What I found**

- **Revenue $1.66M** at a **44.8%** gross margin. Revenue grew from $126K (2023) to $467K (2024) to $1.07M (2025), with a peak every Q4.
- **B2B Wholesale is 13% of orders but about 78% of revenue.** The business is really a B2B company with a consumer-facing front end.
- **Customer segments:** Champions and Loyal customers are 44% of customers but about **70% of revenue**.
- **123 high-value customers are drifting away**, putting **$156K** of revenue at risk.
- **Equipment** earns the most revenue but the lowest margin (38%). **Accessories** have the highest margin (60%).
- Only about **17%** of customers buy again in their first month, and about 15% are still buying by month 6. Most customers are lost right after the first order.

**What I'd recommend**

1. Protect and grow B2B with dedicated account management.
2. Win back the 123 at-risk customers before they go quiet.
3. Push high-margin Accessories through bundles and checkout cross-sell.
4. Fix the second-purchase gap with a post-purchase follow-up and a timed second-order offer.
5. Plan stock around the Q4 and summer-Equipment peaks.

---

## Results at a glance

| Channel | Orders | Revenue | Share of revenue | Avg. order |
|---|---|---|---|---|
| **B2B Wholesale** | 693 | $1.29M | **77.6%** | $1,861 |
| Online | 2,376 | $198K | 11.9% | $83 |
| Retail Store | 1,404 | $109K | 6.5% | $77 |
| Marketplace | 801 | $67K | 4.0% | $83 |

| Customer segment | Customers | Share of revenue |
|---|---|---|
| Champions | 381 | 45.5% |
| Loyal | 322 | 24.6% |
| Needs Attention | 246 | 10.0% |
| At Risk (high value) | 123 | 9.4% |
| Hibernating | 383 | 8.5% |
| New / Promising | 144 | 2.0% |

Other KPIs: average order $315, revenue per customer $1,040, 3.3 orders per customer.

---

## For technical readers

- **Stack:** Python (pandas, NumPy, Matplotlib), SQL (PostgreSQL, window functions), Power BI design.
- **Data quality:** removed 25 duplicate orders, 30 rows with no revenue and 12 zero-unit orders. Fixed 8 impossible discounts (over 100%) with the median, labelled 214 missing regions "Unknown" and standardised channel text. Missing sales rep is expected for Online and Marketplace orders, so it was left empty.
- **Analysis:** KPI baseline, year-on-year and month-on-month trend, seasonality, channel and category margins, RFM segmentation, monthly acquisition-cohort retention.
- **SQL:** schema, KPI and trend queries, segmentation and cohort queries (three files in [sql/](sql/)).
- **Dashboard:** a 4-page Power BI design with DAX measures (Executive Overview, Channel and Product Profitability, Customer Segmentation, Cohort Retention). It is a written spec, not a built report.

---

## Explore the project

| What | Where |
|---|---|
| Full analysis notebook | [src/analysis.ipynb](src/analysis.ipynb) |
| Board-style summary (6-8 slides) | [docs/executive_presentation.md](docs/executive_presentation.md) |
| Power BI dashboard design | [docs/powerbi_dashboard_design.md](docs/powerbi_dashboard_design.md) |
| SQL scripts | [sql/](sql/) |
| Column definitions | [docs/data_dictionary.md](docs/data_dictionary.md) |
| Customer segments and cohort tables | [data/rfm_segments.csv](data/rfm_segments.csv), [data/cohort_retention.csv](data/cohort_retention.csv) |

## Run it

**No install:** [![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/heryttage/sales_performance_analytics/blob/main/src/analysis.ipynb)

**On your machine:**

~~~bash
pip install pandas numpy matplotlib notebook
python src/generate_dataset.py      # optional: the data is already in data/
jupyter notebook src/analysis.ipynb
~~~

For the SQL, load `data/sales_clean.csv` using `sql/01_schema.sql`, then run `sql/02_kpi_and_trend.sql` and `sql/03_segmentation_and_cohort.sql`.

---

*Built by Charles Kobina Ofosu. More projects: [Recruitment Funnel Analytics](https://github.com/heryttage/recruitment_analytics) | [Marketing Campaign Prediction](https://github.com/heryttage/marketing_campaign_prediction)*

# Data Dictionary — Sales Orders

One row = one order line for Northwind Outfitters.

| Field | Type | Description | Example / Values |
|---|---|---|---|
| `order_id` | string | Unique order key (primary key) | ORD-500231 |
| `customer_id` | string | Customer identifier (repeats across orders) | CUST-30412 |
| `order_date` | date | Date the order was placed | 2024-11-08 |
| `channel` | string | Sales channel | Online, Retail Store, Marketplace, B2B Wholesale |
| `region` | string | Sales region | North, South, East, West, Central, Unknown |
| `country` | string | Country mapped from region | USA-East, Canada, Mexico |
| `category` | string | Product category | Apparel, Footwear, Equipment, Accessories, Nutrition |
| `product` | string | Product name | Trail Runner, 2P Tent |
| `units` | int | Quantity ordered (B2B orders are bulk) | 3 |
| `unit_price` | numeric | Price per unit (USD) | 70.00 |
| `discount_pct` | numeric | Discount applied (0–0.2) | 0.10 |
| `revenue` | numeric | Net revenue after discount & seasonality (USD) | 189.00 |
| `cost` | numeric | Cost of goods for the line (USD) | 117.18 |
| `sales_rep` | string | Rep who handled the order (null for Online/Marketplace) | K. Adusei |
| `payment_method` | string | Payment type | Card, PayPal, Bank Transfer, Gift Card, BNPL |
| `customer_tier` | string | Pre-assigned value tier | High, Mid, Low |
| `gross_margin` | numeric | revenue − cost (derived in cleaning) | 71.82 |

## Derived analysis outputs

- `data/rfm_segments.csv` — per-customer recency, frequency, monetary, R/F/M scores, and assigned segment.
- `data/cohort_retention.csv` — acquisition-cohort retention matrix (% active by months since first order).

## Known raw-data issues (resolved in cleaning)

25 duplicate orders; 214 missing regions; 30 missing revenue values; 12 zero-unit orders; 8 impossible discounts (>100%); mixed-case channel labels. `sales_rep` nulls for Online/Marketplace are expected, not errors.

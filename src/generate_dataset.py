"""
Sales Performance Analytics - synthetic dataset generator
Company (fictional): Northwind Outfitters - omnichannel retailer
Generates a customer base with realistic repeat-purchase behaviour so that
cohort, RFM segmentation and trend analyses are all meaningful.

Run:  python src/generate_dataset.py
Output: data/sales_orders.csv  (~6,000 order rows)
"""
import numpy as np, pandas as pd
from datetime import datetime, timedelta

RNG = np.random.default_rng(2024)
START = datetime(2023, 1, 1)
END   = datetime(2025, 12, 31)
N_CUST = 1600

channels = ["Online", "Retail Store", "Marketplace", "B2B Wholesale"]
channel_w = [0.46, 0.27, 0.15, 0.12]
regions = ["North", "South", "East", "West", "Central"]
region_w = [0.24, 0.21, 0.19, 0.20, 0.16]
countries = {"North":"Canada","South":"Mexico","East":"USA-East","West":"USA-West","Central":"USA-Central"}

categories = {
    "Apparel":     {"w":0.30, "price":(25, 12),  "margin":0.55},
    "Footwear":    {"w":0.22, "price":(70, 30),  "margin":0.48},
    "Equipment":   {"w":0.20, "price":(120, 60), "margin":0.38},
    "Accessories": {"w":0.18, "price":(18, 8),   "margin":0.60},
    "Nutrition":   {"w":0.10, "price":(35, 15),  "margin":0.42},
}
cat_names = list(categories); cat_w = np.array([categories[c]["w"] for c in cat_names]); cat_w/=cat_w.sum()
products = {
    "Apparel": ["Trail Jacket","Base Layer Top","Hiking Pants","Fleece Pullover","Rain Shell"],
    "Footwear": ["Trail Runner","Hiking Boot","Approach Shoe","Trekking Sandal"],
    "Equipment": ["2P Tent","Sleeping Bag","Trekking Poles","Backpack 45L","Camp Stove"],
    "Accessories": ["Wool Socks","Beanie","Water Bottle","Headlamp","Gloves"],
    "Nutrition": ["Energy Gel Box","Protein Bar 12pk","Electrolyte Mix"],
}
reps = ["K. Adusei","L. Mensa","M. Darko","N. Quaye","O. Bonsu","P. Asante","Q. Frimpong"]
pay = ["Card","PayPal","Bank Transfer","Gift Card","Buy-Now-Pay-Later"]

# Build a customer base with acquisition dates skewed toward recent growth,
# a per-customer purchase frequency and a value tier (drives repeat behaviour).
acq_days = (END - timedelta(days=30) - START).days
cust = []
for c in range(N_CUST):
    # acquisitions spread across the window with a mild upward (growth) tilt
    u = RNG.beta(1.25, 1.55)
    acq = START + timedelta(days=int(u*acq_days))
    tier = RNG.choice(["High","Mid","Low"], p=[0.18,0.42,0.40])
    base_freq = {"High":7.5,"Mid":3.2,"Low":1.4}[tier]
    home_region = RNG.choice(regions, p=region_w)
    pref_channel = RNG.choice(channels, p=channel_w)
    cust.append((f"CUST-{30000+c}", acq, tier, base_freq, home_region, pref_channel))

rows = []
oid = 500000
for cid, acq, tier, base_freq, home_region, pref_channel in cust:
    n_orders = max(1, int(RNG.poisson(base_freq)))
    # spread orders between acquisition and END
    span = max(15, (END - acq).days)
    order_offsets = sorted(RNG.integers(0, span, size=n_orders))
    for off in order_offsets:
        odate = acq + timedelta(days=int(off))
        if odate > END: continue
        # channel mostly preferred, sometimes other
        channel = pref_channel if RNG.random() < 0.7 else RNG.choice(channels, p=channel_w)
        region = home_region
        cat = RNG.choice(cat_names, p=cat_w)
        prod = RNG.choice(products[cat])
        pmu, psd = categories[cat]["price"]
        unit_price = round(max(5, RNG.normal(pmu, psd)), 2)
        units = int(RNG.choice([1,1,1,2,2,3,4], p=[0.40,0.18,0.12,0.13,0.08,0.06,0.03]))
        if channel == "B2B Wholesale":
            units *= int(RNG.integers(5, 40))
        # seasonality: Q4 lift, summer lift for equipment
        month = odate.month
        seas = 1.0
        if month in (11,12): seas += 0.35
        if month in (6,7,8) and cat in ("Equipment","Footwear"): seas += 0.18
        disc = round(float(RNG.choice([0,0,0,0.05,0.1,0.15,0.2],
                     p=[0.5,0.0,0.12,0.14,0.12,0.08,0.04])),2)
        gross = unit_price * units * seas
        revenue = round(gross * (1-disc), 2)
        margin_rate = categories[cat]["margin"]
        cost = round(revenue * (1-margin_rate), 2)
        rep = RNG.choice(reps) if channel in ("Retail Store","B2B Wholesale") else None
        rows.append([f"ORD-{oid}", cid, odate.date().isoformat(), channel, region,
                     countries[region], cat, prod, units, unit_price, disc, revenue, cost,
                     rep, RNG.choice(pay), tier])
        oid += 1

cols = ["order_id","customer_id","order_date","channel","region","country","category",
        "product","units","unit_price","discount_pct","revenue","cost","sales_rep",
        "payment_method","customer_tier"]
df = pd.DataFrame(rows, columns=cols)

# ---- inject data-quality issues for the assessment chapter ----
df = pd.concat([df, df.sample(35, random_state=1)], ignore_index=True)          # dup orders
df.loc[df.sample(frac=0.03, random_state=2).index, "channel"] = df["channel"].str.upper()
df.loc[df.sample(frac=0.04, random_state=3).index, "region"] = np.nan           # missing region
df.loc[df.sample(30, random_state=4).index, "revenue"] = np.nan                 # missing revenue
df.loc[df.sample(12, random_state=5).index, "units"] = 0                        # zero-unit anomalies
df.loc[df.sample(8, random_state=6).index, "discount_pct"] = 1.5               # impossible discount
df = df.sample(frac=1, random_state=42).reset_index(drop=True)

df.to_csv("data/sales_orders.csv", index=False)
print(f"Wrote data/sales_orders.csv: {len(df)} rows, {df.shape[1]} cols, "
      f"{df['customer_id'].nunique()} customers")
print(f"Revenue total (raw): ${df['revenue'].sum():,.0f}")

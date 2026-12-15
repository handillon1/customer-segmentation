# Customer Segmentation — Online Retail RFM Analysis

End-to-end unsupervised learning project segmenting 5,852 customers of a UK-based online retailer using **RFM (Recency, Frequency, Monetary)** features and **K-Means clustering**. Data flows from raw Excel workbook → CSV → PostgreSQL → Python (scikit-learn) → Tableau dashboard.

**[View the interactive Tableau dashboard →](https://public.tableau.com/views/CustomerSegmentation-OnlineRetailRFMK-Means/Dashboard1)**
![Champions are 21% of customers but 74% of revenue](images/segment_share.png)

---

## Business Question

> Which customers drive the most revenue, and how can the business prioritize retention vs. reactivation efforts across distinct customer types?

## Headline Findings

- **The top 21% of customers (Champions) generate 74.0% of total revenue** — a Pareto distribution.
- **33% of the customer base (Lost) contributes only 3.6% of revenue** — predominantly one-time buyers from over a year ago.
- Four segments with distinct buying patterns: **Champions**, **At Risk**, **New / Promising**, and **Lost**.
- Separation is moderate (silhouette 0.372). I chose k=4 over k=2, which scored higher (0.441), because four groups map to four different marketing actions.

| Segment | Customers | % of Base | % of Revenue | Avg Recency (days) | Avg Frequency | Avg Monetary (£) |
|---|---|---|---|---|---|---|
| Champions | 1,224 | 20.9% | **74.0%** | 29 | 18.8 | 10,322 |
| At Risk | 1,433 | 24.5% | 16.4% | 231 | 5.0 | 1,958 |
| New / Promising | 1,244 | 21.3% | 5.9% | 29 | 3.0 | 814 |
| Lost | 1,951 | 33.3% | 3.6% | 396 | 1.4 | 316 |

## Recommendations

- **Champions (21% of customers, 74% of revenue): protect them.** Loyalty perks, early access to new products and dedicated service for the largest buyers. Flag any Champion whose time since last order grows well past their usual cycle; that's the early warning before they become At Risk.
- **At Risk (24.5% of customers, 16.4% of revenue): the main win-back target.** They averaged ~5 orders and ~£1,958 in spend but haven't bought in ~7 months. Personalized win-back offers based on past purchases are worth more here than anywhere else, because these customers have already proven their value.
- **New / Promising (21.3% of customers, 5.9% of revenue): get the next order.** Recent buyers with ~3 orders so far. Onboarding emails, second- and third-order incentives and product recommendations move them toward Champions.
- **Lost (33.3% of customers, 3.6% of revenue): spend as little as possible.** 69% bought only once, and the average last purchase was over a year ago. Run one low-cost reactivation campaign, then stop paid marketing to customers who don't respond.

## Limitations and Next Steps

- **The segments describe the past; they don't predict it.** I haven't yet tested whether At Risk customers actually stop buying. Next step: segment on 2009–10 data only and check how each segment behaves in 2010–11.
- **K-Means assumptions.** It favors compact, similar-sized clusters, and a silhouette score of 0.372 means moderate separation, so customers near a boundary could reasonably fall in either neighboring segment. Comparing against a Gaussian mixture model or simple RFM quintile scoring would show how stable the groups are.
- **One snapshot in time.** Recency is measured from the last date in the data (Dec 2011). Segments shift as customers buy or lapse, so in practice they'd need refreshing on a schedule.
- **Revenue, not profit.** There's no margin or cost data, and no customer lifetime value projection.
- **Duplicates were judged, not confirmed.** About 26K exact-duplicate lines (2.1% of revenue) were removed as likely logging errors. Timestamps only go to the minute, so some could be real repeat entries; keeping them moves Champions' revenue share from 74.0% to 74.5%.

## Tools and Stack

- **PostgreSQL 18** (pgAdmin 4) — data warehousing, cleaning, and RFM feature engineering via SQL
- **Python 3 / Conda** — pandas, NumPy, scikit-learn, matplotlib, seaborn, SQLAlchemy
- **Tableau Public** — interactive dashboard with KPI tiles, segment breakdowns, RFM scatter plot, and choropleth map
- **Git / GitHub** — version control and portfolio publication

## Dataset

[UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) — transactions from a UK-based online gift retailer between 01/12/2009 and 09/12/2011. Approximately 1 million transaction line items across two years.

## Methodology

1. **Schema design** — Built `raw` and `analytics` schemas in PostgreSQL; loaded both yearly CSVs into `raw.transactions` via `COPY`.
2. **Data cleaning** — Built `analytics.clean_transactions` view excluding cancellations (invoices starting with `C`), null customer IDs, non-positive quantities/prices, non-product stock codes (POST, BANK CHARGES, ADJUST, TEST001, etc.), and exact duplicate rows (~26K lines, 2.1% of revenue).
3. **RFM feature engineering** — Built `analytics.customer_rfm` table with one row per customer including recency, frequency, monetary, average order value, and first/last purchase dates.
4. **EDA** — Examined distributions; confirmed expected right-skew in monetary and frequency. Applied `log1p` transformation prior to clustering.
5. **Outlier handling** — Capped features at the 1st and 99th percentile to limit influence of extreme wholesale customers on the K-Means centroids.
6. **Scaling** — `StandardScaler` to mean=0, std=1 across the three log-transformed RFM features.
7. **Cluster selection** — Combined elbow method (inertia) and silhouette analysis across k=2..10. Selected **k=4**: k=2 had the highest silhouette (0.441) but two groups are too coarse to act on; k=4 is a local silhouette peak (0.372) at the elbow.
8. **Final model** — `KMeans(n_clusters=4, random_state=42, n_init=10)`. Clusters are named by rule from their RFM profiles (highest spend → Champions, longest since last purchase → Lost), so names stay correct if cluster numbering changes.
9. **Persistence** — Wrote labeled segments back to PostgreSQL as `analytics.customer_segments` and exported CSV for Tableau.
10. **Visualization** — Tableau dashboard with KPI summary, revenue and customer-count breakdown by segment, RFM scatter plot, and geographic distribution.
![Elbow method and silhouette scores for k=2 to 10](images/k_selection.png)

## Project Structure

```
customer-segmentation/
├── README.md
├── LICENSE
├── requirements.txt
├── .gitignore
├── sql/
│   ├── 01_create_schema.sql       # raw + analytics schemas, raw.transactions table
│   ├── 02_load_data.sql           # COPY both yearly CSVs into raw.transactions
│   ├── 03_eda.sql                 # data checks: nulls, cancellations, duplicates, non-product codes
│   ├── 04_clean_transactions.sql  # analytics.clean_transactions view (deduplicated)
│   └── 05_customer_rfm.sql        # analytics.customer_rfm table
├── notebooks/
│   └── customer_segmentation.ipynb               # EDA, scaling, K-Means, segment labeling
├── dashboard/
│   └── customer_segmentation_dashboard.twbx   # Tableau workbook
├── images/                        # charts used in this README
├── data/                          # (gitignored) raw + processed CSVs
├── .env                           # (gitignored) PG_PASSWORD
├── .env.example                   # template for .env
├── scripts/
│   └── prepare_data.py            # UCI .xlsx -> two CSVs for loading
```

## How to Reproduce

### Prerequisites
- Python 3.11+
- PostgreSQL 16 or newer (includes psql)
- Tableau Public (optional, to open the dashboard workbook)

### Steps
1. **Get the data.** Download [UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), unzip it, and put `online_retail_II.xlsx` in a `data/` folder in the project root.
2. **Set up Python:**
   ```
   python -m venv .venv
   .venv\Scripts\activate        # Windows (macOS/Linux: source .venv/bin/activate)
   pip install -r requirements.txt
   ```
3. **Convert the workbook to CSVs:** `python scripts/prepare_data.py`
4. **Build the database** from the project root (psql will ask for your postgres password):
   ```
   createdb -U postgres retail
   psql -U postgres -d retail -f sql/01_create_schema.sql -f sql/02_load_data.sql -f sql/04_clean_transactions.sql -f sql/05_customer_rfm.sql
   ```
   On Windows, if `psql` isn't recognized, it's in `C:\Program Files\PostgreSQL\<version>\bin`. `sql/03_eda.sql` holds the data-quality checks; run its queries one at a time to see them.
5. **Add your password:** copy `.env.example` to `.env` and set `PG_PASSWORD`.
6. **Run the notebook:** open `notebooks/customer_segmentation.ipynb` and run all cells. It writes `analytics.customer_segments` to PostgreSQL and `data/customer_segments.csv`.
7. **Dashboard (optional):** open `dashboard/customer_segmentation_dashboard.twbx` in Tableau Public, or use the [live version](https://public.tableau.com/views/CustomerSegmentation-OnlineRetailRFMK-Means/Dashboard1).

## Dashboard Preview

![Tableau dashboard with KPIs, revenue and customers by segment, an RFM scatter plot and a customer map](images/dashboard.png)

**[Open the interactive version on Tableau Public →](https://public.tableau.com/views/CustomerSegmentation-OnlineRetailRFMK-Means/Dashboard1)** Clicking any segment bar filters the whole dashboard to that segment's customers.

## Author

**Dillon Han** — [GitHub](https://github.com/handillon1)
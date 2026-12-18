# E-Commerce Retention Analytics (Olist)

**Only 3% of Olist's 96,096 customers ever place a second order, and a late delivery cuts the average review score from 4.29 to 2.27.**

An end-to-end customer analytics project on about 100,000 real Brazilian e-commerce orders, using PostgreSQL, dbt, Python and Metabase: raw CSVs → tested star schema → RFM segments, cohorts and statistics → dashboard and findings memo.

![Olist customer health dashboard](docs/dashboard.png)

[Full dashboard as PDF](docs/dashboard.pdf) · [Findings memo](docs/findings_memo.md) · [Analysis notebook](notebooks/01_customer_value_and_delivery.ipynb)

---

## Business questions and answers

| # | Question | Answer |
|---|---|---|
| 1 | How do revenue, order count and average order value develop month by month? | Strong growth through 2017, a Black Friday peak in Nov 2017, then a plateau of about 6,000–7,000 orders a month in 2018. Delivered revenue: BRL 13.2M, AOV BRL 137.04. |
| 2 | How many customers come back for a second order, and how fast do cohorts drop off? | Only **3.0%** of customers order more than once. Month-1 retention is below 1% in every cohort. |
| 3 | Which RFM segments are worth targeting, and how big is each? | **Lapsed high spenders** (10,354 customers, BRL 4.1M) and **new high spenders** (6,899, BRL 2.8M) are the best targets for second-purchase campaigns. |
| 4 | Do late deliveries lower review scores, and by how much? | Yes. Late orders average **2.27** vs **4.29** on time; 53.7% of late orders get 1 star (Mann-Whitney U, p < 0.001, effect size 0.82). |
| 5 | Which categories and states drive revenue and late deliveries? | Health & beauty, watches & gifts, and bed/bath/table lead revenue. North and Northeast states such as AL (21.4%) and MA (17.5%) are late far above the 6.8% national average. |

**What a better repeat rate is worth:** 2 more percentage points of customers placing one extra order ≈ **BRL 256,000** extra revenue over the period.

---

## Architecture

```
Kaggle CSVs ──► Python loader ──► PostgreSQL (raw) ──► dbt staging ──► dbt marts (star schema) ──► dbt analysis
                                                                                    │
                                                         Jupyter (stats, CLV) ◄─────┼─────► Metabase dashboard
```

| Layer | Tool |
|---|---|
| Storage | PostgreSQL 16 (Docker, port 5433) |
| Load | Python, pandas, SQLAlchemy (`scripts/load_raw.py`, idempotent) |
| Transform and test | dbt-core with dbt-postgres |
| Statistics | Jupyter, pandas, scipy |
| Dashboard | Metabase (Docker, port 3000) |
| Environment | uv, Docker Compose |

## Data model

| Model | Grain (one row = …) |
|---|---|
| `fct_orders` | one order |
| `fct_order_items` | one item in an order |
| `dim_customers` | one real customer (`customer_unique_id`) |
| `dim_products` | one product |
| `dim_sellers` | one seller |
| `customer_rfm` | one customer with R, F, M scores and segment |
| `cohort_retention` | one first-order month × months since first order |
| `monthly_kpis` | one month |
| `category_performance` | one product category |
| `state_delivery` | one customer state |

The models are covered by dbt tests: `unique`, `not_null`, `relationships`, accepted values, plus a custom check that payments match item values.

## Key decisions

- **`customer_unique_id` instead of `customer_id`.** Olist creates a new `customer_id` for every order. Using it would show 99,441 customers and zero repeat buyers; the real number is 96,096 customers.
- **Pre-aggregate child tables before joining.** One order can have several items and several payments. Joining them directly multiplies rows and inflates revenue, so items and payments are summed per order first.
- **Fixed frequency bands in RFM.** With 97% one-time buyers, quintiles on frequency break down, so frequency uses fixed bands (1 order vs 2+).
- **Mann-Whitney U instead of a t-test.** Review scores are 1–5 and far from normal, so a non-parametric test is used.
- **Payment check as a warning, not an error.** 169 orders have payments that differ from item value plus freight (vouchers, instalment interest). They are flagged and documented rather than dropped.

![Review score vs delivery timing](docs/review_vs_delivery.png)

## How to run it

```bash
# 1. Download the Olist dataset from Kaggle and unzip the 9 CSVs into data/raw/
cp .env.example .env
docker compose up -d                       # PostgreSQL + Metabase
uv sync
uv run python scripts/load_raw.py          # load CSVs into schema raw
make dbt cmd=build                         # run and test all dbt models
uv run jupyter lab                         # open the notebook
# Metabase: http://localhost:3000
```

## Repository layout

```
├── scripts/load_raw.py      # CSV → PostgreSQL raw schema
├── dbt/                     # staging, marts, analysis models and tests
├── notebooks/               # CLV, what-if and Mann-Whitney analysis
├── docs/                    # dashboard, findings memo, notes, charts
├── tests/                   # pytest for the loader
├── docker-compose.yml
└── Makefile
```

## Limitations

- The dataset is a sample of orders that received a review, so it is not the full shop.
- It covers Sep 2016 to Aug 2018; the latest cohorts have too little history for months 3–6.
- All amounts are in Brazilian real (BRL).

## Data source and license

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle, licensed **CC BY-NC-SA 4.0**. The data is not stored in this repo; download it yourself.

---

Built by **Brijesh Mandaliya** · [LinkedIn](https://www.linkedin.com/in/iambrij/) · [Website](https://brijeshmandaliya.com/)
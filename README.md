# Olist Marketplace Retention Diagnostic & Growth Plan

**Business question:** about 98% of Olist customers buy only once. What drives that, how much revenue is at stake, and what should the company test first?

**Tools:** MySQL 8 (CTEs, window functions) · Python (pandas, statsmodels, scikit-learn) · Power BI (dashboard)
**Data:** [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (~100k orders, 2016-2018, 9 tables)

![Olist retention dashboard](dashboard.png)


## Key findings
| | Result |
|---|---|
| Customers who ever return (order on a later day) | **2.16%** (2,015 of 93,350) |
| Return within 180 days | **1.98%** (1,104 of 55,782, fair window) |
| Data trap found | 28% of "repeat" customers (786 of 2,801) ordered again **the same day**: split baskets, not returns |
| Late delivery vs reviews | 2.57 vs 4.29 stars (late vs on time) |
| Late delivery vs return rate | -0.20 pp matched (95% CI -0.68 to +0.19): **no reliable effect** |
| Predicting who returns | AUC **0.57** (95% CI 0.54-0.59): customers cannot be reliably targeted |
| Value of +1 pp return rate | about **R$ 70,000 / year** in revenue |
| Recommended first test | low-cost post-delivery nudge; **3,757 customers per group** to detect +1 pp (80% power) |

Full write-up: [`docs/executive_memo.md`](docs/executive_memo.md)

## Method (6 layers)
1. **Data modeling (SQL):** load 8 tables; build one analysis table, one row per delivered order (`sql/02`).
2. **Data quality:** delivered orders only; `customer_unique_id` (not `customer_id`: 99,441 IDs but 96,096 real people); 8 delivered orders without a delivery date excluded; 611 products skipped by the import (not needed); review comments dropped (line breaks broke the import).
3. **Diagnosis:** repeat rate, review score and delivery timing vs repeat, cohort retention (`sql/03`, `sql/04`, notebook 04).
4. **Causal check:** naive vs regression-adjusted vs matched estimates of late delivery on return (notebook 04).
5. **Prediction & value at stake:** logistic regression and gradient boosting on a time-based split; revenue at stake and break-even offer cost (notebook 05).
6. **Decision package:** A/B test design with sample size and power, executive memo, Power BI dashboard.

## Decisions worth knowing
- A **return** = an order on a **later calendar day** than the first order.
- Fair cohort window: first order on or before 2018-03-01, outcome = return within 180 days.
- Review score is **not** controlled for in the causal check (it happens after delivery).
- First-order ties are broken by `order_id` so results are reproducible.
- Value figures are revenue, not profit (no margin data).

## Reproduce
1. Download the Kaggle data into `data/`. Create a MySQL database `olist` and import the 8 CSVs as tables named `customers, orders, order_items, order_payments, order_reviews, products, sellers, category_translation`.
2. Run `sql/01` to `sql/04` in order. Export `analytics_orders` to `data/analytical_orders_dta.csv`.
3. `pip install -r requirements.txt`, then run notebooks 04 and 05 (they read the CSVs from the notebook's folder).

## Repo layout
```
sql/        01_exploration · 02_build_analytics_orders · 03_diagnosis · 04_corrected_return_rate
notebooks/  04_cohorts_causal_abtest · 05_prediction_value_recommendation
docs/       executive_memo.md
data/       (not committed, see data/README.md)
```

# Olist Retention Diagnostic: Executive Memo

**To:** Head of Growth, Olist | **From:** Varla Varshith, Data Analyst | **Date:** December 2026
**Data:** ~100k Olist orders, Sept 2016 to Aug 2018 (93,350 customers with a delivered order)

## Bottom line
About 98% of Olist customers never place a second order on a later day, and no group we can identify is reliably loyal. Late delivery wrecks review scores but does not reliably change whether people return, and first-order data cannot predict who will. We recommend one randomized A/B test of a low-cost post-delivery nudge (a reminder email with a free-shipping offer, about 14 days after delivery) before spending on large coupons, delivery fixes aimed at retention, or a customer-targeting model.

## What we found
1. **The problem is larger than the raw numbers suggest.** Of 2,801 customers with more than one order, 786 (28%) ordered again on the same day: split baskets, not returns. Counting only later-day orders, 2.16% of customers ever return and 1.98% return within 180 days. Monthly cohorts sit between about 1.7% and 2.6%, with no improving trend.
2. **Late delivery hurts ratings, not (measurably) repurchase.** 8.1% of orders arrive late and average 2.57 stars vs 4.29 on time. The effect on return rate is -0.35 pp (naive), -0.20 pp (adjusted) and -0.20 pp (matched, 95% CI -0.68 to +0.19). Every interval includes zero.
3. **Customers cannot be reliably targeted.** 1-star customers return at 2.7% vs 3.1% for 5-star. Logistic regression (time-based split) reached AUC 0.57 (95% CI 0.54 to 0.59); gradient boosting 0.54. The top 20% by score capture 28% of returners vs 20% by chance.
4. **The prize is small, so offers must be cheap.** Returning customers' orders are 2.2% of revenue. A +1 pp lift is worth about R$ 70,000 a year in revenue (not profit). A R$ 10 coupon to everyone needs a 6.7 pp lift to break even on revenue.

## Recommendation
Randomized A/B test: reminder email + free-shipping offer ~14 days after delivery vs no message. Success metric: order on a later day within 180 days (90-day early read). Sample size: ~3,760 per group to detect +1.0 pp, ~13,640 per group for +0.5 pp (5% significance, 80% power). Guardrails: offer cost below break-even; track reviews and cancellations.

## What we would not do
Fund large coupons for everyone; invest in delivery speed for retention reasons alone; build a targeting model at this accuracy.

## Limits
Adjustment and matching only cover observed variables, so the delivery result is not proof of cause. Figures are revenue, not profit. Data ends Aug 2018. Customers using a new account would look like new customers.

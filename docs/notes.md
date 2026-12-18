## First look

### Order status (raw.orders, 99,441 orders)
| Status | Orders | Share |
|---|---|---|
| delivered | 96,478 | 97.0% |
| shipped | 1,107 | 1.1% |
| canceled | 625 | 0.6% |
| unavailable | 609 | 0.6% |
| invoiced | 314 | 0.3% |
| processing | 301 | 0.3% |
| created | 5 | <0.1% |
| approved | 2 | <0.1% |

→ 97% of orders are delivered, so the analysis uses delivered orders only.
→ About 1.2% never reached the customer (canceled + unavailable: 1,234 orders).

### Customers
- customer_id values: 99,441 (exactly one per order)
- Real customers (customer_unique_id): 96,096
- Difference: 3,345 → only that many orders came from people who had ordered before
- Average: 1.03 orders per customer

→ customer_id is a new ID for every order. Grouping by it would show zero repeat
  customers. Always use customer_unique_id for customers, retention and RFM.
→ Early hint for the main finding: almost everyone orders only once, so repeat
  purchase is very low.

  ## Data quality
- 169 delivered orders (~0.2%) where payments differ from items + freight by more than 5 BRL
  (likely vouchers or instalment interest) → test kept as a warning, mentioned in the memo


## Categories
- Top 3 by revenue: health_beauty 9.3%, watches_gifts 8.8%, bed_bath_table 7.7% (≈26% together); top 10 ≈ 62%
- watches_gifts: fewer orders, high revenue → expensive items
- bed_bath_table has the lowest review score in the top 10 (4.00); furniture_decor 4.06

## Delivery by state
- National: 6.8% late, average review 4.16 · São Paulo: 4.5% late, 4.25
- Highest late share: AL 21.4%, MA 17.5%, SE 15.1%, PI 13.9%, CE 13.7% (North/Northeast, 19–25 days)
  → 2–3× the national rate
- Reviews there ≈ 3.8–3.9, i.e. 0.3–0.4 lower than national and São Paulo
- RJ: 12.1% late but 12,344 orders → most late orders in absolute numbers
- RR only 41 orders: too small to conclude
- Hypothesis: late delivery itself lowers review scores

## Customer value
- AOV 137.04 BRL · 1.033 orders per customer · historical CLV 141.62 BRL · repeat rate 3.00%
- +2 pp repeat rate ≈ 255,879 BRL extra revenue over the period (~2% of revenue), estimate

## Delivery vs reviews
- Late: 6,381 orders, mean 2.27, 1-star 53.7% · On time: 89,443 orders, mean 4.29, 1-star 6.6%
- Late orders get 1 star ~8× more often
- Mann-Whitney U: p < 0.001 · P(late review < on-time review) ≈ 0.82 → very large effect
- Chart: scores 4.2–4.3 whether early by 0–15+ days; 2.7 when 0–7 days late; ~1.7 when 7+ days late
- Takeaway: customers judge the promised date, not speed → realistic delivery estimates matter more than faster delivery
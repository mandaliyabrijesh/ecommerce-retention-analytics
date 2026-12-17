## First look (Day 9, step 1.6)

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
  purchase is very low. To be measured properly on Day 11.

  ## Data quality
- 169 delivered orders (~0.2%) where payments differ from items + freight by more than 5 BRL
  (likely vouchers or instalment interest) → test kept as a warning, mentioned in the memo
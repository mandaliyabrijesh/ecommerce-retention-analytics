select
    c.state,
    count(*)                                         as orders,
    round(avg(f.delivery_days)::numeric, 1)          as avg_delivery_days,
    round(100 * avg(f.is_late::int), 1)              as late_share_pct,
    round(avg(f.review_score), 2)                    as avg_review_score,
    round(sum(f.items_value), 2)                     as revenue
from {{ ref('fct_orders') }} f
join {{ ref('dim_customers') }} c using (customer_unique_id)
where f.order_status = 'delivered'
  and f.delivered_at is not null
group by 1
order by late_share_pct desc
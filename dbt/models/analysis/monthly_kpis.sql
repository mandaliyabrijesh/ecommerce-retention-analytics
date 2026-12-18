select
    date_trunc('month', order_date)::date as month,
    count(*)                              as orders,
    count(distinct customer_unique_id)    as customers,
    sum(items_value)                      as revenue,
    avg(items_value)                      as avg_order_value,
    avg(is_late::int)                     as late_share,
    avg(review_score)                     as avg_review_score
from {{ ref('fct_orders') }}
where order_status = 'delivered'
group by 1
order by 1
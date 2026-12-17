with items as (
    select order_id,
           count(*)           as item_count,
           sum(price)         as items_value,
           sum(freight_value) as freight_value
    from {{ ref('stg_order_items') }}
    group by 1
),
payments as (
    select order_id, sum(payment_value) as payment_value
    from {{ ref('stg_payments') }}
    group by 1
),
reviews as (
    select order_id, avg(review_score) as review_score   -- some orders have more than one review
    from {{ ref('stg_reviews') }}
    group by 1
)
select
    o.order_id,
    c.customer_unique_id,
    o.order_status,
    o.purchased_at,
    o.purchased_at::date as order_date,
    o.delivered_at,
    o.estimated_delivery_at,
    i.item_count,
    i.items_value,
    i.freight_value,
    p.payment_value,
    extract(epoch from (o.delivered_at - o.purchased_at)) / 86400.0 as delivery_days,
    case when o.delivered_at is null then null
         else o.delivered_at::date > o.estimated_delivery_at::date end as is_late,
    r.review_score
from {{ ref('stg_orders') }} o
join {{ ref('stg_customers') }} c using (customer_id)
left join items i using (order_id)
left join payments p using (order_id)
left join reviews r using (order_id)
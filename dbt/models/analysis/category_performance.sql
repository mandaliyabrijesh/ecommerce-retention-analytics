with items as (
    select p.category_en, i.order_id, i.price, i.freight_value
    from {{ ref('fct_order_items') }} i
    join {{ ref('dim_products') }} p using (product_id)
    where i.order_status = 'delivered'
),
item_stats as (
    select
        category_en,
        count(*)                 as items_sold,
        count(distinct order_id) as orders,
        sum(price)               as revenue,
        avg(price)               as avg_item_price
    from items
    group by 1
),
order_stats as (
    -- one row per (category, order), so each order's review counts once per category
    select c.category_en,
           avg(o.review_score)   as avg_review_score,
           avg(o.is_late::int)   as late_share
    from (select distinct category_en, order_id from items) c
    join {{ ref('fct_orders') }} o using (order_id)
    group by 1
)
select
    s.category_en,
    s.orders,
    s.items_sold,
    round(s.revenue, 2)                                 as revenue,
    round(100 * s.revenue / sum(s.revenue) over (), 2) as revenue_share_pct,
    round(s.avg_item_price, 2)                          as avg_item_price,
    round(o.avg_review_score, 2)                        as avg_review_score,
    round(100 * o.late_share, 1)                        as late_share_pct
from item_stats s
join order_stats o using (category_en)
order by revenue desc
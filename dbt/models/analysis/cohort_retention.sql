with orders as (
    select customer_unique_id, date_trunc('month', order_date)::date as order_month
    from {{ ref('fct_orders') }}
    where order_status = 'delivered'
),
first_orders as (
    select customer_unique_id, min(order_month) as cohort_month
    from orders
    group by 1
),
activity as (
    select
        f.cohort_month,
        (extract(year from age(o.order_month, f.cohort_month)) * 12
         + extract(month from age(o.order_month, f.cohort_month)))::int as month_number,
        o.customer_unique_id
    from orders o
    join first_orders f using (customer_unique_id)
)
select
    cohort_month,
    month_number,
    count(distinct customer_unique_id) as customers,
    round(100.0 * count(distinct customer_unique_id)
          / first_value(count(distinct customer_unique_id))
              over (partition by cohort_month order by month_number), 2) as retention_pct
from activity
group by 1, 2
order by 1, 2
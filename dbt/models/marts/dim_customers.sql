with customer_location as (
    -- one row per real customer; a customer can have several customer_id rows
    select distinct on (customer_unique_id)
           customer_unique_id, customer_state as state, customer_city as city
    from {{ ref('stg_customers') }}
    order by customer_unique_id, customer_id
)
select
    f.customer_unique_id,
    l.state,
    l.city,
    min(f.order_date)  as first_order_date,
    max(f.order_date)  as last_order_date,
    count(*)           as order_count,
    sum(f.items_value) as lifetime_items_value
from {{ ref('fct_orders') }} f
join customer_location l using (customer_unique_id)
where f.order_status = 'delivered'
group by 1, 2, 3
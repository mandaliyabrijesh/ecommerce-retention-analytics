with base as (
    select
        c.customer_unique_id,
        c.state,
        r.reference_date - c.last_order_date as recency_days,
        c.order_count                         as frequency,
        c.lifetime_items_value                as monetary
    from {{ ref('dim_customers') }} c
    cross join (select max(last_order_date) + 1 as reference_date
                from {{ ref('dim_customers') }}) r
),
scored as (
    select *,
        ntile(5) over (order by recency_days desc) as r_score,   -- 5 = most recent
        ntile(5) over (order by monetary)          as m_score,   -- 5 = highest spend
        case when frequency = 1 then 1 when frequency = 2 then 3 else 5 end as f_score
    from base
)
select *,
    case
        when frequency >= 2 and r_score >= 4 then 'Champions'
        when frequency >= 2                  then 'Repeat customers'
        when r_score >= 4 and m_score = 5    then 'New high spenders'
        when r_score >= 4                    then 'Recent one-timers'
        when m_score = 5                     then 'Lapsed high spenders'
        else 'Lapsed one-timers'
    end as segment
from scored
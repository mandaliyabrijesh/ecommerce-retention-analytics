{{ config(severity='warn') }}

select order_id, payment_value, items_value + freight_value as expected
from {{ ref('fct_orders') }}
where order_status = 'delivered'
  and abs(payment_value - (items_value + freight_value)) > 5
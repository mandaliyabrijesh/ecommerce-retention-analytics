select
    p.product_id,
    coalesce(nullif(t.product_category_name_english, ''),
             nullif(p.product_category_name, ''), 'unknown') as category_en,
    nullif(p.product_weight_g, '')::numeric        as weight_g,
    nullif(p.product_photos_qty, '')::int          as photos_qty
from {{ source('raw', 'products') }} p
left join {{ source('raw', 'product_category_name_translation') }} t
    using (product_category_name)
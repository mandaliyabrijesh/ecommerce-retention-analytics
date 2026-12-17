select product_id, category_en, weight_g, photos_qty
from {{ ref('stg_products') }}
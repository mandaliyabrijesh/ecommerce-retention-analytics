select
    review_id,
    order_id,
    review_score::int                                as review_score,
    nullif(review_creation_date, '')::timestamp      as created_at,
    nullif(review_answer_timestamp, '')::timestamp   as answered_at
from {{ source('raw', 'order_reviews') }}
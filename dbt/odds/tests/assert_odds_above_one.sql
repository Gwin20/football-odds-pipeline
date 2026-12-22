select *
from {{ ref('stg_odds') }}
where decimal_odds <= 1
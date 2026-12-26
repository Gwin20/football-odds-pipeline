-- Pre-match prices must be above 1.0.
-- In-play odds can legitimately reach 1.0 once a result is settled.
select *
from {{ ref('stg_odds') }}
where decimal_odds <= 1
  and snapshot_at < kickoff_at
with odds as (
    select *
    from {{ ref('stg_odds') }}
    where snapshot_at < kickoff_at
),

movement as (
    select
        match_id,
        home_team,
        away_team,
        kickoff_at,
        bookmaker_key,
        bookmaker,
        outcome,
        count(*)                              as snapshots,
        min(snapshot_at)                      as first_seen_at,
        max(snapshot_at)                      as last_seen_at,
        min_by(decimal_odds, snapshot_at)     as opening_odds,
        max_by(decimal_odds, snapshot_at)     as latest_odds,
        min(decimal_odds)                     as lowest_odds,
        max(decimal_odds)                     as highest_odds
    from odds
    group by 1, 2, 3, 4, 5, 6, 7
)

select
    md5(match_id || bookmaker_key || outcome)                 as movement_id,
    *,
    round((latest_odds - opening_odds) / opening_odds * 100, 2) as pct_change,
    round(1 / latest_odds - 1 / opening_odds, 4)              as implied_prob_shift,
    case
        when latest_odds < opening_odds then 'shortened'
        when latest_odds > opening_odds then 'drifted'
        else 'unchanged'
    end                                                       as direction
from movement
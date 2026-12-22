with snapshots as (
    select
        payload,
        file_name,
        to_timestamp_ntz(
            replace(replace(split_part(file_name, 'dt=', 2), '.json', ''), '/', ' '),
            'YYYY-MM-DD HH24-MI-SS'
        ) as snapshot_at
    from {{ source('raw', 'odds_snapshots') }}
)

select
        md5(s.payload:id::string || b.value:key::string || m.value:key::string || o.value:name::string || s.snapshot_at::string)
                                            as odds_row_id,
    s.payload:id::string                    as match_id,
    s.payload:home_team::string             as home_team,
    s.payload:away_team::string             as away_team,
    s.payload:commence_time::timestamp_ntz  as kickoff_at,
    b.value:key::string                     as bookmaker_key,
    b.value:title::string                   as bookmaker,
    m.value:key::string                     as market,
    o.value:name::string                    as outcome,
    o.value:price::float                    as decimal_odds,
    round(1 / o.value:price::float, 4)      as implied_probability,
    s.snapshot_at,
    datediff('minute', s.snapshot_at, s.payload:commence_time::timestamp_ntz)
                                            as minutes_to_kickoff
from snapshots s,
    lateral flatten(input => s.payload:bookmakers) b,
    lateral flatten(input => b.value:markets) m,
    lateral flatten(input => m.value:outcomes) o
    where m.value:key::string = 'h2h'
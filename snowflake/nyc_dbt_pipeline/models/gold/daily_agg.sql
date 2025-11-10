{{ config(materialized='table') }}

with src as (
  select *,
    date_trunc('day', pickup_ts) as pickup_day,
    case when fare_amount > 0 then tip_amount / fare_amount else 0 end as tip_pct
  from silver.trip_cleaned
)
select
  pickup_day,
  count(*) as trips,
  avg(trip_distance) as avg_trip_distance,
  avg(fare_amount) as avg_fare,
  avg(tip_pct) as avg_tip_pct,
  sum(total_amount) as total_revenue
from src
group by pickup_day
order by pickup_day

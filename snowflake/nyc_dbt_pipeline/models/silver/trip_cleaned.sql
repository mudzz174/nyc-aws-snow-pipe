with raw as (
  select
    VendorID::string as vendor_id,
    to_timestamp_ntz(tpep_pickup_datetime) as pickup_ts,
    to_timestamp_ntz(tpep_dropoff_datetime) as dropoff_ts,
    passenger_count,                
    trip_distance,
    fare_amount,
    tip_amount,
    total_amount,
    current_timestamp() as ingested_at,
    md5(concat(
      VendorID::string,
      tpep_pickup_datetime::string,
      tpep_dropoff_datetime::string,
      passenger_count::string,
      trip_distance::string
    )) as row_hash
  from {{ source('raw', 'BRONZE_YELLOW_RAW') }}
  {% if is_incremental() %}
    -- ✅ Only process new records since last run
    where tpep_pickup_datetime > (select max(pickup_ts) from {{ this }})
  {% endif %}
)
, deduped as (
  select * from (
    select *,
           row_number() over (partition by row_hash order by ingested_at desc) as rn
    from raw
  )
  where rn = 1
)
select
  row_hash,
  vendor_id,
  pickup_ts,
  dropoff_ts,
  passenger_count,
  trip_distance,
  fare_amount,
  tip_amount,
  total_amount,
  ingested_at
from deduped
where pickup_ts is not null
  and trip_distance >= 0
  and fare_amount >= 0

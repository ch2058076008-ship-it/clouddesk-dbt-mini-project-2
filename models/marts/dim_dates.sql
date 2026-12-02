with date_bounds as (
    select
        min(cast(opened_at as date)) as min_date,
        max(cast(coalesce(closed_at, opened_at) as date)) as max_date
    from {{ ref('stg_tickets') }}
),

date_spine as (
    select cast(calendar_date as date) as date_day
    from date_bounds,
    unnest(generate_series(min_date, max_date, interval 1 day)) as generated(calendar_date)
)

select
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    date_day,
    cast(extract(year from date_day) as integer) as year_number,
    cast(extract(quarter from date_day) as integer) as quarter_number,
    cast(extract(month from date_day) as integer) as month_number,
    strftime(date_day, '%B') as month_name,
    cast(extract(day from date_day) as integer) as day_of_month,
    strftime(date_day, '%A') as day_name,
    cast(extract(isodow from date_day) as integer) as iso_day_of_week,
    extract(isodow from date_day) in (6, 7) as is_weekend
from date_spine


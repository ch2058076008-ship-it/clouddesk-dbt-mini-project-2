with source as (
    select * from {{ source('raw', 'subscriptions') }}
),

renamed_and_typed as (
    select
        cast(subscription_id as integer) as subscription_id,
        cast(account_id as integer) as account_id,
        lower(trim(plan)) as plan,
        cast(seats as integer) as seats,
        cast(mrr as decimal(12, 2)) as monthly_recurring_revenue,
        lower(trim(status)) as subscription_status,
        cast(started_at as date) as started_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed_and_typed


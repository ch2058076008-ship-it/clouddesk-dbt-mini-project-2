with source as (
    select * from {{ source('raw', 'accounts') }}
),

renamed_and_typed as (
    select
        cast(account_id as integer) as account_id,
        nullif(trim(company_name), '') as company_name,
        nullif(lower(trim(industry)), '') as industry,
        upper(trim(region)) as region,
        cast(signup_date as date) as signup_date,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed_and_typed


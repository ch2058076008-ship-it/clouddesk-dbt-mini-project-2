with tickets as (
    select * from {{ ref('stg_tickets') }}
),

accounts as (
    select * from {{ ref('stg_accounts') }}
),

joined as (
    select
        tickets.ticket_id,
        tickets.account_id,
        accounts.company_name,
        accounts.industry,
        accounts.region,
        tickets.opened_at,
        tickets.closed_at,
        tickets.priority,
        tickets.ticket_category,
        tickets.ticket_status,
        tickets.updated_at,
        case
            when tickets.closed_at is not null
                then date_diff('hour', tickets.opened_at, tickets.closed_at)
        end as resolution_hours,
        tickets.ticket_status in ('closed', 'resolved') as is_resolved
    from tickets
    inner join accounts
        on tickets.account_id = accounts.account_id
)

select * from joined


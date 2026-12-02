select
    ticket_id,
    account_id,
    cast(strftime(opened_at, '%Y%m%d') as integer) as opened_date_key,
    case when closed_at is not null then cast(strftime(closed_at, '%Y%m%d') as integer) end as closed_date_key,
    opened_at,
    closed_at,
    priority,
    ticket_category,
    ticket_status,
    resolution_hours,
    is_resolved,
    company_name,
    industry,
    region,
    updated_at
from {{ ref('int_tickets_enriched') }}


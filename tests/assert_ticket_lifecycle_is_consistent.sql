{{
    config(
        severity='error',
        meta={
            'why_it_matters': 'Closed or resolved tickets require a close timestamp, open tickets must not have one, and close time cannot precede open time.',
            'downstream_impact': 'Violations would corrupt backlog counts, resolution-rate reporting, and SLA duration calculations.'
        }
    )
}}

-- A singular dbt test passes only when this query returns zero rows.
select
    ticket_id,
    ticket_status,
    opened_at,
    closed_at
from {{ ref('fct_tickets') }}
where
    (ticket_status in ('closed', 'resolved') and closed_at is null)
    or (ticket_status = 'open' and closed_at is not null)
    or (closed_at is not null and closed_at < opened_at)


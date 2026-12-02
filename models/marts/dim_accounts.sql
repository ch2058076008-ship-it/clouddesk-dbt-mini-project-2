select
    account_id,
    company_name,
    industry,
    region,
    signup_date,
    subscription_count,
    active_subscription_count,
    active_mrr,
    active_seats,
    user_count,
    users_ever_logged_in,
    ticket_count,
    open_ticket_count,
    average_resolution_hours,
    updated_at
from {{ ref('int_account_summary') }}


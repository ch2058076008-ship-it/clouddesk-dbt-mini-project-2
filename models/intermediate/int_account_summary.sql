with accounts as (
    select * from {{ ref('stg_accounts') }}
),

subscription_metrics as (
    select
        account_id,
        count(*) as subscription_count,
        sum(case when subscription_status = 'active' then 1 else 0 end) as active_subscription_count,
        sum(case when subscription_status = 'active' then monthly_recurring_revenue else 0 end) as active_mrr,
        sum(case when subscription_status = 'active' then seats else 0 end) as active_seats
    from {{ ref('stg_subscriptions') }}
    group by 1
),

user_metrics as (
    select
        account_id,
        count(*) as user_count,
        sum(case when last_login_date is not null then 1 else 0 end) as users_ever_logged_in
    from {{ ref('stg_users') }}
    group by 1
),

ticket_metrics as (
    select
        account_id,
        count(*) as ticket_count,
        sum(case when ticket_status = 'open' then 1 else 0 end) as open_ticket_count,
        avg(resolution_hours) as average_resolution_hours
    from {{ ref('int_tickets_enriched') }}
    group by 1
),

joined as (
    select
        accounts.account_id,
        accounts.company_name,
        accounts.industry,
        accounts.region,
        accounts.signup_date,
        accounts.updated_at,
        coalesce(subscription_metrics.subscription_count, 0) as subscription_count,
        coalesce(subscription_metrics.active_subscription_count, 0) as active_subscription_count,
        coalesce(subscription_metrics.active_mrr, 0) as active_mrr,
        coalesce(subscription_metrics.active_seats, 0) as active_seats,
        coalesce(user_metrics.user_count, 0) as user_count,
        coalesce(user_metrics.users_ever_logged_in, 0) as users_ever_logged_in,
        coalesce(ticket_metrics.ticket_count, 0) as ticket_count,
        coalesce(ticket_metrics.open_ticket_count, 0) as open_ticket_count,
        ticket_metrics.average_resolution_hours
    from accounts
    left join subscription_metrics using (account_id)
    left join user_metrics using (account_id)
    left join ticket_metrics using (account_id)
)

select * from joined


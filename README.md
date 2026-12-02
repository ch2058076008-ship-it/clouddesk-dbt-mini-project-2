# CloudDesk Mini Project 2 — dbt & ELT

This project transforms four CloudDesk SaaS source extracts into tested, documented business marts. It implements the assignment's three-layer architecture, an SCD Type 2 snapshot, all required test categories, and reproducible local execution with DuckDB.

## Business context and grain

CloudDesk accounts own subscriptions and users and raise support tickets. The source files contain:

| Source | Grain | Rows in supplied extract |
|---|---|---:|
| `accounts` | one row per account | 60 |
| `subscriptions` | one row per subscription | 70 |
| `users` | one row per user | 301 |
| `tickets` | one row per support ticket | 600 |

Raw categorical values contain deliberate case differences such as `Active`/`active`, `High`/`high`, and `Admin`/`admin`. Staging models normalize those labels before downstream use. Blank optional fields become nulls.

## Architecture and lineage

```text
seeds/raw sources
  accounts ──────────────> stg_accounts ─────────────┐
  subscriptions ────────> stg_subscriptions ────────┼─> int_account_summary ─> dim_accounts
        └────────────────────────────────────────────└─> snap_subscriptions (SCD Type 2)
  users ─────────────────> stg_users ────────────────┘
  tickets ───────────────> stg_tickets ─> int_tickets_enriched ─> fct_tickets
                                      └─────────────────────────> dim_dates
```

All raw relations are referenced with `source()`. Every model-to-model dependency uses `ref()`; there are no hardcoded relation names.

### Staging

- `stg_accounts`: types IDs/dates, standardizes region and industry, converts blank industry values to null.
- `stg_subscriptions`: types revenue/seats/dates and normalizes plan/status.
- `stg_users`: normalizes email/role and converts missing logins to null.
- `stg_tickets`: types timestamps and normalizes priority/category/status.

### Intermediate

- `int_tickets_enriched`: joins tickets to account attributes and derives `resolution_hours` and `is_resolved`.
- `int_account_summary`: aggregates subscriptions, users, and tickets separately before joining, avoiding fanout between one-to-many sources.

### Marts

- `fct_tickets`: one row per support ticket, with date keys, account attributes, and resolution measures.
- `dim_accounts`: one row per account, enriched with current MRR, seats, adoption, and support metrics.
- `dim_dates`: one row per calendar date covering the supplied ticket history.

All mart models are materialized as tables through folder-level configuration in `dbt_project.yml`.

## Snapshot strategy

`snap_subscriptions` uses the timestamp strategy:

- `unique_key`: `subscription_id`
- `updated_at`: `updated_at`
- `invalidate_hard_deletes`: enabled

Subscriptions are the appropriate Type 2 target because plan, seats, MRR, and status may change over time. Timestamp strategy is used because the source explicitly provides a change-tracking timestamp. dbt adds `dbt_valid_from`, `dbt_valid_to`, `dbt_scd_id`, and `dbt_updated_at` so historical versions can be reconstructed.

The first snapshot run creates the initial version of every subscription. A later run records a new version only after a source row receives a newer `updated_at` value.

## Tests and annotations

The project includes more than the required five tests and covers every requested category:

- `unique`: primary keys in staging and marts.
- `not_null`: primary keys and timestamps required for facts/snapshots.
- `accepted_values`: account regions, plans, statuses, roles, and priorities.
- `relationships`: subscriptions, users, and tickets to accounts; fact keys to dimensions.
- custom SQL: `assert_ticket_lifecycle_is_consistent.sql` verifies that closed/resolved tickets have close timestamps, open tickets do not, and closing never precedes opening.

Every generic test contains `meta.why_it_matters` and `meta.downstream_impact`. The custom SQL test contains the same annotation in its config block. This connects each technical assertion to the business consequence of failure.

## Run locally

From this project directory:

```bash
./scripts/setup.sh
./scripts/run_all.sh
```

The second command performs `dbt debug`, `dbt seed`, `dbt run`, `dbt snapshot`, `dbt test`, and `dbt docs generate`. Plain-text evidence is saved under `evidence/` for easy review.

Individual commands for the screencast are:

```bash
.venv/bin/dbt run --profiles-dir .dbt
.venv/bin/dbt test --profiles-dir .dbt
.venv/bin/dbt docs generate --profiles-dir .dbt
.venv/bin/dbt docs serve --profiles-dir .dbt
```

## Business assumptions

- `active_mrr` and `active_seats` include only normalized `active` subscriptions.
- `closed` and `resolved` are both treated as resolved outcomes.
- An open ticket must have a null `closed_at`; a resolved ticket must have a non-null `closed_at`.
- Missing industry and last-login values are legitimate unknowns, not failed records.
- Resolution duration is expressed in whole hours, matching the timestamp precision and keeping the metric easy to explain.

## Submission contents

Canvas requires the following items:

- a Git repository link containing this dbt project;
- the DAG screenshot at `evidence/dbt_lineage_dag.png`;
- the successful run screenshot at `evidence/dbt_run_success.png`;
- the successful test screenshot at `evidence/dbt_test_success.png`;
- a link to the separate five-minute screencast, including the unassisted live prompt.

Only one submission attempt is allowed. Review every Canvas field and link before submitting. The deadline shown in the assignment is Sunday of Week 13 at 11:59 p.m.

AI is permitted for dbt syntax and debugging, but the submitted models, tests, and configuration must be the student's own and explainable. Review the SQL, YAML, business assumptions, and test consequences carefully before recording or submitting. The live prompt must be completed without assistance.


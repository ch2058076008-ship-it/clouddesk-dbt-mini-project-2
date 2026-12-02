# Mini Project 2 submission checklist

- [x] Four raw source tables declared with `source()`.
- [x] One staging model per source table with cleaning, renaming, and type casting.
- [x] Intermediate models join and reshape staging data using `ref()`.
- [x] `fct_tickets` fact table materialized as a table.
- [x] `dim_accounts` and `dim_dates` dimension tables materialized as tables.
- [x] `snap_subscriptions` implements SCD Type 2 with timestamp strategy.
- [x] Required generic test types: unique, not_null, accepted_values, relationships.
- [x] Custom SQL business-rule test for ticket lifecycle consistency.
- [x] Every test explains why it matters and its downstream failure impact.
- [x] Confirm `dbt run` completes without errors after any final edits (9/9 models passed).
- [x] Confirm `dbt test` completes without errors after any final edits (28/28 tests passed).
- [x] Attach PNG evidence images of both successful commands.
- [x] Prepare the DAG screenshot (`evidence/dbt_lineage_dag.png`).
- [ ] Create a remote Git repository, push this project, and copy its shareable link.
- [ ] Record the five-minute screencast.
- [ ] Upload the screencast and copy its shareable link.
- [ ] Complete and explain the live prompt during the screencast.
- [ ] Review and be able to explain every model, test, and configuration in your own words.
- [ ] Confirm the Git link, DAG screenshot, run screenshot, test screenshot, and screencast link all open correctly.
- [ ] Submit once only through Canvas before Sunday of Week 13 at 11:59 p.m.


# CLAUDE.md

Guidance for Claude Code in this repo.

## Project Overview

Personal multi-domain data warehouse in **dbt on PostgreSQL** (never Snowflake/BigQuery syntax). Runs as a Git submodule inside an Airflow environment orchestrated via Astro Cosmos.

## Common Commands

```bash
dbt debug                       # validate connection
dbt run                         # run all models
[trecho removido]
dbt run --selector energia      # domain selector (energia | livros | inflation)
[trecho removido]
dbt docs generate && dbt docs serve
dbt deps
```

## Comments in SQL

Comment only if it says something the code can't. Never write: model/grain/column docs (→ `_schema.yml`), history (`antes era…` — that's git's job), labels that repeat the next line, section banners, file paths, or commented-out code.

## Architecture

### Layers

| Layer | Materialization | Schema | Prefix | Purpose |
|-------|----------------|--------|--------|---------|
| Staging | `table` | `staging_<subpasta>` | `stg_` | Type-cast raw sources (JSON, Sheets, seeds); indexes via `post_hook` |
| Intermediate | `view` | `intermediate_<subpasta>` | `int_` (`int_dim_`/`int_fct_` in NHL) | Business logic, Kimball dims/facts |
| Marts | `table` | `marts_<subpasta>` | none (`mrt_` in energy) | Analytics-ready |

`macros/generate_schema_name.sql` derives schema from path (`<camada>_<primeira subpasta>`); `+schema` config is ignored, so moving a file between folders moves its table between schemas. Seeds always go to `seeds`. Code outside dbt (e.g. `.claude/skills/*/queries/`) must use the full schema name. Every mart is `+materialized: table`; nothing uses Postgres `MATERIALIZED VIEW` except NHL parameter views.

### Domains

Each lives under `models/staging/<domain>/`, with `intermediate/`/`marts/` where it has downstream logic.

[trecho removido]

Other domains:
- **inflation** — Atacadão + Minha Inflação scrapers
- **livros** — Vide Editorial price history
- **solar + weather** — IoT solar generation + OpenWeather → mart `energy`, selector `energia`
[trecho removido]
- **nhl** — **disabled** (`+enabled: false` for staging/intermediate); code kept in repo, excluded from `dbt run`.

[trecho removido]

[trecho removido]

### Two reports, two cadences

Nothing scheduled — both are on-demand only.

[trecho removido]
|---|---|---|
| Runs | days 1–5 | days 15–20 |
[trecho removido]
| Parameter | month `AAAA-MM` | date `AAAA-MM-DD` (reproducible) |
| Gates | `pronto_orcamento`, `pronto_investimentos` | `pronto_ritmo` (day ≥10, fresh entries), `pronto_indicadores` (prior IPCA filled) |
[trecho removido]

Key rules:
[trecho removido]

### Shared rendering layer

[trecho removido]

[trecho removido]

### Key patterns

[trecho removido]
- **JSON at staging:** sources with `payload jsonb` are cast explicitly per field in staging (`(payload ->> 'id')::int`); never reference raw `payload` downstream. Sheets/seed sources are text, cleaned via `clean_string`/`clean_integer`.
[trecho removido]
- **Ephemeral base models:** shared parsing helpers for sibling staging tables — `stg_base_*` (NHL), `bases/` subfolder (inflation).
[trecho removido]
- **Parameter views:** `models/staging/nhl/parameters/vw_stg_request_*.sql` are `materialized_view` helpers the Airflow extraction layer reads to pick next records — intentionally on a different (`vw_`) convention.
- **Incremental:** `stg_all_play_by_play`, `stg_all_games_details` use `delete+insert` with composite unique keys. Postgres date arithmetic only (`- interval '3 days'`), never `dateadd()`.
- **Index post-hooks:** `CREATE INDEX IF NOT EXISTS` on high-cardinality join keys (`game_id`, `event_id`, `game_date`).
[trecho removido]

### Schema/YAML files

- `models/staging/_sources.yml` — all 36 raw sources
- `models/{staging,intermediate,marts}/<domain>/_schema.yml` — per-domain docs/tests
[trecho removido]

[trecho removido]

## Dependencies

- `dbt-core ^1.10.0`, `dbt-postgres ^1.10.0`
- `dbt-labs/dbt_utils 1.3.3` — `unique_combination_of_columns`, `pivot`, `get_column_values`
- `calogica/dbt_date` — `get_date_dimension` behind `int_dates`
- `sqlfluff ^3.5.0`

## Known Gaps

[trecho removido]
- No source in `_sources.yml` has `freshness:` configured.
- NHL domain disabled (`+enabled: false`): `stg_all_players.sql` duplicates ~45 lines of JSON extraction between `regular`/`playoffs`; `stg_all_games_details`'s incremental (`game_id > max(game_id)`) doesn't cover backfills.

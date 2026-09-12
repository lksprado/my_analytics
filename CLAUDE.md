# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **dbt (data build tool) project** for a personal multi-domain data warehouse running on **PostgreSQL**. It is used as a **Git submodule** inside an Airflow environment orchestrated via Astro Cosmos. All SQL is PostgreSQL — not Snowflake or BigQuery.

## Common Commands

```bash
# Validate connection
dbt debug

# Run all models
dbt run

# Run a single model
[trecho removido]

# Run a domain using selectors (energia | livros | inflation)
dbt run --selector energia

[trecho removido]

# Run a model and all its downstream dependents
[trecho removido]

# Run tests
dbt test
[trecho removido]

[trecho removido]
dbt seed

# Generate and browse docs
dbt docs generate && dbt docs serve

# Install packages
dbt deps
```

## Comments in SQL

**Absolutely no comment that explains obvious code.** A comment is allowed only when it says something the code cannot: a data trap (`NULL` in the indexadores means "not published yet"), a choice that looks wrong but is deliberate (`LEFT` where `INNER` seems right, a cast after the `SUM` and not before), a platform gotcha (`SUM()` over `bigint` returns `NUMERIC`; `get_date_dimension`'s end date is exclusive), or a magic literal (a date, an algorithm). Keep it to the non-obvious fact, in as few lines as it takes.

Never write:
- what the model is, its grain or its columns — that goes in `_schema.yml`;
- history (`antes era…`, `o refactor eliminou…`) — that is what git is for;
- labels that repeat the next line (`-- PESO` above `THEN 'weight'`), section banners, or file paths;
- commented-out code or lists of discarded source columns.

## Architecture

### Layer conventions

| Layer | Materialization | Schema | Prefix | Purpose |
|-------|----------------|--------|--------|---------|
| Staging | `table` | `staging_<subpasta>` | `stg_` | Extract and type-cast raw sources (JSON payloads, Google Sheets exports, seeds); add indexes via `post_hook` |
| Intermediate | `view` | `intermediate_<subpasta>` | `int_` (`int_dim_` / `int_fct_` in NHL) | Business logic joins; Kimball dimensions and facts |
| Marts | `table` | `marts_<subpasta>` | none in most domains, `mrt_` in energy | Analytics-ready models |

[trecho removido]

> **Materialization:** every mart is a `table` (`dbt_project.yml` → `marts: +materialized: table`). Some models set `materialized = 'table'` explicitly in their config, which is redundant but harmless. Nothing in the project uses PostgreSQL `MATERIALIZED VIEW` except the NHL parameter views — so no `REFRESH MATERIALIZED VIEW` step is needed anywhere.

### Domain structure

Each domain lives under `models/staging/<domain>/`, and — where it has downstream logic — `models/intermediate/<domain>/` and `models/marts/<domain>/`.

[trecho removido]

[trecho removido]
- **b3** — B3 positions: ações, BDR, ETF, fundos, renda fixa, tesouro direto, proventos
[trecho removido]
- **seeds_sources** — seeds: câmbio USD, de-para FGC, investimentos faltantes, datas especiais

Other domains:

- **inflation** — Price tracking from Atacadão and Minha Inflação scrapers
- **livros** — Bookstore price history from Vide Editorial scraping
- **solar** + **weather** — Residential IoT solar generation + OpenWeather API (mart `energy`, selector `energia`)
[trecho removido]
- **nhl** — NHL hockey analytics. **Currently disabled**: `dbt_project.yml` sets `+enabled: false` for both `staging.nhl` and `intermediate.nhl`, so these models do not build and are excluded from `dbt run`. The code is kept in the repo.

[trecho removido]

[trecho removido]

[trecho removido]

### Two reports, two cadences

[trecho removido]

[trecho removido]
|---|---|---|
| Runs | days 1–5 | days 15–20 |
[trecho removido]
| Parameter | a month (`AAAA-MM`) | a **date** (`AAAA-MM-DD`), so a past day can be reproduced |
[trecho removido]

[trecho removido]

[trecho removido]

[trecho removido]

[trecho removido]

[trecho removido]

### Shared rendering layer

[trecho removido]

[trecho removido]

### Key patterns

[trecho removido]

**JSON denormalization at staging:** Scraper and API sources store a single `payload jsonb` column. Staging models cast every field explicitly, e.g. `(payload ->> 'id')::int as game_id`. Never reference raw `payload` columns downstream of staging. Google Sheets and seed sources are not JSON — they arrive as text columns and are cleaned with the `clean_string` / `clean_integer` macros.

[trecho removido]

**Ephemeral base models:** Some staging models have a helper that does the parsing shared by two sibling staging tables — `stg_base_*` in the NHL domain, `bases/` subfolder in the inflation domain.

[trecho removido]

**Parameter views:** `models/staging/nhl/parameters/vw_stg_request_*.sql` are not standard staging models — they are `materialized_view` query helpers that the Airflow extraction layer reads to determine which records to fetch next. They follow a different convention (`vw_` prefix) intentionally.

**Incremental loading:** Incremental models (`stg_all_play_by_play`, `stg_all_games_details`) use `delete+insert` strategy with composite unique keys. Always use PostgreSQL date arithmetic (`- interval '3 days'`), not `dateadd()` (Snowflake syntax).

**Index post-hooks:** Staging tables add indexes in `post_hook` using `CREATE INDEX IF NOT EXISTS`. Composite indexes exist on high-cardinality join keys (`game_id`, `event_id`, `game_date`).

[trecho removido]

### Schema/YAML files

- `models/staging/_sources.yml` — all 36 raw source tables
- `models/staging/<domain>/_schema.yml` — staging documentation and tests, one file per domain folder
- `models/intermediate/<domain>/_schema.yml` — intermediate documentation and tests
- `models/marts/<domain>/_schema.yml` — mart documentation
[trecho removido]

[trecho removido]

## Dependencies

- `dbt-core ^1.10.0`, `dbt-postgres ^1.10.0`
- `dbt-labs/dbt_utils 1.3.3` — `unique_combination_of_columns` generic test, `pivot` and `get_column_values`
- `calogica/dbt_date` — `get_date_dimension` macro behind `int_dates`
- `sqlfluff ^3.5.0` — SQL linting with dbt templating support

## Known Gaps (fora do escopo atual)

[trecho removido]
- Sources sem `freshness:` — nenhuma source em `_sources.yml` tem alerta de dados desatualizados configurado.
- Domínio NHL desabilitado (`+enabled: false`): `stg_all_players.sql` duplica ~45 linhas de extração JSON entre `regular` e `playoffs`, e `stg_all_games_details` usa incremental por `game_id > max(game_id)`, que não cobre backfills.

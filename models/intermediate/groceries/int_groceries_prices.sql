{{
  config(
    tags = ['groceries', 'intermediate'],
  )
}}

WITH
-- O site às vezes devolve o mesmo sku duas vezes no dia, uma delas com preço zerado.
daily AS (
    SELECT DISTINCT ON (sku, created_date)
        created_date,
        sku,
        high_price,
        low_price
    FROM {{ ref('stg_atacadao') }}
    WHERE high_price > 0
    ORDER BY sku ASC, created_date ASC, high_price ASC, low_price ASC
),

with_windows AS (
    SELECT
        created_date,
        sku,
        high_price,
        low_price,

        FIRST_VALUE(high_price) OVER (
            PARTITION BY sku
            ORDER BY created_date ASC
        ) AS first_price,

        {{ price_history_windows(['sku'], 'high_price') }}
    FROM daily
),

final AS (
    SELECT
        created_date,
        sku,
        high_price,
        low_price,
        observation_order,
        first_price,
        prev_price,
        prev_observed_at,
        min_price_before,
        first_observed_at,
        last_observed_at,
        reference_date,
        total_observations,
        min_price_ever,
        max_price_ever,
        avg_price_ever,

        {{ price_history_flags('high_price', stale_after_days=45) }},
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM with_windows
)

SELECT * FROM final

{{
  config(
    tags = ['groceries', 'presentation'],
  )
}}

WITH
prices AS (
    SELECT * FROM {{ ref('fct_products') }}
),

products AS (
    SELECT * FROM {{ ref('dim_products') }}
),

measures AS (
    SELECT
        product_sk,
        CASE unity_type
            WHEN 'weight' THEN 'kg'
            WHEN 'volume' THEN 'litre'
            ELSE 'unit'
        END AS measure_unit,
        -- O site escreve 1.150 g como '1,150g'.
        pack_units * unity_value
        / CASE
            WHEN product_unity ~ '^\d,\d{3}\s*(g|ml)$' THEN 1
            WHEN unit_normalized IN ('gram', 'millilitre') THEN 1000
            ELSE 1
        END AS measure_quantity
    FROM products
),

final AS (
    SELECT
        t1.created_date,
        t1.product_sk,
        t2.product_name,
        t2.category,
        t2.brand_name,
        t2.product_unity,
        t2.unity_value_normalized,
        t2.unit_normalized,
        t2.unity_type,
        t2.pack_units,

        t1.high_price,
        t1.low_price,
        t3.measure_unit,
        ROUND(t1.high_price / NULLIF(t3.measure_quantity, 0), 2)        AS price_per_measure,

        t1.observation_order,
        t1.prev_price,
        t1.prev_observed_at,
        t1.price_change,
        ROUND(100 * t1.price_change / NULLIF(t1.prev_price, 0), 1)      AS price_change_pct,
        t1.first_price,
        ROUND(100 * (t1.high_price / NULLIF(t1.first_price, 0) - 1), 1) AS price_change_since_first_pct,
        t1.min_price_before,
        t1.is_price_drop,
        t1.is_price_increase,
        t1.is_record_low,

        t1.is_latest_observation,
        t1.is_stale_price,
        t1.first_observed_at,
        t1.last_observed_at,
        t1.total_observations,
        t1.min_price_ever,
        t1.max_price_ever,
        t1.avg_price_ever,
        '{{ run_started_at }}'::TIMESTAMPTZ                             AS model_run_at
    FROM prices AS t1
    INNER JOIN products AS t2
        ON t1.product_sk = t2.product_sk
    INNER JOIN measures AS t3
        ON t1.product_sk = t3.product_sk
)

SELECT * FROM final

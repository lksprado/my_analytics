{{
  config(
    tags = ['groceries', 'marts'],
  )
}}

WITH
prices AS (
    SELECT * FROM {{ ref('int_groceries_prices') }}
),

products AS (
    SELECT * FROM {{ ref('dim_products') }}
),

final AS (
    SELECT
        t1.created_date,
        t2.product_sk,
        t1.high_price,
        t1.low_price,
        t1.observation_order,
        t1.first_price,
        t1.prev_price,
        t1.prev_observed_at,
        t1.days_since_prev_observation,
        t1.price_change,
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
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM prices AS t1
    LEFT JOIN products AS t2
        ON t1.sku = t2.sku
)

SELECT * FROM final

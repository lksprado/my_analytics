{{
  config(
    tags = ['groceries', 'presentation'],
  )
}}

WITH
prices AS (
    SELECT * FROM {{ ref('groceries') }}
),

current_prices AS (
    SELECT *
    FROM prices
    WHERE is_latest_observation
        AND NOT is_stale_price
),

-- Compara só com observações anteriores: incluir a atual faria todo preço empatar consigo mesmo.
history AS (
    SELECT
        t1.product_sk,
        COUNT(*)                                                                     AS previous_observations,
        MAX(t2.high_price)                                                           AS previous_max_price,
        (PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY t2.high_price))::NUMERIC(10, 2) AS previous_median_price,
        MAX(t2.created_date) FILTER (WHERE t2.high_price <= t1.high_price)           AS last_time_this_cheap,
        ROUND(100.0 * AVG((t2.high_price > t1.high_price)::INT), 1)                  AS pct_observations_more_expensive
    FROM current_prices AS t1
    INNER JOIN prices AS t2
        ON t1.product_sk = t2.product_sk
        AND t2.created_date < t1.created_date
    GROUP BY t1.product_sk
),

classified AS (
    SELECT
        t1.*,
        t2.previous_observations,
        t2.previous_max_price,
        t2.previous_median_price,
        t2.last_time_this_cheap,
        t2.pct_observations_more_expensive,
        CASE
            WHEN t1.high_price < t1.min_price_before THEN 1
            WHEN t1.high_price = t1.min_price_before THEN 2
            WHEN t1.high_price <= t1.min_price_before * 1.05 THEN 3
        END AS tier_order
    FROM current_prices AS t1
    INNER JOIN history AS t2
        ON t1.product_sk = t2.product_sk
    -- Perto do mínimo não basta: um produto que passa a maior parte do tempo nesse preço não está em oportunidade.
    WHERE t2.previous_observations >= 3
        AND t1.high_price < t2.previous_median_price
),

final AS (
    SELECT
        ROW_NUMBER() OVER (
            ORDER BY
                tier_order ASC,
                (1 - high_price / previous_median_price) DESC,
                product_name ASC,
                product_sk ASC
        )                                                              AS ranking,
        CASE tier_order
            WHEN 1 THEN 'new low'
            WHEN 2 THEN 'ties the low'
            WHEN 3 THEN 'up to 5% above the low'
        END                                                            AS opportunity_tier,
        product_sk,
        product_name,
        category,
        brand_name,
        created_date,

        high_price,
        low_price,
        measure_unit,
        price_per_measure,
        prev_price,
        min_price_before                                               AS previous_min_price,
        previous_median_price,
        previous_max_price,
        previous_median_price - high_price                             AS savings_vs_median,
        ROUND(100 * (1 - high_price / previous_median_price), 1)       AS savings_vs_median_pct,
        ROUND(100 * (high_price / NULLIF(min_price_before, 0) - 1), 1) AS pct_above_previous_min,
        last_time_this_cheap,
        pct_observations_more_expensive,

        previous_observations,
        first_observed_at,
        '{{ run_started_at }}'::TIMESTAMPTZ                            AS model_run_at
    FROM classified
    WHERE tier_order IS NOT NULL
)

SELECT * FROM final

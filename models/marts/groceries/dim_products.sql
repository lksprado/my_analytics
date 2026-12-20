{{
  config(
    tags = ['groceries', 'marts'],
  )
}}

WITH
reduced AS (
    SELECT
        sku,
        category,
        product_unity,
        unit_normalized,
        brand_name,
        unity_type,
        unity_value,
        unity_value_normalized,
        product_name,
        LENGTH(product_name) AS num_name,
        MAX(created_date)    AS last_seen_at
    FROM {{ ref('stg_atacadao') }}
    GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9
),

ranked AS (
    SELECT
        *,
        -- Nomes do mesmo tamanho empatam: vale o mais recente, senão a embalagem muda a cada run.
        ROW_NUMBER() OVER (
            PARTITION BY sku
            ORDER BY num_name DESC, last_seen_at DESC, product_name ASC, category ASC, brand_name ASC
        ) AS rn
    FROM reduced
),

final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(["'atacadao'", "sku"]) }} AS product_sk,
        sku,
        category,
        brand_name,
        product_unity,
        ROUND(unity_value_normalized, 0)                              AS unity_value_normalized,
        unit_normalized,
        unity_type,
        unity_value,
        CASE
            WHEN unity_type IN ('weight', 'volume') THEN {{ product_pack_units('product_name') }}
            ELSE 1
        END                                                           AS pack_units,
        product_name,
        '{{ run_started_at }}'::TIMESTAMPTZ                           AS model_run_at
    FROM ranked
    WHERE rn = 1
)

SELECT * FROM final

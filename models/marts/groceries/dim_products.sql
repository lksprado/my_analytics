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
        -- Unidades dentro da embalagem: '36x56g', '4 un de 90g', 'com 4 de 90g'. Sem isso, o preço por kg sairia multiplicado.
        CASE
            WHEN unity_type IN ('weight', 'volume')
                THEN COALESCE(
                        NULLIF(
                            COALESCE(
                                SUBSTRING(LOWER(product_name) FROM '\m(\d{1,4})\s*x\s*\d+(?:[.,]\d+)?\s*(?:kg|g|gramas?|ml|l|litros?)\M'),
                                SUBSTRING(LOWER(product_name) FROM '\m(\d{1,4})\s*(?:un|und|unid|unidades?|latas?|garrafas?|saches?|pacotes?|barras?)\s+(?:de\s+|com\s+|x\s+)?\d+(?:[.,]\d+)?\s*(?:kg|g|gramas?|ml|l|litros?)\M'),
                                SUBSTRING(LOWER(product_name) FROM '(?:c/|com)\s*(\d{1,4})\s+de\s+\d+(?:[.,]\d+)?\s*(?:kg|g|gramas?|ml|l|litros?)\M')
                            )::INT, 0
                        ), 1
                    )
            ELSE 1
        END                                                           AS pack_units,
        product_name,
        '{{ run_started_at }}'::TIMESTAMPTZ                           AS model_run_at
    FROM ranked
    WHERE rn = 1
)

SELECT * FROM final

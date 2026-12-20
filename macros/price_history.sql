{#-
    Histórico de preço por produto, comum a books e groceries. Uso em dois passos: as janelas em uma CTE
    e as colunas derivadas na CTE seguinte, que lê os nomes gerados aqui.
-#}
{% macro price_history_windows(partition_by, price, date='created_date') -%}
    {%- set produto = partition_by | join(', ') -%}
        ROW_NUMBER() OVER (
            PARTITION BY {{ produto }}
            ORDER BY {{ date }} ASC
        ) AS observation_order,

        LAG({{ price }}) OVER (
            PARTITION BY {{ produto }}
            ORDER BY {{ date }} ASC
        ) AS prev_price,

        LAG({{ date }}) OVER (
            PARTITION BY {{ produto }}
            ORDER BY {{ date }} ASC
        ) AS prev_observed_at,

        MIN({{ price }}) OVER (
            PARTITION BY {{ produto }}
            ORDER BY {{ date }} ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS min_price_before,

        MAX({{ date }}) OVER (PARTITION BY {{ produto }})                  AS last_observed_at,
        MIN({{ date }}) OVER (PARTITION BY {{ produto }})                  AS first_observed_at,
        COUNT(*) OVER (PARTITION BY {{ produto }})                         AS total_observations,
        MIN({{ price }}) OVER (PARTITION BY {{ produto }})                 AS min_price_ever,
        MAX({{ price }}) OVER (PARTITION BY {{ produto }})                 AS max_price_ever,
        AVG({{ price }}) OVER (PARTITION BY {{ produto }})::NUMERIC(10, 2) AS avg_price_ever,
        MAX({{ date }}) OVER ()                                            AS reference_date
{%- endmacro %}


{#- stale_after_days depende da cadência da coleta de cada loja. -#}
{% macro price_history_flags(price, stale_after_days, date='created_date') -%}
        ({{ date }} - prev_observed_at)               AS days_since_prev_observation,
        ({{ price }} - prev_price)                    AS price_change,
        ({{ date }} = last_observed_at)               AS is_latest_observation,

        COALESCE({{ price }} < prev_price, FALSE)       AS is_price_drop,
        COALESCE({{ price }} > prev_price, FALSE)       AS is_price_increase,

        COALESCE({{ price }} < min_price_before, FALSE) AS is_record_low,

        (reference_date - last_observed_at)           AS days_since_last_observed,
        ((reference_date - last_observed_at) > {{ stale_after_days }}) AS is_stale_price,

        ({{ price }} - min_price_ever)                AS price_vs_min_ever,

        CASE
            WHEN min_price_ever > 0
                THEN ROUND(100.0 * ({{ price }} - min_price_ever) / min_price_ever, 2)
        END                                           AS pct_above_min_ever,

        ({{ price }} <= min_price_ever)               AS is_at_record_low
{%- endmacro %}

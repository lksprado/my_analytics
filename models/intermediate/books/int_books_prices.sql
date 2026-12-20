{{
  config(
    tags = ['livros','intermediate'],
    )
}}

WITH
legado AS (
    SELECT * FROM {{ ref('stg_vide_all_books_legacy') }}
),

home AS (
    SELECT * FROM {{ ref('stg_vide_home_featured') }}
),

categorias AS (
    SELECT * FROM {{ ref('stg_vide_category_pages') }}
),

unioned AS (
    SELECT
        created_date,
        name,
        author,
        price_old,
        price_new,
        discount
    FROM legado
    UNION ALL
    SELECT
        created_date,
        name,
        author,
        price_old,
        price_new,
        discount
    FROM home
    UNION ALL
    SELECT
        created_date,
        name,
        author,
        price_old,
        price_new,
        discount
    FROM categorias
),

-- As três fontes se sobrepõem; quando divergem no mesmo dia vale o menor preço.
diario AS (
    SELECT DISTINCT ON (name, author, created_date)
        created_date,
        name,
        author,
        price_old,
        price_new,
        discount
    FROM unioned
    WHERE price_new IS NOT NULL
    ORDER BY name ASC, author ASC, created_date ASC, price_new ASC
),

com_janelas AS (
    SELECT
        created_date,
        name,
        author,
        price_old,
        price_new,
        discount,

        -- A coleta alterna ~30 destaques diários com varreduras do catálogo inteiro:
        -- ancorar em max(created_date) global enxergaria menos de 1% dos livros.
        {{ price_history_windows(['name', 'author'], 'price_new') }}
    FROM diario
),

final AS (
    SELECT
        created_date,
        name,
        author,
        price_old,
        price_new,
        discount,
        observation_order,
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

        {{ price_history_flags('price_new', stale_after_days=7) }},
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM com_janelas
)

SELECT * FROM final

{{
  config(
    tags = ['economia', 'staging'],
  )
}}

WITH
source AS (SELECT * FROM {{ source('census', 'bfs_mensal') }}),

renamed AS (
    SELECT
        MAKE_DATE(ano::INT, mes::INT, 1)                   AS mes_referencia,
        sa = 'A'                                           AS ajuste_sazonal,
        -- Mesmos códigos de setor das demais fontes do Census.
        CASE naics_sector
            WHEN 'TOTAL' THEN '00'
            WHEN 'NAICSMNF' THEN '31-33'
            WHEN 'NAICSRET' THEN '44-45'
            WHEN 'NAICSTW' THEN '48-49'
            WHEN 'NONAICS' THEN 'Unclassified'
            ELSE REPLACE(naics_sector, 'NAICS', '')
        END                                                AS naics,
        series                                             AS serie,
        geo                                                AS geografia,
        CASE WHEN valor ~ '^[0-9]' THEN valor::NUMERIC END AS valor,
        CASE WHEN valor !~ '^[0-9]' THEN valor END         AS valor_marca,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ                AS model_run_at
    FROM source
)

SELECT * FROM renamed

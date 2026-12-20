{{
  config(
    tags = ['economia', 'staging'],
  )
}}

WITH
source AS (SELECT * FROM {{ source('census', 'bfs_semanal') }}),

renamed AS (
    SELECT
        ano::INT                            AS ano,
        semana::INT                         AS semana,
        inicio_semana::DATE                 AS semana_inicio,
        fim_semana::DATE                    AS semana_fim,
        naics,
        nivel::INT                          AS naics_nivel,
        naics_descricao,
        valor::INT                          AS pedidos,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM source
)

SELECT * FROM renamed

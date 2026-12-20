{{
  config(
    tags = ['economia', 'staging'],
  )
}}

WITH
source AS (SELECT * FROM {{ source('census', 'nes') }}),

renamed AS (
    SELECT
        ano::INT                            AS ano,
        naics,
        {{ census_naics_nivel('naics') }}   AS naics_nivel,
        naics_descricao,
        naics_versao::INT                   AS naics_versao,
        {{ census_valor('nestab') }}        AS negocios,
        {{ census_valor('nrcptot') }}       AS receita_mil_usd,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM source
)

SELECT * FROM renamed

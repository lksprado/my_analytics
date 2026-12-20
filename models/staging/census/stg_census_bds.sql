{{
  config(
    tags = ['economia', 'staging'],
  )
}}

WITH
source AS (SELECT * FROM {{ source('census', 'bds') }}),

renamed AS (
    SELECT
        ano::INT                            AS ano,
        naics,
        {{ census_naics_nivel('naics') }}   AS naics_nivel,
        naics_descricao,
        faixa_tamanho,
        faixa_tamanho_descricao,
        {{ census_valor('firm') }}          AS firmas,
        firm_f                              AS firmas_marca,
        {{ census_valor('estab') }}         AS estabelecimentos,
        {{ census_valor('emp') }}           AS empregados,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM source
)

SELECT * FROM renamed

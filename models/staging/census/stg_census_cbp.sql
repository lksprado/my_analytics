{{
  config(
    tags = ['economia', 'staging'],
  )
}}

WITH
source AS (SELECT * FROM {{ source('census', 'cbp') }}),

renamed AS (
    SELECT
        ano::INT                            AS ano,
        naics,
        {{ census_naics_nivel('naics') }}   AS naics_nivel,
        naics_descricao,
        naics_versao::INT                   AS naics_versao,
        -- O Census renomeou a faixa "1 a 4" para "menos de 5" em 2017; é o mesmo grupo.
        CASE
            WHEN faixa_tamanho = '212' THEN '210'
            ELSE faixa_tamanho
        END                                 AS faixa_tamanho,
        CASE
            WHEN faixa_tamanho = '212' THEN 'Establishments with less than 5 employees'
            ELSE faixa_tamanho_descricao
        END                                 AS faixa_tamanho_descricao,
        {{ census_valor('estab') }}         AS estabelecimentos,
        {{ census_valor('emp') }}           AS empregados,
        emp_f                               AS empregados_marca,
        {{ census_valor('payann') }}        AS folha_anual_mil_usd,
        payann_f                            AS folha_anual_marca,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM source
)

SELECT * FROM renamed

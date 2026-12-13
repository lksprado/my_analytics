{{ config(
    tags=['eleicoes', 'staging']
) }}

WITH source AS (
    SELECT * FROM {{ source('tse', 'receitas_doador_originario') }}
),

renamed AS (
    SELECT
        ano::INT                                                                         AS ano_eleicao,
        conjunto,
        arquivo,
        CASE conjunto
            WHEN 'candidatos' THEN 'CANDIDATO'
            WHEN 'orgaos_partidarios' THEN 'ORGAO_PARTIDARIO'
        END                                                                              AS tipo_prestador,

        {{ tse_inteiro("cd_eleicao") }}                                                  AS eleicao_id,
        {{ tse_nulo("ds_eleicao") }}                                                     AS eleicao,
        {{ tse_inteiro("cd_tipo_eleicao") }}                                             AS tipo_eleicao_codigo,
        {{ tse_nulo("nm_tipo_eleicao") }}                                                AS tipo_eleicao,
        {{ tse_data("dt_eleicao") }}                                                     AS data_eleicao,
        {{ tse_inteiro("st_turno") }}                                                    AS turno,
        {{ tse_nulo("tp_prestacao_contas") }}                                            AS tipo_prestacao_contas,
        {{ tse_data("dt_prestacao_contas") }}                                            AS data_prestacao_contas,
        {{ tse_timestamp("dt_geracao || ' ' || hh_geracao") }}                           AS gerado_em,

        {{ tse_inteiro("sq_prestador_contas", "BIGINT") }}                               AS prestador_contas_sq,
        {{ tse_nulo("sg_uf") }}                                                          AS uf,

        {{ tse_inteiro("sq_receita", "BIGINT") }}                                        AS receita_sq,
        {{ tse_data("dt_receita") }}                                                     AS data_receita,
        {{ tse_valor("vr_receita") }}                                                    AS valor_receita,
        {{ tse_nulo("ds_receita") }}                                                     AS descricao_receita,

        {{ tse_documento("nr_cpf_cnpj_doador_originario") }}                             AS doador_originario_cpf_cnpj,
        {{ tse_nulo("nm_doador_originario") }}                                           AS doador_originario_nome,
        {{ tse_nulo("nm_doador_originario_rfb") }}                                       AS doador_originario_nome_rfb,
        {{ tse_nulo("tp_doador_originario") }}                                           AS doador_originario_tipo,
        {{ tse_nulo("cd_cnae_doador_originario") }}                                      AS doador_originario_cnae_codigo,
        {{ tse_nulo("ds_cnae_doador_originario") }}                                      AS doador_originario_cnae,

        arquivo_origem,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ                                              AS model_run_at
    FROM source
)

SELECT * FROM renamed

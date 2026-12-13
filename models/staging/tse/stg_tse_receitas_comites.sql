{{ config(
    tags=['eleicoes', 'staging']
) }}

WITH source AS (
    SELECT * FROM {{ source('tse', 'receitas_comites') }}
),

renamed AS (
    SELECT
        ano::INT                                                                         AS ano_eleicao,
        conjunto,
        arquivo,

        {{ tse_inteiro("cod__eleicao") }}                                                AS eleicao_id,
        {{ tse_nulo("desc__eleicao") }}                                                  AS eleicao,
        {{ tse_timestamp("data_e_hora") }}                                               AS gerado_em,

        {{ tse_inteiro("sequencial_comite", "BIGINT") }}                                 AS comite_sq,
        {{ tse_documento("COALESCE(cnpj, nr_cnpj, cnpj_prestador_conta)") }}             AS cnpj_prestador_contas,
        {{ tse_nulo("COALESCE(ds_orgao, tipo_comite)") }}                                AS tipo_comite,
        -- nos comitês de 2006 sg_ue é a UF; em 2004 e 2008 é o código do município
        {{ tse_nulo(
            "COALESCE(sg_uf, uf, sg_ue_sup, sg_ue_superior, CASE WHEN ano = '2006' THEN sg_ue END)"
        ) }}                                                                             AS uf,
        {{ tse_nulo("COALESCE(CASE WHEN ano <> '2006' THEN sg_ue END, numero_ue)") }}    AS unidade_eleitoral_sigla,
        {{ tse_nulo("COALESCE(CASE WHEN ano <> '2006' THEN no_ue END, nm_ue, municipio)") }}
                                                                                         AS unidade_eleitoral,
        {{ tse_inteiro("COALESCE(nr_part, nr_partido)") }}                               AS partido_numero,
        {{ tse_nulo("COALESCE(sg_part, sg_partido, sigla_partido, sigla__partido)") }}   AS partido_sigla,
        {{ tse_nulo("nm_membro") }}                                                      AS presidente_comite_nome,
        {{ tse_documento("nr_cpf") }}                                                    AS presidente_comite_cpf,

        {{ tse_data("COALESCE(dt_receita, data_da_receita)") }}                          AS data_receita,
        {{ tse_valor("COALESCE(vr_receita, valor_receita)") }}                           AS valor_receita,
        {{ tse_inteiro("cd_titulo") }}                                                   AS tipo_receita_codigo,
        -- cd_titulo_trim (2004) repete o código, então 2004 fica sem a descrição do tipo de receita
        {{ tse_nulo("COALESCE(ds_titulo_trim, tipo_receita)") }}                         AS tipo_receita,
        {{ tse_nulo("fonte_recurso") }}                                                  AS fonte_recurso,
        -- em 2002 tp_recurso é a descrição da espécie; em 2004 e 2006 é o código
        {{ tse_inteiro("COALESCE(CASE WHEN ano <> '2002' THEN tp_recurso END, cd_esp_recurso)") }}
                                                                                         AS especie_recurso_codigo,
        {{ tse_nulo(
            "COALESCE(CASE WHEN ano = '2002' THEN tp_recurso END, tp_recurso_decode, CASE WHEN ano = '2006' THEN rv_meaning END, ds_esp_recurso, especie_recurso)"
        ) }}                                                                             AS especie_recurso,
        {{ tse_nulo("descricao_da_receita") }}                                           AS descricao_receita,
        {{ tse_nulo("tipo_do_documento") }}                                              AS tipo_documento,
        {{ tse_nulo("numero_do_documento") }}                                            AS documento_numero,

        {{ tse_documento("COALESCE(cd_cpf_cgc_doa, cd_cpf_cnpj_doador, cpf_cnpj_do_doador)") }}
                                                                                         AS doador_cpf_cnpj,
        {{ tse_nulo("COALESCE(no_doador, nm_doador, nome_do_doador)") }}                 AS doador_nome,
        {{ tse_nulo("nome_do_doador__receita_federal_") }}                               AS doador_nome_rfb,
        -- rv_meaning é o batimento com a RFB em 2004 e a espécie do recurso em 2006
        {{ tse_nulo("COALESCE(CASE WHEN ano = '2004' THEN rv_meaning END, situacaocadastral)") }}
                                                                                         AS doador_situacao_rfb,
        {{ tse_nulo("cod_setor_economico_do_doador") }}                                  AS doador_cnae_codigo,
        {{ tse_nulo("setor_economico_do_doador") }}                                      AS doador_cnae,
        {{ tse_nulo("COALESCE(sg_uf_doador, sg_ue_superior_1, sigla_ue_doador)") }}      AS doador_uf,
        {{ tse_nulo("sg_ue_1") }}                                                        AS doador_municipio_codigo,
        -- no_ue dos comitês de 2006 traz o município do doador, apesar do leiaute dizer UF
        {{ tse_nulo("COALESCE(nm_ue_1, CASE WHEN ano = '2006' THEN no_ue END)") }}       AS doador_municipio,
        {{ tse_inteiro("numero_candidato_doador") }}                                     AS doador_candidato_numero,
        {{ tse_inteiro("numero_partido_doador") }}                                       AS doador_partido_numero,

        {{ tse_documento("cpf_cnpj_do_doador_originario") }}                             AS doador_originario_cpf_cnpj,
        {{ tse_nulo("nome_do_doador_originario") }}                                      AS doador_originario_nome,
        {{ tse_nulo("nome_do_doador_originario__receita_federal_") }}                    AS doador_originario_nome_rfb,
        {{ tse_nulo("tipo_doador_originario") }}                                         AS doador_originario_tipo,
        {{ tse_nulo("setor_economico_do_doador_originario") }}                           AS doador_originario_cnae,

        arquivo_origem,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ                                              AS model_run_at
    FROM source
)

SELECT * FROM renamed

{{ config(
    tags=['eleicoes', 'staging']
) }}

WITH source AS (
    SELECT * FROM {{ source('tse', 'receitas_partidos') }}
),

renamed AS (
    SELECT
        ano::INT                                                                         AS ano_eleicao,
        conjunto,
        arquivo,

        {{ tse_inteiro("cod__eleicao") }}                                                AS eleicao_id,
        {{ tse_nulo("desc__eleicao") }}                                                  AS eleicao,
        {{ tse_inteiro("cd_tipo_eleicao") }}                                             AS tipo_eleicao_codigo,
        {{ tse_nulo("nm_tipo_eleicao") }}                                                AS tipo_eleicao,
        {{ tse_nulo("tp_prestacao_contas") }}                                            AS tipo_prestacao_contas,
        {{ tse_data("dt_prestacao_contas") }}                                            AS data_prestacao_contas,
        {{ tse_timestamp("COALESCE(data_e_hora, dt_geracao || ' ' || hh_geracao)") }}    AS gerado_em,

        {{ tse_inteiro(
            "COALESCE(sq_prestador_contas, sequencial_prestador_conta, sequencial_diretorio)", "BIGINT"
        ) }}                                                                             AS prestador_contas_sq,
        {{ tse_documento("COALESCE(cnpj_prestador_conta, nr_cnpj_prestador_conta)") }}   AS cnpj_prestador_contas,
        {{ tse_nulo("cd_esfera_partidaria") }}                                           AS esfera_partidaria_codigo,
        {{ tse_nulo("COALESCE(tipo_partido, tipo_diretorio, ds_esfera_partidaria)") }}   AS esfera_partidaria,
        {{ tse_nulo("COALESCE(uf, sg_uf)") }}                                            AS uf,
        {{ tse_nulo("COALESCE(sigla_da_ue, numero_ue)") }}                               AS unidade_eleitoral_sigla,
        {{ tse_nulo("COALESCE(nome_da_ue, municipio)") }}                                AS unidade_eleitoral,
        {{ tse_nulo("cd_municipio") }}                                                   AS municipio_codigo,
        {{ tse_nulo("nm_municipio") }}                                                   AS municipio,
        {{ tse_inteiro("nr_partido") }}                                                  AS partido_numero,
        {{ tse_nulo("COALESCE(sigla_partido, sigla__partido, sg_partido)") }}            AS partido_sigla,
        {{ tse_nulo("nm_partido") }}                                                     AS partido_nome,

        {{ tse_inteiro("sq_receita", "BIGINT") }}                                        AS receita_sq,
        {{ tse_data("COALESCE(dt_receita, data_da_receita)") }}                          AS data_receita,
        {{ tse_valor("COALESCE(vr_receita, valor_receita)") }}                           AS valor_receita,
        {{ tse_inteiro("cd_origem_receita") }}                                           AS tipo_receita_codigo,
        {{ tse_nulo("COALESCE(tipo_receita, ds_origem_receita)") }}                      AS tipo_receita,
        {{ tse_inteiro("cd_fonte_receita") }}                                            AS fonte_recurso_codigo,
        {{ tse_nulo("COALESCE(fonte_recurso, ds_fonte_receita)") }}                      AS fonte_recurso,
        {{ tse_inteiro("cd_natureza_receita") }}                                         AS natureza_receita_codigo,
        {{ tse_nulo("ds_natureza_receita") }}                                            AS natureza_receita,
        {{ tse_inteiro("cd_especie_receita") }}                                          AS especie_recurso_codigo,
        {{ tse_nulo("COALESCE(especie_recurso, ds_especie_receita)") }}                  AS especie_recurso,
        {{ tse_nulo("COALESCE(descricao_da_receita, ds_receita)") }}                     AS descricao_receita,
        {{ tse_nulo("COALESCE(numero_recibo_eleitoral, nr_recibo_doacao)") }}            AS recibo_eleitoral_numero,
        {{ tse_nulo("tipo_do_documento") }}                                              AS tipo_documento,
        {{ tse_nulo("COALESCE(numero_do_documento, nr_documento_doacao)") }}             AS documento_numero,

        {{ tse_documento("COALESCE(cpf_cnpj_do_doador, nr_cpf_cnpj_doador)") }}          AS doador_cpf_cnpj,
        {{ tse_nulo("COALESCE(nome_do_doador, nm_doador)") }}                            AS doador_nome,
        {{ tse_nulo("COALESCE(nome_do_doador__receita_federal_, nm_doador_rfb)") }}      AS doador_nome_rfb,
        {{ tse_nulo("COALESCE(cod_setor_economico_do_doador, cd_cnae_doador)") }}        AS doador_cnae_codigo,
        {{ tse_nulo("COALESCE(setor_economico_do_doador, ds_cnae_doador)") }}            AS doador_cnae,
        {{ tse_nulo("COALESCE(sigla_ue_doador, sg_uf_doador)") }}                        AS doador_uf,
        {{ tse_nulo("cd_municipio_doador") }}                                            AS doador_municipio_codigo,
        {{ tse_nulo("nm_municipio_doador") }}                                            AS doador_municipio,
        {{ tse_nulo("cd_esfera_partidaria_doador") }}                                    AS doador_esfera_partidaria_codigo,
        {{ tse_nulo("ds_esfera_partidaria_doador") }}                                    AS doador_esfera_partidaria,
        {{ tse_inteiro("sq_candidato_doador", "BIGINT") }}                               AS doador_candidato_sq,
        {{ tse_inteiro("COALESCE(numero_candidato_doador, nr_candidato_doador)") }}      AS doador_candidato_numero,
        {{ tse_inteiro("cd_cargo_candidato_doador") }}                                   AS doador_cargo_codigo,
        {{ tse_nulo("ds_cargo_candidato_doador") }}                                      AS doador_cargo,
        {{ tse_inteiro("COALESCE(numero_partido_doador, nr_partido_doador)") }}          AS doador_partido_numero,
        {{ tse_nulo("sg_partido_doador") }}                                              AS doador_partido_sigla,
        {{ tse_nulo("nm_partido_doador") }}                                              AS doador_partido_nome,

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

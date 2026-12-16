{{ config(
    tags=['eleicoes', 'staging']
) }}

WITH source AS (
    SELECT * FROM {{ source('tse', 'receitas_candidatos') }}
),

renamed AS (
    SELECT
        ano::INT                                                                         AS ano_eleicao,
        conjunto,
        arquivo,

        {{ tse_inteiro("COALESCE(cd_eleicao, cod__eleicao)") }}                          AS eleicao_id,
        {{ tse_nulo("COALESCE(ds_eleicao, desc__eleicao)") }}                            AS eleicao,
        {{ tse_inteiro("cd_tipo_eleicao") }}                                             AS tipo_eleicao_codigo,
        {{ tse_nulo("nm_tipo_eleicao") }}                                                AS tipo_eleicao,
        {{ tse_data("dt_eleicao") }}                                                     AS data_eleicao,
        {{ tse_inteiro("st_turno") }}                                                    AS turno,
        {{ tse_nulo("tp_prestacao_contas") }}                                            AS tipo_prestacao_contas,
        {{ tse_data("dt_prestacao_contas") }}                                            AS data_prestacao_contas,
        {{ tse_timestamp("COALESCE(data_e_hora, dt_geracao || ' ' || hh_geracao)") }}    AS gerado_em,

        {{ tse_inteiro("sq_prestador_contas", "BIGINT") }}                               AS prestador_contas_sq,
        {{ tse_documento(
            "COALESCE(numero_cnpj_candidato, cd_num_cnpj, cnpj_prestador_conta, nr_cnpj_prestador_conta)"
        ) }}                                                                             AS cnpj_prestador_contas,
        {{ tse_inteiro("COALESCE(sequencial_candidato, sq_candidato)", "BIGINT") }}      AS candidato_sq,
        {{ tse_nulo("COALESCE(sg_uf, uf, sg_ue_sup, unidade_eleitoral_candidato, sg_ue_superior)") }}
                                                                                         AS uf,
        {{ tse_nulo("COALESCE(sg_ue, sigla_da_ue, numero_ue)") }}                        AS unidade_eleitoral_sigla,
        {{ tse_nulo("COALESCE(nm_ue, no_ue, nome_da_ue, municipio)") }}                  AS unidade_eleitoral,
        {{ tse_inteiro("COALESCE(cd_cargo, codigo_cargo)") }}                            AS cargo_codigo,
        {{ tse_nulo("COALESCE(ds_cargo, descricao_cargo, cargo)") }}                     AS cargo,
        {{ tse_inteiro("COALESCE(nr_cand, numero_candidato, nr_candidato)") }}           AS candidato_numero,
        {{ tse_nulo("COALESCE(no_cand, nome_candidato, nm_candidato)") }}                AS candidato_nome,
        {{ tse_documento("COALESCE(cd_num_cpf, cpf_do_candidato, nr_cpf_candidato)") }}  AS candidato_cpf,
        {{ tse_documento("COALESCE(cpf_do_vice_suplente, nr_cpf_vice_candidato)") }}     AS vice_cpf,
        {{ tse_inteiro("COALESCE(nr_part, numero_partido, nr_partido)") }}               AS partido_numero,
        {{ tse_nulo("COALESCE(sg_part, sigla_partido, sigla__partido, sg_partido)") }}   AS partido_sigla,
        {{ tse_nulo("nm_partido") }}                                                     AS partido_nome,
        {{ tse_nulo("COALESCE(sexo, ds_genero)") }}                                      AS genero,
        {{ tse_nulo("ds_cor_raca") }}                                                    AS cor_raca,
        {{ tse_nulo("ds_nr_titulo_eleitor") }}                                           AS titulo_eleitor,
        {{ tse_nulo("nm_adm") }}                                                         AS administrador_financeiro_nome,
        {{ tse_documento("cd_cpf_adm") }}                                                AS administrador_financeiro_cpf,
        {{ tse_nulo("entrega_em_conjunto_") }}                                           AS entrega_em_conjunto,

        {{ tse_inteiro("sq_receita", "BIGINT") }}                                        AS receita_sq,
        {{ tse_data("COALESCE(dt_receita, data_receita, data_da_receita)") }}            AS data_receita,
        {{ tse_valor("COALESCE(vr_receita, valor_receita)") }}                           AS valor_receita,
        {{ tse_inteiro("COALESCE(cd_titulo, codigo_tipo_receita, cd_origem_receita)") }} AS tipo_receita_codigo,
        {{ tse_nulo("COALESCE(ds_titulo_trim, ds_titulo, tipo_receita, ds_origem_receita)") }}
                                                                                         AS tipo_receita,
        {{ tse_inteiro("cd_fonte_receita") }}                                            AS fonte_recurso_codigo,
        {{ tse_nulo("COALESCE(fonte_recurso, ds_fonte_receita)") }}                      AS fonte_recurso,
        {{ tse_inteiro("cd_natureza_receita") }}                                         AS natureza_receita_codigo,
        {{ tse_nulo("ds_natureza_receita") }}                                            AS natureza_receita,
        -- em 2002 tp_recurso é a descrição da espécie; em 2004 é o código
        {{ tse_inteiro(
            "COALESCE(CASE WHEN ano <> '2002' THEN tp_recurso END, codigo_tipo_recurso, cd_esp_recurso, cd_especie_receita)"
        ) }}                                                                             AS especie_recurso_codigo,
        {{ tse_nulo(
            "COALESCE(CASE WHEN ano = '2002' THEN tp_recurso END, tp_recurso_decode, descricao_tipo_recurso, ds_esp_recurso, especie_recurso, ds_especie_receita)"
        ) }}                                                                             AS especie_recurso,
        {{ tse_nulo("COALESCE(descricao_da_receita, ds_receita)") }}                     AS descricao_receita,
        {{ tse_nulo("ds_natureza_recurso_estimavel") }}                                  AS natureza_recurso_estimavel,
        {{ tse_nulo("COALESCE(numero_recibo_eleitoral, nr_recibo_doacao)") }}            AS recibo_eleitoral_numero,
        {{ tse_nulo("COALESCE(numero_do_documento, nr_documento_doacao)") }}             AS documento_numero,

        {{ tse_documento(
            "COALESCE(cd_cpf_cgc, cd_cpf_cgc_doa, numero_cpf_cgc_doador, cd_cpf_cnpj_doador, cpf_cnpj_do_doador, nr_cpf_cnpj_doador)"
        ) }}                                                                             AS doador_cpf_cnpj,
        {{ tse_nulo("COALESCE(no_doador, nome_doador, nm_doador, nome_do_doador)") }}    AS doador_nome,
        {{ tse_nulo("COALESCE(nome_do_doador__receita_federal_, nm_doador_rfb)") }}      AS doador_nome_rfb,
        {{ tse_nulo("COALESCE(rv_meaning, situacao_cadastral, situacaocadastral)") }}    AS doador_situacao_rfb,
        {{ tse_nulo("COALESCE(cod_setor_economico_do_doador, cd_cnae_doador)") }}        AS doador_cnae_codigo,
        {{ tse_nulo("COALESCE(setor_economico_do_doador, ds_cnae_doador)") }}            AS doador_cnae,
        {{ tse_nulo("COALESCE(sg_uf_doador, unidade_eleitoral_doador, sg_ue_superior_1, sigla_ue_doador)") }}
                                                                                         AS doador_uf,
        {{ tse_nulo("COALESCE(sg_ue_1, cd_municipio_doador)") }}                         AS doador_municipio_codigo,
        {{ tse_nulo("COALESCE(nm_ue_1, nm_municipio_doador)") }}                         AS doador_municipio,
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

{{ config(
    tags=["politica"]
) }}

WITH
deputados AS (
    SELECT
        *,
        'CAMARA' AS casa
    FROM {{ ref('stg_ranking_deputados') }}
),

senadores AS (
    SELECT
        *,
        'SENADO' AS casa
    FROM {{ ref('stg_ranking_senadores') }}
),

unioned AS (
    SELECT
        casa,
        ranking_id_nk,
        congresso_id_fk,
        nome,
        nome_civil,
        partido,
        situacao,
        slug,
        uf,
        composicao_pontuacao_anos,
        composicao_pontuacao_pontuacao           AS pontuacao_geral,
        composicao_pontuacao_ranking_geral       AS ranking_geral,
        composicao_pontuacao_ranking_casa        AS ranking_casa,
        composicao_pontuacao_ranking_partido     AS ranking_partido,
        composicao_pontuacao_ranking_estado      AS ranking_estado,
        composicao_pontuacao_ranking_casa_estado AS ranking_casa_estado
    FROM deputados
    UNION ALL
    SELECT
        casa,
        ranking_id_nk,
        congresso_id_fk,
        nome,
        nome_civil,
        partido,
        situacao,
        slug,
        uf,
        composicao_pontuacao_anos,
        composicao_pontuacao_pontuacao,
        composicao_pontuacao_ranking_geral,
        composicao_pontuacao_ranking_casa,
        composicao_pontuacao_ranking_partido,
        composicao_pontuacao_ranking_estado,
        composicao_pontuacao_ranking_casa_estado
    FROM senadores
)

SELECT
    t1.casa,
    t1.ranking_id_nk,
    t1.congresso_id_fk,
    t1.nome,
    t1.nome_civil,
    t1.partido,
    t1.situacao,
    t1.slug,
    t2.uf,
    t1.composicao_pontuacao_anos,
    t1.pontuacao_geral,
    t1.ranking_geral,
    t1.ranking_casa,
    t1.ranking_partido,
    t1.ranking_estado,
    t1.ranking_casa_estado,
    '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
FROM unioned AS t1
-- O Ranking traz a UF por extenso; grafia desconhecida fica nula.
LEFT JOIN {{ ref('seed_ufs') }} AS t2
    ON t1.uf = {{ clean_string('t2.nome_uf', 'upper') }}

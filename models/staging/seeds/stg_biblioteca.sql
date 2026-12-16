{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        {{ clean_string("livros", 'lower') }}          AS name,
        {{ clean_string("autor", 'lower') }}           AS author,
        {{ clean_string("tipo", 'lower') }}            AS type,
        {{ clean_string("categoria", 'lower') }}       AS category,
        {{ clean_string("subcategoria", 'lower') }}    AS subcategory,
        {{ clean_string("lingua_original", 'lower') }} AS original_language,
        {{ clean_string("pais_autor", 'lower') }}      AS author_country,
        isbn,
        '{{ run_started_at }}'::TIMESTAMPTZ            AS model_run_at
    FROM {{ ref('seed_biblioteca') }}
)

SELECT * FROM source

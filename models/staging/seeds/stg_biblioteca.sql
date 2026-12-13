{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        {{ clean_string("livros", 'lower') }} AS name,
        {{ clean_string("autor", 'lower') }}  AS author,
        {{ clean_string("tipo", 'lower') }}   AS type,
        TRIM(livros)                          AS original_name,
        TRIM(autor)                           AS original_author,
        -- isbn 0 marca livro sem ISBN cadastrado
        NULLIF(TRIM(isbn), '0')               AS isbn,
        '{{ run_started_at }}'::TIMESTAMPTZ   AS model_run_at
    FROM {{ ref('seed_biblioteca') }}
)

SELECT * FROM source

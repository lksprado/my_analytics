{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        NULLIF(TRIM(isbn_consultado), '')                     AS isbn_consultado,
        NULLIF(TRIM(isbn), '')                                AS isbn,
        NULLIF(TRIM(provider), '')                            AS provider,
        NULLIF(TRIM(title), '')                               AS title,
        NULLIF(TRIM(subtitle), '')                            AS subtitle,
        NULLIF(TRIM(authors), '')                             AS authors,
        NULLIF(TRIM(publisher), '')                           AS publisher,
        NULLIF(TRIM(location), '')                            AS location,
        NULLIF(TRIM(year), '')::INT                           AS year,
        -- a CBL devolve 0 quando não sabe o número de páginas
        NULLIF(NULLIF(TRIM(page_count), '')::INT, 0)          AS page_count,
        LOWER(NULLIF(TRIM(format), ''))                       AS format,
        NULLIF(TRIM(synopsis), '')                            AS synopsis,
        NULLIF(TRIM(subjects), '')                            AS subjects,
        NULLIF(TRIM(width), '')::NUMERIC                      AS width,
        NULLIF(TRIM(height), '')::NUMERIC                     AS height,
        LOWER(NULLIF(TRIM(dimension_unit), ''))               AS dimension_unit,
        NULLIF(TRIM(retail_price), '')::NUMERIC               AS retail_price,
        NULLIF(TRIM(cover_url), '')                           AS cover_url,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ                   AS model_run_at
    FROM {{ source('brasilapi', 'livros') }}
)

SELECT * FROM source

{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        loaded_at_utc,
        NULLIF(TRIM(year), '')::INT                  AS year,
        NULLIF(TRIM(width), '')::NUMERIC             AS width,
        NULLIF(TRIM(height), '')::NUMERIC            AS height,
        NULLIF(TRIM(retail_price), '')::NUMERIC      AS retail_price,
        NULLIF(TRIM(isbn_consultado), '')            AS isbn_consultado,
        NULLIF(TRIM(isbn), '')                       AS isbn,
        NULLIF(TRIM(provider), '')                   AS provider,
        NULLIF(TRIM(title), '')                      AS title,
        NULLIF(TRIM(subtitle), '')                   AS subtitle,
        NULLIF(TRIM(authors), '')                    AS authors,
        NULLIF(TRIM(publisher), '')                  AS publisher,
        NULLIF(TRIM(location), '')                   AS location,
        NULLIF(NULLIF(TRIM(page_count), '')::INT, 0) AS page_count,
        LOWER(NULLIF(TRIM(format), ''))              AS format,
        NULLIF(TRIM(synopsis), '')                   AS synopsis,
        NULLIF(TRIM(subjects), '')                   AS subjects,
        LOWER(NULLIF(TRIM(dimension_unit), ''))      AS dimension_unit,
        NULLIF(TRIM(cover_url), '')                  AS cover_url
    FROM {{ source('brasilapi', 'livros') }}
),

renamed AS (
    SELECT
        {{ clean_string('isbn', 'lower') }}           AS isbn,
        {{ clean_string('provider', 'lower') }}       AS provider,
        {{ clean_string('title', 'lower') }}          AS title,
        {{ clean_string('subtitle', 'lower') }}       AS subtitle,
        {{ clean_string('authors', 'lower') }}        AS authors,
        {{ clean_string('publisher', 'lower') }}      AS publisher,
        {{ clean_string('location', 'lower') }}       AS location,
        year,
        page_count,
        {{ clean_string('format', 'lower') }}         AS format,
        {{ clean_string('synopsis', 'lower') }}       AS synopsis,
        {{ clean_string('subjects', 'lower') }}       AS subjects,
        width,
        height,
        {{ clean_string('dimension_unit', 'lower') }} AS dimension_unit,
        retail_price,
        cover_url,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ           AS model_run_at
    FROM source
)

SELECT * FROM renamed

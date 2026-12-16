{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        {{ clean_string("titulo", 'lower') }}                       AS seed_name,
        {{ clean_string("autor", 'lower') }}                        AS seed_author,
        SUBSTRING(published_date FROM '\d{4}')::INT                 AS published_year,
        loaded_at_utc,
        NULLIF(TRIM(busca), '')                                     AS search_method,
        NULLIF(TRIM(id), '')                                        AS google_book_id,
        NULLIF(TRIM(title), '')                                     AS title,
        NULLIF(TRIM(subtitle), '')                                  AS subtitle,
        NULLIF(TRIM(authors), '')                                   AS authors,
        NULLIF(TRIM(publisher), '')                                 AS publisher,
        CASE
            WHEN published_date ~ '^\d{4}-\d{2}-\d{2}$' THEN published_date::DATE
        END                                                         AS published_date,
        NULLIF(NULLIF(TRIM(page_count), '')::INT, 0)                AS page_count,
        NULLIF(TRIM(categories), '')                                AS categories,
        LOWER(SPLIT_PART(NULLIF(TRIM(language), ''), '-', 1))       AS language,
        NULLIF(TRIM(isbn_10), '')                                   AS isbn_10,
        NULLIF(TRIM(isbn_13), '')                                   AS isbn_13,
        NULLIF(TRIM(description), '')                               AS description,
        REPLACE(NULLIF(TRIM(thumbnail), ''), 'http://', 'https://') AS thumbnail_url,
        NULLIF(TRIM(info_link), '')                                 AS info_link
    FROM {{ source('google_books', 'livros') }}
),

renamed AS (
    SELECT
        seed_name,
        seed_author,
        {{ clean_string('search_method', 'lower') }} AS search_method,
        google_book_id,
        {{ clean_string('title', 'lower') }}         AS title,
        {{ clean_string('subtitle', 'lower') }}      AS subtitle,
        {{ clean_string('authors', 'lower') }}       AS authors,
        {{ clean_string('publisher', 'lower') }}     AS publisher,
        published_year,
        published_date,
        page_count,
        {{ clean_string('categories', 'lower') }}    AS categories,
        {{ clean_string('language', 'lower') }}      AS language,
        CASE
            WHEN LENGTH(isbn_10) = 13 THEN RIGHT(isbn_13, 10)
            ELSE isbn_10
        END                                          AS isbn_10,
        isbn_13,
        {{ clean_string('description', 'lower') }}   AS description,
        thumbnail_url,
        info_link,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ          AS model_run_at
    FROM source
)

SELECT
    COALESCE(isbn_13, isbn_10) AS isbn,
    *
FROM renamed

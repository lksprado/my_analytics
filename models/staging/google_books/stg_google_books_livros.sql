{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        {{ clean_string("titulo", 'lower') }}                          AS seed_name,
        {{ clean_string("autor", 'lower') }}                           AS seed_author,
        NULLIF(TRIM(busca), '')                                        AS search_method,
        NULLIF(TRIM(id), '')                                           AS google_book_id,
        NULLIF(TRIM(title), '')                                        AS title,
        NULLIF(TRIM(subtitle), '')                                     AS subtitle,
        NULLIF(TRIM(authors), '')                                      AS authors,
        NULLIF(TRIM(publisher), '')                                    AS publisher,
        SUBSTRING(published_date FROM '\d{4}')::INT                    AS published_year,
        CASE
            WHEN published_date ~ '^\d{4}-\d{2}-\d{2}$' THEN published_date::DATE
        END                                                            AS published_date,
        NULLIF(NULLIF(TRIM(page_count), '')::INT, 0)                   AS page_count,
        NULLIF(TRIM(categories), '')                                   AS categories,
        LOWER(SPLIT_PART(NULLIF(TRIM(language), ''), '-', 1))          AS language,
        NULLIF(TRIM(isbn_10), '')                                      AS isbn_10,
        NULLIF(TRIM(isbn_13), '')                                      AS isbn_13,
        NULLIF(TRIM(description), '')                                  AS description,
        REPLACE(NULLIF(TRIM(thumbnail), ''), 'http://', 'https://')    AS thumbnail_url,
        NULLIF(TRIM(info_link), '')                                    AS info_link,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ                            AS model_run_at
    FROM {{ source('google_books', 'livros') }}
)

SELECT * FROM source

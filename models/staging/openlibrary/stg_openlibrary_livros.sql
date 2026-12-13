{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        NULLIF(TRIM(isbn_consultado), '')                     AS isbn_consultado,
        NULLIF(TRIM(openlibrary_id), '')                      AS openlibrary_id,
        NULLIF(TRIM(title), '')                               AS title,
        NULLIF(TRIM(subtitle), '')                            AS subtitle,
        NULLIF(TRIM(by_statement), '')                        AS by_statement,
        NULLIF(TRIM(authors), '')                             AS authors,
        NULLIF(TRIM(publishers), '')                          AS publishers,
        NULLIF(TRIM(publish_places), '')                      AS publish_places,
        NULLIF(TRIM(publish_date), '')                        AS publish_date,
        -- data de publicação vem em formatos livres (2018, Nov 13, 2016, 12 agosto 2015)
        SUBSTRING(publish_date FROM '\d{4}')::INT             AS publish_year,
        NULLIF(NULLIF(TRIM(number_of_pages), '')::INT, 0)     AS number_of_pages,
        NULLIF(TRIM(pagination), '')                          AS pagination,
        NULLIF(TRIM(subjects), '')                            AS subjects,
        NULLIF(TRIM(isbn_10), '')                             AS isbn_10,
        NULLIF(TRIM(isbn_13), '')                             AS isbn_13,
        NULLIF(TRIM(oclc), '')                                AS oclc,
        NULLIF(TRIM(lc_classifications), '')                  AS lc_classifications,
        NULLIF(TRIM(dewey_decimal_class), '')                 AS dewey_decimal_class,
        NULLIF(TRIM(notes), '')                               AS notes,
        NULLIF(TRIM(cover_url), '')                           AS cover_url,
        NULLIF(TRIM(url), '')                                 AS url,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ                   AS model_run_at
    FROM {{ source('openlibrary', 'livros') }}
)

SELECT * FROM source

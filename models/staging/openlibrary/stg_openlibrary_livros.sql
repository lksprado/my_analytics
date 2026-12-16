{{
  config(
    tags = ['livros', 'staging'],
  )
}}


WITH
source AS (
    SELECT
        loaded_at_utc,
        SUBSTRING(publish_date FROM '\d{4}')::INT         AS publish_year,
        NULLIF(TRIM(isbn_consultado), '')                 AS isbn,
        NULLIF(TRIM(openlibrary_id), '')                  AS openlibrary_id,
        NULLIF(TRIM(title), '')                           AS title,
        NULLIF(TRIM(subtitle), '')                        AS subtitle,
        NULLIF(TRIM(by_statement), '')                    AS by_statement,
        NULLIF(TRIM(authors), '')                         AS authors,
        NULLIF(TRIM(publishers), '')                      AS publishers,
        NULLIF(TRIM(publish_places), '')                  AS publish_places,
        NULLIF(TRIM(publish_date), '')                    AS publish_date,
        NULLIF(NULLIF(TRIM(number_of_pages), '')::INT, 0) AS number_of_pages,
        NULLIF(TRIM(pagination), '')                      AS pagination,
        NULLIF(TRIM(subjects), '')                        AS subjects,
        NULLIF(TRIM(isbn_10), '')                         AS isbn_10,
        NULLIF(TRIM(isbn_13), '')                         AS isbn_13,
        NULLIF(TRIM(oclc), '')                            AS oclc,
        NULLIF(TRIM(lc_classifications), '')              AS lc_classifications,
        NULLIF(TRIM(dewey_decimal_class), '')             AS dewey_decimal_class,
        NULLIF(TRIM(notes), '')                           AS notes,
        NULLIF(TRIM(cover_url), '')                       AS cover_url,
        NULLIF(TRIM(url), '')                             AS url
    FROM {{ source('openlibrary', 'livros') }}
),

renamed AS (
    SELECT
        {{ clean_string('isbn', 'lower') }}           AS isbn,
        openlibrary_id,
        {{ clean_string('title', 'lower') }}          AS title,
        {{ clean_string('subtitle', 'lower') }}       AS subtitle,
        {{ clean_string('by_statement', 'lower') }}   AS by_statement,
        {{ clean_string('authors', 'lower') }}        AS authors,
        {{ clean_string('publishers', 'lower') }}     AS publishers,
        {{ clean_string('publish_places', 'lower') }} AS publish_places,
        publish_date,
        publish_year,
        number_of_pages,
        {{ clean_string('pagination', 'lower') }}     AS pagination,
        {{ clean_string('subjects', 'lower') }}       AS subjects,
        COALESCE(isbn_10, LEFT(isbn_13, 10))          AS isbn_10,
        isbn_13,
        oclc,
        lc_classifications,
        dewey_decimal_class,
        {{ clean_string('notes', 'lower') }}          AS notes,
        cover_url,
        url,
        loaded_at_utc,
        '{{ run_started_at }}'::TIMESTAMPTZ           AS model_run_at
    FROM source
)

SELECT * FROM renamed

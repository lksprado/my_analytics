{{
  config(
    tags = ['livros','intermediate'],
    )
}}

WITH
biblioteca AS (
    SELECT
        *,
        isbn IS NOT NULL AND COUNT(*) OVER (PARTITION BY isbn) > 1 AS is_shared_isbn
    FROM {{ ref('stg_biblioteca') }}
),

openlibrary AS (
    SELECT * FROM {{ ref('stg_openlibrary_livros') }}
),

brasilapi AS (
    SELECT * FROM {{ ref('stg_brasilapi_livros') }}
),

google_books AS (
    SELECT * FROM {{ ref('stg_google_books_livros') }}
),

final AS (
    SELECT
        t1.name,
        t1.author,
        t1.type,
        t1.isbn,
        t1.original_name,
        t1.original_author,
        t1.is_shared_isbn,

        t2.isbn_consultado                  AS ol_isbn_consultado,
        t2.openlibrary_id                   AS ol_openlibrary_id,
        t2.title                            AS ol_title,
        t2.subtitle                         AS ol_subtitle,
        t2.authors                          AS ol_authors,
        t2.publishers                       AS ol_publishers,
        t2.publish_places                   AS ol_publish_places,
        t2.publish_year                     AS ol_publish_year,
        t2.number_of_pages                  AS ol_number_of_pages,
        t2.subjects                         AS ol_subjects,
        t2.oclc                             AS ol_oclc,
        t2.lc_classifications               AS ol_lc_classifications,
        t2.dewey_decimal_class              AS ol_dewey_decimal_class,
        t2.cover_url                        AS ol_cover_url,
        t2.url                              AS ol_url,

        t3.isbn_consultado                  AS br_isbn_consultado,
        t3.provider                         AS br_provider,
        t3.title                            AS br_title,
        t3.subtitle                         AS br_subtitle,
        t3.authors                          AS br_authors,
        t3.publisher                        AS br_publisher,
        t3.location                         AS br_location,
        t3.year                             AS br_year,
        t3.page_count                       AS br_page_count,
        t3.format                           AS br_format,
        t3.synopsis                         AS br_synopsis,
        t3.subjects                         AS br_subjects,
        t3.width                            AS br_width_cm,
        t3.height                           AS br_height_cm,
        t3.cover_url                        AS br_cover_url,

        t4.google_book_id                   AS gb_google_book_id,
        t4.search_method                    AS gb_search_method,
        t4.title                            AS gb_title,
        t4.subtitle                         AS gb_subtitle,
        t4.authors                          AS gb_authors,
        t4.publisher                        AS gb_publisher,
        t4.published_year                   AS gb_published_year,
        t4.page_count                       AS gb_page_count,
        t4.categories                       AS gb_categories,
        t4.language                         AS gb_language,
        t4.description                      AS gb_description,
        t4.thumbnail_url                    AS gb_thumbnail_url,
        t4.info_link                        AS gb_info_link,
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM biblioteca AS t1
    LEFT JOIN openlibrary AS t2
        ON t1.isbn = t2.isbn_consultado
    LEFT JOIN brasilapi AS t3
        ON t1.isbn = t3.isbn_consultado
    LEFT JOIN google_books AS t4
        ON t1.name = t4.seed_name
        AND t1.author = t4.seed_author
)

SELECT * FROM final

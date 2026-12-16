{{
  config(
    tags = ['livros','intermediate'],
    )
}}

WITH
final AS (
    SELECT
        t1.name,
        t1.author,
        t1.type,
        t1.isbn,
        t1.category,
        t1.subcategory,
        t1.original_language,
        t1.author_country,

        t2.title                                        AS ol_title,
        t2.subtitle                                     AS ol_subtitle,
        t2.authors                                      AS ol_authors,
        t2.publishers                                   AS ol_publishers,
        t2.publish_places                               AS ol_publish_places,
        t2.publish_year                                 AS ol_publish_year,
        t2.number_of_pages                              AS ol_number_of_pages,
        t2.subjects                                     AS ol_subjects,
        t2.cover_url                                    AS ol_cover_url,

        t3.title                                        AS br_title,
        t3.subtitle                                     AS br_subtitle,
        t3.authors                                      AS br_authors,
        t3.publisher                                    AS br_publisher,
        t3.location                                     AS br_location,
        t3.year                                         AS br_year,
        t3.page_count                                   AS br_page_count,
        t3.format                                       AS br_format,
        t3.synopsis                                     AS br_synopsis,
        t3.subjects                                     AS br_subjects,
        t3.cover_url                                    AS br_cover_url,

        COALESCE(t4.title, t44.title)                   AS gb_title,
        COALESCE(t4.subtitle, t44.subtitle)             AS gb_subtitle,
        COALESCE(t4.authors, t44.authors)               AS gb_authors,
        COALESCE(t4.publisher, t44.publisher)           AS gb_publisher,
        COALESCE(t4.published_year, t44.published_year) AS gb_published_year,
        COALESCE(t4.page_count, t44.page_count)         AS gb_page_count,
        COALESCE(t4.categories, t44.categories)         AS gb_categories,
        COALESCE(t4.language, t44.language)             AS gb_language,
        COALESCE(t4.description, t44.description)       AS gb_description,
        COALESCE(t4.thumbnail_url, t44.thumbnail_url)   AS gb_thumbnail_url,
        COALESCE(t4.info_link, t44.info_link)           AS gb_info_link,
        '{{ run_started_at }}'::TIMESTAMPTZ             AS model_run_at
    FROM {{ ref('stg_biblioteca') }} AS t1
    LEFT JOIN {{ ref('stg_openlibrary_livros') }} AS t2
        ON t1.isbn = t2.isbn
    LEFT JOIN {{ ref('stg_brasilapi_livros') }} AS t3
        ON t1.isbn = t3.isbn
    LEFT JOIN {{ ref('stg_google_books_livros') }} AS t4
        ON t1.name = t4.seed_name
        AND t1.author = t4.seed_author
    LEFT JOIN {{ ref('stg_google_books_livros') }} AS t44
        ON t1.isbn = t44.isbn
)

SELECT * FROM final

{{
  config(
    tags = ['livros','marts'],
    )
}}

WITH
final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['name', 'author']) }} AS library_book_sk,
        name,
        author,
        type,
        isbn,
        {{ isbn13('isbn') }}                                       AS isbn_13,

        -- a CBL é o registro oficial do ISBN brasileiro
        COALESCE(
            br_publisher,
            ol_publishers,
            gb_publisher
        )                                                          AS publisher,
        COALESCE(
            br_year,
            ol_publish_year,
            gb_published_year
        )                                                          AS publish_year,
        COALESCE(br_location, ol_publish_places)                   AS publish_place,
        COALESCE(
            ol_number_of_pages,
            br_page_count,
            gb_page_count
        )                                                          AS page_count,

        gb_language                                                AS language,
        COALESCE(
            gb_description,
            br_synopsis
        )                                                          AS description,
        original_language,
        author_country,
        COALESCE(
            category,
            gb_categories,
            br_subjects,
            ol_subjects
        )                                                          AS category,
        COALESCE(
            subcategory,
            gb_categories,
            br_subjects,
            ol_subjects
        )                                                          AS subcategory,
        CASE
            WHEN category IS NULL THEN FALSE
            ELSE TRUE
        END                                                        AS is_category_seed,
        CASE
            WHEN subcategory IS NULL THEN FALSE
            ELSE TRUE
        END                                                        AS is_subcategory_seed,

        COALESCE(ol_cover_url, gb_thumbnail_url, br_cover_url)     AS cover_url,
        '{{ run_started_at }}'::TIMESTAMPTZ                        AS model_run_at
    FROM {{ ref('int_biblioteca_livros_fontes') }}
)

SELECT * FROM final

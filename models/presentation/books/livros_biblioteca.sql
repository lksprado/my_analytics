{{
  config(
    tags = ['livros','presentation'],
    )
}}

WITH
final AS (
    SELECT
        t1.library_book_sk,
        t1.name,
        t1.author,
        t1.type,
        t1.isbn,
        t1.isbn_13,
        t1.publisher,
        t1.publish_year,
        t1.publish_place,
        t1.page_count,
        t1.original_language,
        t1.author_country,
        t1.description,
        COALESCE(t1.category, t2.category)    AS category,
        COALESCE(t1.subcategory, t2.category) AS subcategory,
        t1.is_category_seed,
        t1.is_subcategory_seed,
        t1.cover_url,
        '{{ run_started_at }}'::TIMESTAMPTZ   AS model_run_at
    FROM {{ ref('dim_library_book') }} AS t1
    LEFT JOIN {{ ref('dim_book') }} AS t2
        ON t1.name = t2.name
        AND t1.author = t2.author
)

SELECT * FROM final

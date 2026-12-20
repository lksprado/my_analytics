{{
  config(
    tags = ['livros','marts'],
    )
}}

WITH
livros AS (
    SELECT
        *,
        REGEXP_REPLACE(isbn, '[^0-9Xx]', '', 'g') AS isbn_digitos
    FROM {{ ref('int_biblioteca_livros_fontes') }}
),

final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['name', 'author']) }} AS library_book_sk,
        name,
        author,
        type,
        isbn,
        -- ISBN-10 vira 978 + 9 primeiros dígitos + verificador EAN-13 (38 é a soma ponderada de 978).
        CASE
            WHEN isbn_digitos ~ '^97[89]\d{10}$' THEN isbn_digitos
            WHEN isbn_digitos ~ '^\d{9}[\dXx]$'
                THEN '978' || LEFT(isbn_digitos, 9) || (
                        (10 - (
                            38
                            + SUBSTRING(isbn_digitos, 1, 1)::INT * 3
                            + SUBSTRING(isbn_digitos, 2, 1)::INT
                            + SUBSTRING(isbn_digitos, 3, 1)::INT * 3
                            + SUBSTRING(isbn_digitos, 4, 1)::INT
                            + SUBSTRING(isbn_digitos, 5, 1)::INT * 3
                            + SUBSTRING(isbn_digitos, 6, 1)::INT
                            + SUBSTRING(isbn_digitos, 7, 1)::INT * 3
                            + SUBSTRING(isbn_digitos, 8, 1)::INT
                            + SUBSTRING(isbn_digitos, 9, 1)::INT * 3
                        ) % 10) % 10
                    )::TEXT
        END                                                        AS isbn_13,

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
    FROM livros
)

SELECT * FROM final

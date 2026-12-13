{{
  config(
    tags = ['livros','marts'],
    )
}}

WITH
fontes AS (
    SELECT
        *,
        gb_search_method = 'isbn'                                        AS gb_same_edition,
        -- a biblioteca é em português: outra edição em outro idioma não descreve o exemplar
        gb_search_method = 'isbn' OR gb_language = 'pt'                  AS gb_describes_copy,
        UPPER(LEFT(original_name, 1)) || SUBSTRING(original_name FROM 2) AS seed_title
    FROM {{ ref('int_biblioteca_livros_fontes') }}
),

final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['name', 'author']) }} AS library_book_sk,
        name,
        author,
        type,
        isbn,
        {{ isbn13('isbn') }}                                       AS isbn_13,

        -- ISBN compartilhado é obra em volumes (Divina Comédia): só a seed distingue o volume
        -- a CBL às vezes devolve o título todo em maiúsculas; volume do GB de outra edição pode ser coletânea
        CASE
            WHEN is_shared_isbn THEN seed_title
            ELSE COALESCE(
                CASE WHEN gb_same_edition THEN gb_title END,
                ol_title,
                CASE WHEN br_title <> UPPER(br_title) THEN br_title END,
                CASE WHEN gb_describes_copy THEN gb_title END,
                br_title,
                seed_title
            )
        END                                                        AS title,
        CASE
            WHEN NOT is_shared_isbn THEN COALESCE(
                CASE WHEN gb_same_edition THEN gb_subtitle END,
                ol_subtitle,
                br_subtitle
            )
        END                                                        AS subtitle,
        -- Open Library junta variantes do nome do autor de todas as edições da obra
        COALESCE(
            CASE WHEN gb_describes_copy THEN gb_authors END,
            br_authors,
            ol_authors,
            INITCAP(original_author)
        )                                                          AS authors,

        -- dados de edição só de fonte consultada pelo ISBN da seed; a CBL é o registro oficial do ISBN brasileiro
        COALESCE(
            br_publisher,
            ol_publishers,
            CASE WHEN gb_same_edition THEN gb_publisher END
        )                                                          AS publisher,
        COALESCE(
            br_year,
            ol_publish_year,
            CASE WHEN gb_same_edition THEN gb_published_year END
        )                                                          AS publish_year,
        COALESCE(br_location, ol_publish_places)                   AS publish_place,
        COALESCE(
            ol_number_of_pages,
            br_page_count,
            CASE WHEN gb_same_edition THEN gb_page_count END
        )                                                          AS page_count,
        br_format                                                  AS registered_format,
        br_width_cm                                                AS width_cm,
        br_height_cm                                               AS height_cm,

        CASE WHEN gb_describes_copy THEN gb_language END           AS language,
        COALESCE(
            CASE WHEN gb_describes_copy THEN gb_description END,
            br_synopsis
        )                                                          AS description,
        gb_categories                                              AS categories,
        COALESCE(br_subjects, ol_subjects)                         AS subjects,
        ol_dewey_decimal_class                                     AS dewey_decimal_class,
        ol_lc_classifications                                      AS lc_classification,
        ol_oclc                                                    AS oclc,

        COALESCE(ol_cover_url, gb_thumbnail_url, br_cover_url)     AS cover_url,
        ol_url                                                     AS openlibrary_url,
        gb_info_link                                               AS google_books_url,
        ol_openlibrary_id                                          AS openlibrary_id,
        gb_google_book_id                                          AS google_book_id,
        gb_search_method                                           AS google_books_search,
        COALESCE(gb_same_edition, FALSE)                           AS is_google_books_same_edition,

        ol_isbn_consultado IS NOT NULL                             AS has_openlibrary,
        br_isbn_consultado IS NOT NULL                             AS has_brasilapi,
        gb_google_book_id IS NOT NULL                              AS has_google_books,
        (ol_isbn_consultado IS NOT NULL)::INT
        + (br_isbn_consultado IS NOT NULL)::INT
        + (gb_google_book_id IS NOT NULL)::INT                     AS source_count,
        '{{ run_started_at }}'::TIMESTAMPTZ                        AS model_run_at
    FROM fontes
)

SELECT * FROM final

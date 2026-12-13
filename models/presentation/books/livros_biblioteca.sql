{{
  config(
    tags = ['livros','presentation'],
    )
}}

WITH
dim AS (
    SELECT * FROM {{ ref('dim_library_book') }}
),

final AS (
    SELECT
        library_book_sk                     AS livro_sk,
        title                               AS titulo,
        subtitle                            AS subtitulo,
        authors                             AS autores,
        CASE type
            WHEN 'ficcao' THEN 'ficção'
            WHEN 'nao ficcao' THEN 'não ficção'
        END                                 AS tipo,
        isbn,
        isbn_13,
        publisher                           AS editora,
        publish_year                        AS ano_publicacao,
        publish_place                       AS local_publicacao,
        page_count                          AS paginas,
        registered_format                   AS formato_registrado,
        width_cm                            AS largura_cm,
        height_cm                           AS altura_cm,
        language                            AS idioma,
        description                         AS descricao,
        categories                          AS categorias,
        subjects                            AS assuntos,
        dewey_decimal_class                 AS classificacao_dewey,
        lc_classification                   AS classificacao_lc,
        oclc,
        cover_url                           AS capa_url,
        google_books_url                    AS link_google_books,
        openlibrary_url                     AS link_openlibrary,
        name                                AS nome_biblioteca,
        author                              AS autor_biblioteca,
        google_books_search                 AS busca_google_books,
        is_google_books_same_edition        AS fl_google_books_mesma_edicao,
        has_openlibrary                     AS fl_openlibrary,
        has_brasilapi                       AS fl_brasilapi,
        has_google_books                    AS fl_google_books,
        source_count                        AS qtd_fontes,
        '{{ run_started_at }}'::TIMESTAMPTZ AS model_run_at
    FROM dim
)

SELECT * FROM final

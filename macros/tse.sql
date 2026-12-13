{# Marcadores de nulo dos leiames do TSE: #NULO/-1 em branco, #NE/-3 não registrado no ano, -4 não divulgável #}
{% macro tse_nulo(campo) -%}
    CASE
        WHEN {{ campo }} IN ('#NULO', '#NULO#', '#NE', '-1', '-3', '-4', 'NÃO DIVULGÁVEL') THEN NULL
        ELSE {{ campo }}
    END
{%- endmacro %}


{% macro tse_inteiro(campo, tipo='INT') -%}
    ({{ tse_nulo(campo) }})::{{ tipo }}
{%- endmacro %}


{# Comitês de 2012 e partidos de 2014-2016 vêm no formato Oracle (05-OCT-12); comitês de 2002 têm o ano como 0002 #}
{% macro tse_data(campo) -%}
    CASE
        WHEN {{ campo }} ~ '^\d{1,2}-[A-Z]{3}-\d{2}$' THEN TO_DATE({{ campo }}, 'DD-MON-YY')
        ELSE TO_DATE(
            REGEXP_REPLACE(SUBSTRING({{ campo }} FROM '^\d{1,2}/\d{1,2}/\d{4}'), '/00(\d{2})$', '/20\1'),
            'DD/MM/YYYY'
        )
    END
{%- endmacro %}


{# 2012-2016 trazem data e hora sem espaço entre elas (01/04/201300:00:00) #}
{% macro tse_timestamp(campo) -%}
    TO_TIMESTAMP(
        REGEXP_REPLACE({{ campo }}, '^(\d{1,2}/\d{1,2}/\d{4})\s*', '\1 '),
        'DD/MM/YYYY HH24:MI:SS'
    )
{%- endmacro %}


{% macro tse_valor(campo) -%}
    REPLACE({{ tse_nulo(campo) }}, ',', '.')::NUMERIC(16, 2)
{%- endmacro %}


{# CPF/CNPJ só com dígitos, zeros à esquerda preservados; vazio ou só zeros é nulo #}
{% macro tse_documento(campo) -%}
    NULLIF(
        REGEXP_REPLACE(REGEXP_REPLACE({{ tse_nulo(campo) }}, '[^0-9]', '', 'g'), '^0*$', ''),
        ''
    )
{%- endmacro %}

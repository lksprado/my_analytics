{#
    ISBN-13 a partir de um ISBN-10 ou ISBN-13 (hífens e espaços ignorados).
    ISBN-10 vira 978 + 9 primeiros dígitos + dígito verificador EAN-13; o resto vira NULL.
#}
{% macro isbn13(field) -%}
    {%- set digits = "REGEXP_REPLACE(" ~ field ~ ", '[^0-9Xx]', '', 'g')" -%}
    CASE
        WHEN {{ digits }} ~ '^97[89]\d{10}$' THEN {{ digits }}
        WHEN {{ digits }} ~ '^\d{9}[\dXx]$' THEN
            '978' || LEFT({{ digits }}, 9) || ((10 - (38
            {%- for i in range(1, 10) %} + SUBSTRING({{ digits }}, {{ i }}, 1)::INT * {{ 3 if i % 2 == 1 else 1 }}{% endfor -%}
            ) % 10) % 10)::TEXT
    END
{%- endmacro %}

{#
    Medida da Census Data API com a marca correspondente (<campo>_f).
    A API grava 0 no valor retido: só as marcas de ruído (G, H, J) e de revisão (r) acompanham valor publicado.
#}
{% macro census_valor(campo) -%}
    CASE WHEN COALESCE({{ campo }}_f, '') IN ('', 'G', 'H', 'J', 'r') THEN {{ campo }}::BIGINT END
{%- endmacro %}

{# Dígitos do código NAICS: 0 no total, 2 no setor (inclusive os agrupados, como 31-33), até 6. #}
{% macro census_naics_nivel(campo) -%}
    CASE WHEN {{ campo }} = '00' THEN 0 WHEN {{ campo }} LIKE '%-%' THEN 2 ELSE LENGTH({{ campo }}) END
{%- endmacro %}

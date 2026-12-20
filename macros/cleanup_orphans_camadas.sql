{# dbt_orphan compara schema por igualdade exata; os schemas reais são <camada>_<subpasta>, então a lista vem do banco. #}
{% macro cleanup_orphans_camadas(dry_run=true) %}
    {% if not execute %}
        {{ return('') }}
    {% endif %}

    {% set schemas_query %}
        select schema_name
        from information_schema.schemata
        where schema_name in ('seeds', 'snapshots', 'staging', 'intermediate', 'marts', 'presentation')
            or schema_name ~ '^(snapshots|staging|intermediate|marts|presentation)_'
        order by schema_name
    {% endset %}

    {% set schemas = run_query(schemas_query).columns[0].values() | list %}

    {% if not dry_run %}
        {% do drop_orphan_views(schemas) %}
    {% endif %}
    {% do dbt_orphan.cleanup_orphans(schemas=schemas, dry_run=dry_run) %}
{% endmacro %}


{# dbt_orphan apaga uma a uma, em ordem alfabética, e falha quando uma view órfã depende de outra; um DROP único resolve sem CASCADE. #}
{% macro drop_orphan_views(schemas) %}
    {% set managed = [] %}
    {% for node in graph.nodes.values() if node.resource_type in ['model', 'seed', 'snapshot'] %}
        {% do managed.append((node.schema ~ '.' ~ node.name) | lower) %}
    {% endfor %}

    {% set views_query %}
        select table_schema || '.' || table_name as view_name
        from information_schema.views
        where table_schema in ('{{ schemas | join("', '") }}')
        order by 1
    {% endset %}

    {% set orphans = run_query(views_query).columns[0].values() | map('lower') | reject('in', managed) | list %}
    {% if orphans %}
        {{ log('Dropping orphaned views: ' ~ orphans | join(', '), info=true) }}
        {% do run_query('drop view if exists ' ~ orphans | join(', ')) %}
    {% endif %}
{% endmacro %}

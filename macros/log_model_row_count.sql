{% macro log_model_row_count() %}
  {% if execute %}
    {% set result = run_query("select count(*) from " ~ this) %}
    {% do log("Row count for " ~ this.identifier ~ ": " ~ result.columns[0].values()[0], info=True) %}
  {% endif %}
  {{ return("select 1") }}
{% endmacro %}

{% macro load_raw() %}
  {% set sql %}
    copy into ODDS.RAW.ODDS_SNAPSHOTS (payload, file_name)
    from (select $1, metadata$filename from @ODDS.RAW.ODDS_STAGE)
  {% endset %}
  {% do run_query(sql) %}
  {{ log("Raw load complete", info=True) }}
{% endmacro %}
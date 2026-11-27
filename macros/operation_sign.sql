{% macro operation_sign(operation_column) -%}
case {{ operation_column }}
    when 'BUY' then 1
    when 'SELL' then -1
    else 0
end
{%- endmacro %}

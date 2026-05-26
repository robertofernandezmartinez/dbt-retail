{% macro calculate_revenue(quantity, unit_price, discount=0) %}
    ROUND(
        {{ quantity }} * {{ unit_price }} * (1 - COALESCE({{ discount }}, 0)),
        2
    )
{% endmacro %}

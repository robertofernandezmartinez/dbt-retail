{% macro customer_segmentation(order_count) %}
    CASE
        WHEN {{ order_count }} IS NULL THEN 'never_ordered'
        WHEN {{ order_count }} = 1 THEN 'one_time'
        WHEN {{ order_count }} BETWEEN 2 AND 5 THEN 'repeat'
        WHEN {{ order_count }} > 5 THEN 'loyal'
    END
{% endmacro %}

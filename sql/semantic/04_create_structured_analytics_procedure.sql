USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA SEMANTIC;

CREATE OR REPLACE PROCEDURE ASK_STRUCTURED_ANALYTICS(USER_QUESTION STRING)
RETURNS STRING
LANGUAGE SQL
AS
$$
DECLARE
    RESULT_TEXT STRING;
BEGIN

    IF (LOWER(USER_QUESTION) LIKE '%net revenue%region%') THEN

        SELECT
            LISTAGG(
                customer_region || ': net revenue ' || TO_VARCHAR(ROUND(total_net_revenue, 2)),
                '\n'
            ) WITHIN GROUP (ORDER BY total_net_revenue DESC)
        INTO :RESULT_TEXT
        FROM SEMANTIC_VIEW(
            LOGISTICS_ANALYTICS_SEMANTIC_VIEW
            DIMENSIONS customer_region
            METRICS total_net_revenue
        );

        RETURN 'Governed metric used: total_net_revenue' || '\n' ||
               'Dimension used: customer_region' || '\n\n' ||
               RESULT_TEXT;

    ELSEIF (LOWER(USER_QUESTION) LIKE '%ship mode%' AND LOWER(USER_QUESTION) LIKE '%late shipment rate%') THEN

        SELECT
            LISTAGG(
                ship_mode || ': late shipment rate ' || TO_VARCHAR(ROUND(late_shipment_rate * 100, 2)) || '% (' ||
                TO_VARCHAR(late_shipments) || ' late shipments)',
                '\n'
            ) WITHIN GROUP (ORDER BY late_shipment_rate DESC)
        INTO :RESULT_TEXT
        FROM SEMANTIC_VIEW(
            LOGISTICS_ANALYTICS_SEMANTIC_VIEW
            DIMENSIONS ship_mode
            METRICS late_shipment_rate, late_shipments
        );

        RETURN 'Governed metrics used: late_shipment_rate, late_shipments' || '\n' ||
               'Dimension used: ship_mode' || '\n\n' ||
               RESULT_TEXT;

    ELSEIF (LOWER(USER_QUESTION) LIKE '%supplier%' AND LOWER(USER_QUESTION) LIKE '%late shipment%') THEN

        SELECT
            LISTAGG(
                supplier_name || ' (' || supplier_region || '): ' || TO_VARCHAR(late_shipments) || ' late shipments',
                '\n'
            ) WITHIN GROUP (ORDER BY late_shipments DESC)
        INTO :RESULT_TEXT
        FROM (
            SELECT *
            FROM SEMANTIC_VIEW(
                LOGISTICS_ANALYTICS_SEMANTIC_VIEW
                DIMENSIONS supplier_name, supplier_region
                METRICS late_shipments
            )
            ORDER BY late_shipments DESC
            LIMIT 10
        );

        RETURN 'Governed metric used: late_shipments' || '\n' ||
               'Dimensions used: supplier_name, supplier_region' || '\n\n' ||
               RESULT_TEXT;

    ELSEIF (LOWER(USER_QUESTION) LIKE '%order to receipt%' AND LOWER(USER_QUESTION) LIKE '%ship mode%') THEN

        SELECT
            LISTAGG(
                ship_mode || ': avg order-to-receipt time ' || TO_VARCHAR(ROUND(avg_days_order_to_receipt, 2)) || ' days',
                '\n'
            ) WITHIN GROUP (ORDER BY avg_days_order_to_receipt DESC)
        INTO :RESULT_TEXT
        FROM SEMANTIC_VIEW(
            LOGISTICS_ANALYTICS_SEMANTIC_VIEW
            DIMENSIONS ship_mode
            METRICS avg_days_order_to_receipt
        );

        RETURN 'Governed metric used: avg_days_order_to_receipt' || '\n' ||
               'Dimension used: ship_mode' || '\n\n' ||
               RESULT_TEXT;

    ELSE

        RETURN 'No verified structured analytics route matched this question. Try one of the approved business questions from the evaluation table.';

    END IF;

END;
$$;
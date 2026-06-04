USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA EVALUATION;

CREATE OR REPLACE PROCEDURE ASK_COMBINED_ANALYTICS_AND_POLICY(USER_QUESTION STRING)
RETURNS STRING
LANGUAGE SQL
AS
$$
DECLARE
    ANALYTICS_CONTEXT STRING;
    SEARCH_RESPONSE VARIANT;
    POLICY_CONTEXT STRING;
    FINAL_ANSWER STRING;
BEGIN

    SELECT
        LISTAGG(
            ship_mode || ': late shipment rate ' || TO_VARCHAR(ROUND(late_shipment_rate * 100, 2)) || '% (' ||
            TO_VARCHAR(late_shipments) || ' late shipments)',
            '\n'
        ) WITHIN GROUP (ORDER BY late_shipment_rate DESC)
    INTO :ANALYTICS_CONTEXT
    FROM SEMANTIC_VIEW(
        AI_DATA_PRODUCT_DEV.SEMANTIC.LOGISTICS_ANALYTICS_SEMANTIC_VIEW
        DIMENSIONS ship_mode
        METRICS late_shipment_rate, late_shipments
    );

    SEARCH_RESPONSE := PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            'AI_DATA_PRODUCT_DEV.DOCS.POLICY_SEARCH_SERVICE',
            '{
              "query": "late shipment escalation triggers and required escalation details",
              "columns": ["DOCUMENT_NAME", "DOCUMENT_TYPE", "CHUNK_NUMBER", "CHUNK_TEXT"],
              "limit": 3
            }'
        )
    );

    SELECT
        LISTAGG(
            'Source document: ' || value:DOCUMENT_NAME::string ||
            ' | Chunk: ' || value:CHUNK_NUMBER::string ||
            '\nContent:\n' || value:CHUNK_TEXT::string,
            '\n\n---\n\n'
        ) WITHIN GROUP (ORDER BY value:"@scores":reranker_score::float DESC)
    INTO :POLICY_CONTEXT
    FROM TABLE(FLATTEN(input => :SEARCH_RESPONSE:results));

    FINAL_ANSWER := SNOWFLAKE.CORTEX.COMPLETE(
        'claude-sonnet-4-5',
        'You are a governed logistics analytics assistant. Answer the user question using only the structured analytics context and policy context below. ' ||
        'Do not invent metrics or policy rules. Mention the governed metrics used and the source policy document.' ||
        '\n\nUser question:\n' || USER_QUESTION ||
        '\n\nStructured analytics context:\n' || ANALYTICS_CONTEXT ||
        '\n\nPolicy context:\n' || POLICY_CONTEXT
    );

    RETURN FINAL_ANSWER;

END;
$$;
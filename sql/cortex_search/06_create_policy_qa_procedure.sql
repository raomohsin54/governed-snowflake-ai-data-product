USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA DOCS;

CREATE OR REPLACE PROCEDURE ASK_POLICY_QUESTION(USER_QUESTION STRING)
RETURNS STRING
LANGUAGE SQL
AS
$$
DECLARE
    SEARCH_RESPONSE VARIANT;
    RETRIEVED_CONTEXT STRING;
    GROUNDED_ANSWER STRING;
BEGIN

    SEARCH_RESPONSE := PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            'AI_DATA_PRODUCT_DEV.DOCS.POLICY_SEARCH_SERVICE',
            '{
              "query": "' || USER_QUESTION || '",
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
    INTO :RETRIEVED_CONTEXT
    FROM TABLE(FLATTEN(input => :SEARCH_RESPONSE:results));

    GROUNDED_ANSWER := SNOWFLAKE.CORTEX.COMPLETE(
        'claude-sonnet-4-5',
        'You are a logistics policy assistant. Answer the user question using only the context provided below. ' ||
        'If the answer is not available in the context, say that the policy context does not contain enough information. ' ||
        'Include the source document name in the answer.' ||
        '\n\nUser question:\n' || USER_QUESTION ||
        '\n\nPolicy context:\n' || RETRIEVED_CONTEXT
    );

    RETURN GROUNDED_ANSWER;

END;
$$;
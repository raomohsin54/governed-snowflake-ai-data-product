USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA DOCS;

SET user_question = 'What evidence is required before a finance adjustment is approved?';

WITH search_results AS (
    SELECT
        PARSE_JSON(
            SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
                'AI_DATA_PRODUCT_DEV.DOCS.POLICY_SEARCH_SERVICE',
                '{
                  "query": "' || $user_question || '",
                  "columns": ["DOCUMENT_NAME", "DOCUMENT_TYPE", "CHUNK_NUMBER", "CHUNK_TEXT"],
                  "limit": 3
                }'
            )
        ) AS response
),

flattened_results AS (
    SELECT
        value:DOCUMENT_NAME::string AS document_name,
        value:DOCUMENT_TYPE::string AS document_type,
        value:CHUNK_NUMBER::string AS chunk_number,
        value:CHUNK_TEXT::string AS chunk_text,
        value:"@scores":reranker_score::float AS reranker_score
    FROM search_results,
    LATERAL FLATTEN(input => response:results)
),

context AS (
    SELECT
        LISTAGG(
            'Source document: ' || document_name || 
            ' | Chunk: ' || chunk_number || 
            '\nContent:\n' || chunk_text,
            '\n\n---\n\n'
        ) WITHIN GROUP (ORDER BY reranker_score DESC) AS retrieved_context
    FROM flattened_results
),

answer AS (
    SELECT
        SNOWFLAKE.CORTEX.COMPLETE(
            'claude-3-5-sonnet',
            'You are a logistics policy assistant. Answer the user question using only the context provided below. ' ||
            'If the answer is not available in the context, say that the policy context does not contain enough information. ' ||
            'Include the source document name in the answer.' ||
            '\n\nUser question:\n' || $user_question ||
            '\n\nPolicy context:\n' || retrieved_context
        ) AS grounded_answer
    FROM context
)

SELECT grounded_answer
FROM answer;
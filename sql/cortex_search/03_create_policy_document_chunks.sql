USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA DOCS;

CREATE OR REPLACE TABLE POLICY_DOCUMENT_CHUNKS AS
WITH split_sections AS (
    SELECT
        document_id,
        document_name,
        document_type,
        TRIM(value::string) AS chunk_text,
        ROW_NUMBER() OVER (
            PARTITION BY document_id
            ORDER BY index
        ) AS chunk_number
    FROM POLICY_DOCUMENTS,
    LATERAL SPLIT_TO_TABLE(document_text, '##') 
    WHERE TRIM(value::string) <> ''
),
final AS (
    SELECT
        document_id || '_CHUNK_' || LPAD(chunk_number, 3, '0') AS chunk_id,
        document_id,
        document_name,
        document_type,
        chunk_number,
        chunk_text,
        LENGTH(chunk_text) AS chunk_length,
        CURRENT_TIMESTAMP() AS created_at
    FROM split_sections
)
SELECT *
FROM final;
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA APP;

CREATE STAGE IF NOT EXISTS STREAMLIT_STAGE
  DIRECTORY = (ENABLE = TRUE);

-- The app file will be uploaded manually into this stage from Snowflake UI first.
-- Later this can be automated through Snowflake CLI or GitHub Actions.

CREATE OR REPLACE STREAMLIT GOVERNED_LOGISTICS_AI_ASSISTANT
  ROOT_LOCATION = '@AI_DATA_PRODUCT_DEV.APP.STREAMLIT_STAGE'
  MAIN_FILE = 'streamlit_app.py'
  QUERY_WAREHOUSE = AI_WH
  COMMENT = 'Governed logistics AI assistant using Semantic View, Cortex Search, and Cortex LLM.';
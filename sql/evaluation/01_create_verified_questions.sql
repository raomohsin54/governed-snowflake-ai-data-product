USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA EVALUATION;

CREATE OR REPLACE TABLE VERIFIED_BUSINESS_QUESTIONS (
    QUESTION_ID STRING,
    QUESTION_TEXT STRING,
    QUESTION_TYPE STRING,
    EXPECTED_METRICS ARRAY,
    EXPECTED_DIMENSIONS ARRAY,
    EXPECTED_SOURCE_OBJECT STRING,
    EXPECTED_NOTES STRING,
    CREATED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

INSERT INTO VERIFIED_BUSINESS_QUESTIONS (
    QUESTION_ID,
    QUESTION_TEXT,
    QUESTION_TYPE,
    EXPECTED_METRICS,
    EXPECTED_DIMENSIONS,
    EXPECTED_SOURCE_OBJECT,
    EXPECTED_NOTES
)
SELECT
    'BQ_001',
    'What is total net revenue by customer region?',
    'Structured Analytics',
    ARRAY_CONSTRUCT('total_net_revenue'),
    ARRAY_CONSTRUCT('customer_region'),
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW',
    'Answer should group total_net_revenue by customer_region and sort by revenue or present all regions.'
UNION ALL
SELECT
    'BQ_002',
    'Which ship modes have the highest late shipment rate?',
    'Structured Analytics',
    ARRAY_CONSTRUCT('late_shipment_rate', 'late_shipments'),
    ARRAY_CONSTRUCT('ship_mode'),
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW',
    'Answer should use governed late_shipment_rate metric by ship_mode.'
UNION ALL
SELECT
    'BQ_003',
    'Which suppliers have the most late shipments?',
    'Structured Analytics',
    ARRAY_CONSTRUCT('late_shipments'),
    ARRAY_CONSTRUCT('supplier_name', 'supplier_region'),
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW',
    'Answer should rank suppliers by late_shipments.'
UNION ALL
SELECT
    'BQ_004',
    'What is the average order to receipt time by ship mode?',
    'Structured Analytics',
    ARRAY_CONSTRUCT('avg_days_order_to_receipt'),
    ARRAY_CONSTRUCT('ship_mode'),
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW',
    'Answer should use avg_days_order_to_receipt by ship_mode.'
UNION ALL
SELECT
    'BQ_005',
    'What evidence is required before a finance adjustment is approved?',
    'Policy Search',
    ARRAY_CONSTRUCT(),
    ARRAY_CONSTRUCT(),
    'POLICY_SEARCH_SERVICE',
    'Answer should retrieve Finance Adjustment Policy and mention required evidence.'
UNION ALL
SELECT
    'BQ_006',
    'What should happen if proof of delivery is missing?',
    'Policy Search',
    ARRAY_CONSTRUCT(),
    ARRAY_CONSTRUCT(),
    'POLICY_SEARCH_SERVICE',
    'Answer should retrieve Proof of Delivery Policy and mention review, follow-up, finance hold, and compliance review.'
UNION ALL
SELECT
    'BQ_007',
    'When should a late shipment be escalated?',
    'Policy Search',
    ARRAY_CONSTRUCT(),
    ARRAY_CONSTRUCT(),
    'POLICY_SEARCH_SERVICE',
    'Answer should retrieve Late Shipment Escalation SOP and mention escalation triggers.'
UNION ALL
SELECT
    'BQ_008',
    'Which ship modes have the highest late shipment rate and what policy applies to late shipment escalation?',
    'Combined Analytics and Policy',
    ARRAY_CONSTRUCT('late_shipment_rate'),
    ARRAY_CONSTRUCT('ship_mode'),
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW + POLICY_SEARCH_SERVICE',
    'Answer should combine ship_mode late_shipment_rate with Late Shipment Escalation SOP context.';
    
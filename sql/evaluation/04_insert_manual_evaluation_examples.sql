USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA EVALUATION;

TRUNCATE TABLE AI_ANSWER_EVALUATION_RESULTS;

INSERT INTO AI_ANSWER_EVALUATION_RESULTS (
    EVALUATION_ID,
    QUESTION_ID,
    QUESTION_TEXT,
    QUESTION_TYPE,
    GENERATED_ANSWER,
    EXPECTED_SOURCE_OBJECT,
    EXPECTED_NOTES,
    EVALUATION_STATUS,
    REVIEW_NOTES
)
SELECT
    'EVAL_001',
    'BQ_002',
    'Which ship modes have the highest late shipment rate?',
    'Structured Analytics',
    $$
Governed metrics used: late_shipment_rate, late_shipments
Dimension used: ship_mode

MAIL: late shipment rate 50.48% (432822 late shipments)
TRUCK: late shipment rate 50.46% (432418 late shipments)
REG AIR: late shipment rate 50.42% (432071 late shipments)
AIR: late shipment rate 50.40% (432450 late shipments)
FOB: late shipment rate 50.39% (431992 late shipments)
SHIP: late shipment rate 50.35% (432043 late shipments)
RAIL: late shipment rate 50.34% (431129 late shipments)
$$,
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW',
    'Answer should use governed late_shipment_rate metric by ship_mode.',
    'PASS',
    'Answer used governed metric late_shipment_rate and grouped by ship_mode.'
UNION ALL
SELECT
    'EVAL_002',
    'BQ_006',
    'What should happen if proof of delivery is missing?',
    'Policy Search',
    $$
According to the Proof of Delivery Policy, if proof of delivery is missing, the delivery must be flagged for review. Actions may include driver follow-up, customer confirmation, GPS event review, document search, finance hold, and compliance review. Invoices should not be finalised until proof has been captured or an authorised exception has been approved.

Source: Proof of Delivery Policy
$$,
    'POLICY_SEARCH_SERVICE',
    'Answer should retrieve Proof of Delivery Policy and mention review, follow-up, finance hold, and compliance review.',
    'PASS',
    'Answer retrieved the correct policy source and included the expected controls.'
UNION ALL
SELECT
    'EVAL_003',
    'BQ_008',
    'Which ship modes have the highest late shipment rate and what policy applies to late shipment escalation?',
    'Combined Analytics and Policy',
    $$
Top late shipment rates were MAIL, TRUCK, and REG AIR. The applicable policy is the Late Shipment Escalation SOP, which requires escalation when shipments are more than 2 days late, when high priority customers are impacted, when suppliers have repeated late shipments, when the same region has increasing late shipment rate, or when there are finance, compliance, or safety impacts.

Source policy document: Late Shipment Escalation SOP
$$,
    'LOGISTICS_ANALYTICS_SEMANTIC_VIEW + POLICY_SEARCH_SERVICE',
    'Answer should combine ship_mode late_shipment_rate with Late Shipment Escalation SOP context.',
    'PASS',
    'Answer combined governed analytics and policy grounding correctly.';
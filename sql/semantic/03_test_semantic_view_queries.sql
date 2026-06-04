USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA SEMANTIC;

-- Test 1: Total metrics
SELECT *
FROM SEMANTIC_VIEW(
    LOGISTICS_ANALYTICS_SEMANTIC_VIEW
    METRICS total_net_revenue, total_gross_revenue, late_shipments, late_shipment_rate
);

-- Test 2: Revenue and late shipment rate by customer region
SELECT *
FROM SEMANTIC_VIEW(
    LOGISTICS_ANALYTICS_SEMANTIC_VIEW
    DIMENSIONS customer_region
    METRICS total_net_revenue, late_shipments, late_shipment_rate
)
ORDER BY total_net_revenue DESC;

-- Test 3: Supplier performance
SELECT *
FROM SEMANTIC_VIEW(
    LOGISTICS_ANALYTICS_SEMANTIC_VIEW
    DIMENSIONS supplier_name, supplier_region
    METRICS total_net_revenue, late_shipments, late_shipment_rate, avg_days_order_to_receipt
)
ORDER BY late_shipments DESC
LIMIT 10;

-- Test 4: Ship mode performance
SELECT *
FROM SEMANTIC_VIEW(
    LOGISTICS_ANALYTICS_SEMANTIC_VIEW
    DIMENSIONS ship_mode
    METRICS total_net_revenue, late_shipments, late_shipment_rate, avg_days_to_ship
)
ORDER BY late_shipment_rate DESC;
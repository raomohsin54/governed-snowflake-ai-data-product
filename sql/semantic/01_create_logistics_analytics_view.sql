USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA SEMANTIC;

CREATE OR REPLACE VIEW VW_LOGISTICS_ORDER_ANALYTICS AS
SELECT
    f.order_line_item_key,
    f.order_key,
    f.line_number,

    f.order_date,
    f.ship_date,
    f.commit_date,
    f.receipt_date,

    f.customer_key,
    c.customer_name,
    c.market_segment,
    c.nation_name AS customer_nation,
    c.region_name AS customer_region,

    f.supplier_key,
    s.supplier_name,
    s.nation_name AS supplier_nation,
    s.region_name AS supplier_region,

    f.part_key,
    p.part_name,
    p.manufacturer,
    p.brand,
    p.part_type,
    p.container_type,

    f.ship_mode,
    f.order_priority,

    f.quantity,
    f.extended_price,
    f.discount,
    f.tax,
    f.net_item_revenue,
    f.gross_item_revenue,

    f.days_to_ship,
    f.days_ship_to_receipt,
    f.days_order_to_receipt,
    f.days_shipdate_after_commitdate,
    f.is_late_shipment,

    CASE
        WHEN f.is_late_shipment THEN 1
        ELSE 0
    END AS late_shipment_count,

    1 AS order_line_count

FROM AI_DATA_PRODUCT_DEV.RAW.FCT_ORDER_LINE_ITEMS f
LEFT JOIN AI_DATA_PRODUCT_DEV.RAW.DIM_CUSTOMERS c
    ON f.customer_key = c.customer_key
LEFT JOIN AI_DATA_PRODUCT_DEV.RAW.DIM_SUPPLIERS s
    ON f.supplier_key = s.supplier_key
LEFT JOIN AI_DATA_PRODUCT_DEV.RAW.DIM_PARTS p
    ON f.part_key = p.part_key;
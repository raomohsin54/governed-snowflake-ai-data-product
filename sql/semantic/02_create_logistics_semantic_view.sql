USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA SEMANTIC;

CREATE OR REPLACE SEMANTIC VIEW LOGISTICS_ANALYTICS_SEMANTIC_VIEW
  TABLES (
    orders AS AI_DATA_PRODUCT_DEV.SEMANTIC.VW_LOGISTICS_ORDER_ANALYTICS
      PRIMARY KEY (order_line_item_key)
  )
  FACTS (
    orders.net_item_revenue AS net_item_revenue
      COMMENT = 'Revenue after discount at order line level',

    orders.gross_item_revenue AS gross_item_revenue
      COMMENT = 'Revenue after discount and tax at order line level',

    orders.late_shipment_count AS late_shipment_count
      COMMENT = '1 when shipment is late, otherwise 0',

    orders.order_line_count AS order_line_count
      COMMENT = 'One row per order line item',

    orders.days_to_ship AS days_to_ship
      COMMENT = 'Number of days between order date and ship date',

    orders.days_order_to_receipt AS days_order_to_receipt
      COMMENT = 'Number of days between order date and receipt date'
  )
  DIMENSIONS (
    orders.order_date AS order_date
      COMMENT = 'Date when the order was placed',

    orders.ship_date AS ship_date
      COMMENT = 'Date when the order line was shipped',

    orders.receipt_date AS receipt_date
      COMMENT = 'Date when the order line was received',

    orders.customer_region AS customer_region
      COMMENT = 'Customer region such as EUROPE, ASIA, AMERICA, AFRICA, or MIDDLE EAST',

    orders.customer_nation AS customer_nation
      COMMENT = 'Customer nation',

    orders.market_segment AS market_segment
      COMMENT = 'Customer market segment',

    orders.supplier_name AS supplier_name
      COMMENT = 'Supplier name',

    orders.supplier_region AS supplier_region
      COMMENT = 'Supplier region',

    orders.part_name AS part_name
      COMMENT = 'Part or product name',

    orders.brand AS brand
      COMMENT = 'Product brand',

    orders.ship_mode AS ship_mode
      COMMENT = 'Shipment mode',

    orders.order_priority AS order_priority
      COMMENT = 'Order priority'
  )
  METRICS (
    total_net_revenue AS SUM(orders.net_item_revenue)
      COMMENT = 'Total net revenue after discount',

    total_gross_revenue AS SUM(orders.gross_item_revenue)
      COMMENT = 'Total gross revenue after discount and tax',

    total_order_lines AS SUM(orders.order_line_count)
      COMMENT = 'Total number of order line items',

    late_shipments AS SUM(orders.late_shipment_count)
      COMMENT = 'Total number of late shipment order lines',

    late_shipment_rate AS SUM(orders.late_shipment_count) / NULLIF(SUM(orders.order_line_count), 0)
      COMMENT = 'Percentage of order lines shipped after the committed ship date',

    avg_days_to_ship AS AVG(orders.days_to_ship)
      COMMENT = 'Average days from order date to ship date',

    avg_days_order_to_receipt AS AVG(orders.days_order_to_receipt)
      COMMENT = 'Average days from order date to receipt date'
  )
  COMMENT = 'Governed semantic view for logistics revenue and shipment performance analytics.';
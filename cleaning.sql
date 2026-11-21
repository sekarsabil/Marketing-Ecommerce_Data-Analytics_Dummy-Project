# Cleaning event table
CREATE OR REPLACE VIEW confident-sweep-444609-i7.1_ecommerce.clean_events AS(
SELECT * REPLACE(
  ## product_id datatype cast
  CAST(product_id AS INT64) AS product_id,
  # "unknown" labelling for null device_type 
  COALESCE(device_type, 'unknown') AS device_type,
  ## traffic source mixed casing
  INITCAP(traffic_source) AS traffic_source
  ),
  ## product_id is null 
  CASE WHEN product_id is not null THEN 'has product'
  WHEN event_type = 'purchase'THEN 'missing (data gap)'
  ELSE 'not applicable'
  END AS product_status
FROM confident-sweep-444609-i7.1_ecommerce.event);

# Checking clean_events table 
SELECT count(*) as total_rows,
countif(device_type = 'unknown') as unknown_device
FROM 
confident-sweep-444609-i7.1_ecommerce.clean_events;

SELECT traffic_source,
count(traffic_source) as count_source
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY traffic_source;

SELECT product_status,
count(product_status) as total_rows
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY product_status;

# Cleaning transactions table
CREATE OR REPLACE VIEW confident-sweep-444609-i7.1_ecommerce.clean_transactions AS(
SELECT t.* REPLACE(
  # product_id datatype cast 
  CAST(t.product_id AS INT64) AS product_id
  ),
  # product_id & gross_revenue is null 
  CASE WHEN t.product_id is null THEN 1
  ELSE 0
  END AS is_missing_product,
  # campaign_id vs campaign date status column 
  CASE WHEN t.campaign_id = 0 THEN 'no campaign'
    WHEN DATE(t.timestamp) < c.start_date THEN 'before campaign'
    WHEN DATE(t.timestamp) between c.start_date and c.end_date THEN 'within campaign'
    WHEN DATE(t.timestamp) > c.end_date THEN 'after campaign'
    END as campaign_date_status         
FROM confident-sweep-444609-i7.1_ecommerce.transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns as c
      ON c.campaign_id = t.campaign_id
  );

# Checking clean_transactions table
SELECT count(*) as total_rows,
countif(is_missing_product =1) as total_missing_product
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions;

SELECT campaign_date_status,
count(campaign_date_status) as total_status
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions
GROUP BY campaign_date_status;

# MODEL CAMPAIGNS TABLE

# MODEL PRODUCT TABLE

# MODEL CUSTOMERS TABLE
## Is all unique_customer_id did at least one transaction?
SELECT a.customer_id, COUNT(b.transaction_id) AS transaction_count
  FROM confident-sweep-444609-i7.1_ecommerce.customers AS a
  LEFT JOIN confident-sweep-444609-i7.1_ecommerce.transactions AS b
    ON a.customer_id = b.customer_id
  GROUP BY a.customer_id;

### the summary
SELECT
  COUNT(*) AS total_customers,
  COUNTIF(transaction_count = 0) AS customers_without_transactions,
  COUNTIF(transaction_count > 0) AS customers_with_transactions
FROM (SELECT c.customer_id, COUNT(t.transaction_id) AS transaction_count
    FROM confident-sweep-444609-i7.1_ecommerce.customers AS c
    LEFT JOIN confident-sweep-444609-i7.1_ecommerce.transactions AS t
      ON c.customer_id = t.customer_id
    GROUP BY c.customer_id
    ORDER BY customer_id ASC);

# MODEL TRANSACTION TABLE
## ORPHAN CHECK: customer_id -> customers.customer_id
SELECT
  COUNT(*) AS orphan_rows
FROM confident-sweep-444609-i7.1_ecommerce.transactions AS t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.customers AS c
  ON t.customer_id = c.customer_id
WHERE t.customer_id IS NOT NULL
  AND c.customer_id IS NULL;

## ORPHAN CHECK: product_id -> product.product_id
SELECT
  COUNT(*) AS orphan_rows
FROM confident-sweep-444609-i7.1_ecommerce.transactions AS t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product AS p
  ON t.product_id = p.product_id
WHERE t.product_id IS NOT NULL
  AND p.product_id IS NULL;

## ORPHAN CHECK: campaign_id -> campaigns.campaign_id 
SELECT
  COUNT(*) AS orphan_rows
FROM confident-sweep-444609-i7.1_ecommerce.transactions AS t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns AS c
  ON t.campaign_id = c.campaign_id
WHERE t.campaign_id IS NOT NULL
  AND t.campaign_id !=0
  AND c.campaign_id IS NULL;

## Compare each transaction to its own campaign's dates. How many are really early?
SELECT 
    CASE WHEN DATE(t.timestamp) < c.start_date THEN 'earlier than normal'
        WHEN DATE(t.timestamp) between c.start_date and c.end_date THEN 'normal'
        WHEN DATE(t.timestamp) > c.end_date THEN 'later than normal' 
        END as timestamp_category,
        COUNT(*) AS transaction_count
FROM confident-sweep-444609-i7.1_ecommerce.campaigns as c
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.transactions as t
ON c.campaign_id = t.campaign_id
WHERE t.campaign_id > 0
GROUP BY timestamp_category;


## Does negative gross_revenue always the opposite from its positive?
### Inner Join (x) -> biased, remove the possibility of non-opposite results
SELECT 
  a.product_id as normal_product_id, b.product_id as refunded_product_id,
  a.quantity as normal_quantity, b.quantity as refunded_quantity,
  a.discount_applied as normal_disc, b.discount_applied as refunded_disc,
  a.gross_revenue as normal_grev, b.gross_revenue as refunded_grev
FROM confident-sweep-444609-i7.1_ecommerce.transactions a
INNER JOIN confident-sweep-444609-i7.1_ecommerce.transactions b
  ON a.product_id = b.product_id
    AND a.quantity = b.quantity
    AND a.discount_applied = b.discount_applied
    AND a.gross_revenue = -b.gross_revenue;

### Left Join -> keep the left table value, inspect the entire connection and calculate the matching opposite values by count
SELECT count(*) as total_rows, countif(normal_grev=-refunded_grev) as matched_opp_rows
FROM(
    SELECT 
      a.product_id as normal_product_id, b.product_id as refunded_product_id,
      a.quantity as normal_quantity, b.quantity as refunded_quantity,
      a.discount_applied as normal_disc, b.discount_applied as refunded_disc,
      a.gross_revenue as normal_grev, b.gross_revenue as refunded_grev
    FROM confident-sweep-444609-i7.1_ecommerce.transactions a
    LEFT JOIN confident-sweep-444609-i7.1_ecommerce.transactions b
      ON a.product_id = b.product_id
        AND a.quantity = b.quantity
        AND a.discount_applied = b.discount_applied
        AND a.refund_flag = 0
        AND b.refund_flag = 1
    WHERE a.product_id is not null AND b.product_id is not null);

## Define gross_revenue calculation
SELECT transaction_id, 
    t.gross_revenue as t_gross_rev,
    t.quantity * p.base_price * (1 - t.discount_applied) as calculated_gross_rev
FROM confident-sweep-444609-i7.1_ecommerce.transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product as p 
  ON t.product_id = p.product_id
WHERE t.product_id = 475
LIMIT 10;

## Define revenue after refunds & refunded amount
SELECT
  SUM(CASE WHEN refund_flag = 0 THEN gross_revenue ELSE 0 END) as total_rev_after_refunds,
  SUM(CASE WHEN refund_flag = 1 THEN gross_revenue ELSE 0 END) as refunded_amount
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## Join table check for customers_without_transactions
SELECT 
    count(distinct e.customer_id) as matched_missing_custid,
    count(distinct case when e.event_type = 'purchase' then e.customer_id else NULL end) as custid_purchase
FROM confident-sweep-444609-i7.1_ecommerce.customers as c
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.event as e
  ON c.customer_id = e.customer_id
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.transactions as t
  ON e.customer_id = t.customer_id
WHERE t.customer_id is null;


# MODEL EVENT TABLE
## ORPHAN CHECK: customer_id -> customers.customer_id
SELECT
  COUNT(*) AS orphan_rows
FROM confident-sweep-444609-i7.1_ecommerce.event AS e
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.customers AS c
  ON e.customer_id = c.customer_id
WHERE e.customer_id IS NOT NULL
  AND c.customer_id IS NULL;

## ORPHAN CHECK: product_id -> product.product_id
SELECT
  COUNT(*) AS orphan_rows
FROM confident-sweep-444609-i7.1_ecommerce.event AS e
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product AS p
  ON e.product_id = p.product_id
WHERE e.product_id IS NOT NULL
  AND p.product_id IS NULL;

## ORPHAN CHECK: campaign_id -> campaigns.campaign_id 
SELECT
  COUNT(*) AS orphan_rows
FROM confident-sweep-444609-i7.1_ecommerce.event AS e
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns AS c
  ON e.campaign_id = c.campaign_id
WHERE e.campaign_id IS NOT NULL
  AND e.campaign_id !=0
  AND c.campaign_id IS NULL;

## product_id nulls
### Are missing product IDs concentrated in events where a product isn't necessarily involved?
SELECT event_type, COUNT(*) as null_product 
FROM confident-sweep-444609-i7.1_ecommerce.event
WHERE product_id is null
GROUP BY event_type;

### Is one event_id tied to one_transaction_id? 
SELECT matched_transactions, COUNT(*) AS events
FROM(
      SELECT e.event_id,
            COUNT(t.transaction_id) as matched_transactions
      FROM confident-sweep-444609-i7.1_ecommerce.event as e
      LEFT JOIN confident-sweep-444609-i7.1_ecommerce.transactions as t
        ON e.customer_id = t.customer_id
        AND e.timestamp = t.timestamp 
        AND e.product_id = t.product_id
      WHERE e.event_type = 'purchase'
      GROUP BY event_id
    )
GROUP BY matched_transactions;

### Is one transaction_id tied to one purchase event_id? (reverse direction)
SELECT matched_events, COUNT(*) AS transactions
FROM (
  SELECT t.transaction_id,
         COUNT(e.event_id) AS matched_events
  FROM confident-sweep-444609-i7.1_ecommerce.transactions AS t
  LEFT JOIN confident-sweep-444609-i7.1_ecommerce.event AS e
    ON t.customer_id = e.customer_id
   AND t.timestamp = e.timestamp
   AND e.product_id = t.product_id
   AND e.event_type = 'purchase'
  GROUP BY t.transaction_id
)
GROUP BY matched_events;

### Are the missing product_id centered in one period of time?
SELECT extract(YEAR FROM timestamp) as year, 
    count(*) as total_rows,
    countif(product_id is null) as total_null_rows,
    round(safe_divide((countif(product_id is null)),count(*))*100,2) as percentage
FROM confident-sweep-444609-i7.1_ecommerce.event
WHERE event_type = 'purchase'
GROUP BY year;

### Are the missing product_id centered in one campaign?
SELECT campaign_id,
    count(*) as total_rows,
    countif(product_id is null) as total_null_rows,
    round(safe_divide((countif(product_id is null)),count(*))*100,2)  as percentage
FROM confident-sweep-444609-i7.1_ecommerce.event
WHERE event_type = 'purchase'
GROUP BY campaign_id
ORDER BY percentage DESC;

## device_type nulls
### count nulls by event_type
SELECT event_type,
    count(*) as total_rows,
    countif(device_type is null) as total_null_rows,
    round(safe_divide((countif(device_type is null)),count(*))*100,2)  as percentage
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY event_type
ORDER BY percentage DESC;


### count nulls by traffic_source
SELECT traffic_source,
    count(*) as total_rows,
    countif(device_type is null) as total_null_rows,
    round(safe_divide((countif(device_type is null)),count(*))*100,2)  as percentage
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY traffic_source
ORDER BY percentage DESC;

### Are the missing device_type centered in one period of time?
SELECT extract(YEAR FROM timestamp) as year, 
    count(*) as total_rows,
    countif(device_type is null) as total_null_rows,
    round(safe_divide((countif(device_type is null)),count(*))*100,2) as percentage
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY year;

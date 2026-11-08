# SET UP QUERY
## Join All 4 Event Table
CREATE OR REPLACE TABLE confident-sweep-444609-i7.1_ecommerce.event
AS

SELECT *
FROM confident-sweep-444609-i7.1_ecommerce.events_1
UNION ALL

SELECT *
FROM confident-sweep-444609-i7.1_ecommerce.events_2
UNION ALL

SELECT *
FROM confident-sweep-444609-i7.1_ecommerce.events_3
UNION ALL

SELECT *
FROM
  confident-sweep-444609-i7.1_ecommerce.events_4;

# SCHEME QUERY
SELECT table_name, column_name, data_type
FROM confident-sweep-444609-i7.1_ecommerce.INFORMATION_SCHEMA.COLUMNS
ORDER BY table_name, ordinal_position;

# PROFILE CAMPAIGNS TABLE
SELECT 
  COUNT(*) AS total_rows,
  COUNT(DISTINCT campaign_id) AS unique_campaign_id
FROM confident-sweep-444609-i7.1_ecommerce.campaigns;

## Checking nulls
SELECT 
COUNTIF(channel IS NULL) AS missing_channel,
COUNTIF(objective IS NULL) AS missing_obj,
COUNTIF(start_date IS NULL) AS missing_start_date,
COUNTIF(end_date IS NULL) AS missing_end_date,
COUNTIF(target_segment IS NULL) AS missing_tar_seg,
COUNTIF(expected_uplift IS NULL) AS missing_exp_uplift 
FROM confident-sweep-444609-i7.1_ecommerce.campaigns;

## Checking minmax value for numbers and dates 
SELECT
MAX(start_date) AS latest_start_date,MIN(start_date) AS earliest_start_date,
MAX(end_date) AS latest_end_date, MIN(end_date) AS earliest_end_date,
MAX(expected_uplift) AS max_exp_uplift, MIN(expected_uplift) AS min_exp_uplift 
FROM confident-sweep-444609-i7.1_ecommerce.campaigns;

## Campaign channel, objective, and target segment distributions
SELECT channel, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.campaigns
GROUP BY channel
ORDER BY total_rows DESC;

SELECT objective, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.campaigns
GROUP BY objective
ORDER BY total_rows DESC;

SELECT target_segment, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.campaigns
GROUP BY target_segment 
ORDER BY total_rows DESC;


## See the each distinct value in one horizontal row with array
SELECT 
  ARRAY_AGG(DISTINCT channel) AS unique_channel,
  ARRAY_AGG(DISTINCT objective) AS unique_objective,
  ARRAY_AGG(DISTINCT target_segment) AS unique_target_segment
FROM confident-sweep-444609-i7.1_ecommerce.campaigns;

## Check repeated non-ID attribute combinations
SELECT COUNT(*) AS duplicate_groups
FROM (
  SELECT channel, objective, start_date, end_date, target_segment, expected_uplift
  FROM confident-sweep-444609-i7.1_ecommerce.campaigns
  GROUP BY channel, objective, start_date, end_date, target_segment, expected_uplift
  HAVING COUNT(*) > 1
);

## Is there any end_date < start_date
SELECT COUNTIF(end_date < start_date) as end_before_start
FROM confident-sweep-444609-i7.1_ecommerce.campaigns; 

# PROFILE PRODUCT TABLE
SELECT 
  COUNT(*) AS total_rows,
  COUNT(DISTINCT product_id) AS total_unique_product_ids
FROM confident-sweep-444609-i7.1_ecommerce.product;

## Checking null
SELECT 
COUNTIF(category IS NULL) AS missing_cat,
COUNTIF(brand IS NULL) AS missing_brand,
COUNTIF(base_price IS NULL) AS missing_base_price,
COUNTIF(launch_date IS NULL) AS missing_launch_date,
COUNTIF(is_premium IS NULL) AS missing_is_prem
FROM confident-sweep-444609-i7.1_ecommerce.product;

## Checking minmax value for numbers and dates 
SELECT
MIN(base_price) AS smallest_base_price, MAX(base_price) AS biggest_base_price,
MIN(launch_date) AS earliest_launch_date, MAX(launch_date) AS latest_launch_date
FROM confident-sweep-444609-i7.1_ecommerce.product;

## Checking distinct value and distribution
SELECT category, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.product
GROUP BY category
ORDER BY total_rows DESC;

SELECT brand, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.product
GROUP BY brand
ORDER BY total_rows DESC
LIMIT 10;

SELECT COUNT(DISTINCT brand)
FROM confident-sweep-444609-i7.1_ecommerce.product;

SELECT is_premium, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.product
GROUP BY is_premium
ORDER BY total_rows DESC;

## Check repeated non-ID attribute combinations
SELECT COUNT(*) AS duplicate_groups
FROM (
  SELECT category, brand, base_price, launch_date, is_premium
  FROM confident-sweep-444609-i7.1_ecommerce.product
  GROUP BY category, brand, base_price, launch_date, is_premium
  HAVING COUNT(*) > 1
);

#  PROFILE CUSTOMERS TABLE
SELECT 
COUNT(*),
COUNT(DISTINCT customer_id)
FROM confident-sweep-444609-i7.1_ecommerce.customers;

## Checking null
SELECT
COUNTIF(signup_date IS NULL) AS missing_sign_up,
COUNTIF(country IS NULL) AS missing_country,
COUNTIF(age IS NULL) AS missing_age,
COUNTIF(gender IS NULL) AS missing_gender,
COUNTIF(loyalty_tier IS NULL) AS missing_loy_tier,
COUNTIF(acquisition_channel IS NULL) AS missing_acq_chan
FROM confident-sweep-444609-i7.1_ecommerce.customers;

## Checking minmax & avg value for numbers and dates
SELECT 
MIN(signup_date) AS earliest_signup,
MAX(signup_date) AS latest_signup,
MIN(age) AS youngest,
MAX(age) AS oldest,
AVG(age) AS avg_age
FROM confident-sweep-444609-i7.1_ecommerce.customers;

SELECT COUNT(DISTINCT age)
FROM confident-sweep-444609-i7.1_ecommerce.customers;

# Checking distinct value & distribution
SELECT age, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.customers
GROUP BY age 
ORDER BY total_rows DESC;

SELECT country, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.customers
GROUP BY country
ORDER BY total_rows DESC;

SELECT gender, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.customers
GROUP BY gender
ORDER BY total_rows DESC;

SELECT loyalty_tier, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.customers
GROUP BY loyalty_tier
ORDER BY total_rows DESC;

SELECT acquisition_channel, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.customers
GROUP BY acquisition_channel
ORDER BY total_rows DESC;

## Check repeated non-ID attribute combinations
SELECT COUNT(*) AS duplicate_groups
FROM (
  SELECT signup_date, country, age, gender, loyalty_tier, acquisition_channel
  FROM confident-sweep-444609-i7.1_ecommerce.customers
  GROUP BY signup_date, country, age, gender, loyalty_tier, acquisition_channel
  HAVING COUNT(*) > 1
);

### How big are the matching groups?
SELECT group_size, COUNT(*) AS groups_count
FROM (
  SELECT COUNT(*) AS group_size
  FROM confident-sweep-444609-i7.1_ecommerce.customers
  GROUP BY signup_date, country, age, gender, loyalty_tier, acquisition_channel
  HAVING COUNT(*) > 1
)
GROUP BY group_size
ORDER BY group_size;

# PROFILE TRANSACTION TABLE
## Profile
SELECT 
  COUNT(*) AS total_rows,
  COUNT(DISTINCT transaction_id) AS unique_transactions
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## Checking nulls
SELECT
  COUNTIF(customer_id IS NULL) AS missing_customer_ids,
  COUNTIF(product_id IS NULL) AS missing_product_ids,
  COUNTIF(campaign_id IS NULL) AS missing_campaign_ids,
  COUNTIF(gross_revenue IS NULL) AS missing_gross_rev,
  COUNTIF(timestamp IS NULL) AS missing_timestamp,
  COUNTIF(quantity IS NULL) AS missing_quantity,
  COUNTIF(discount_applied IS NULL) AS missing_discount,
  COUNTIF(refund_flag IS NULL) AS missing_refund_flag
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## Checking minmax value for dates and numbers
SELECT
  MIN(timestamp) AS earliest_transaction,
  MAX(timestamp) AS latest_transaction,
  MIN(quantity) AS least_quantity,
  MAX(quantity) AS largest_quantity,
  MIN(gross_revenue) AS least_grevenue,
  MAX(gross_revenue) AS biggest_grevenue,
  MIN(discount_applied) AS least_discount,
  MAX(discount_applied) AS biggest_discount
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## Checking minmax value and count distinct value for foreign keys 
SELECT 
  MIN(customer_id) AS cust_min, MAX(customer_id) AS cust_max, COUNT(DISTINCT customer_id) AS cust_distinct,
  MIN(campaign_id) AS camp_min, MAX(campaign_id) AS camp_max, COUNT(DISTINCT campaign_id) AS camp_distinct,
  MIN(product_id) AS prod_min, MAX(product_id) AS prod_max, COUNT(DISTINCT product_id) AS prod_distinct
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## campaign_id = 0
SELECT 
  COUNT(*) AS total_camp_id0
FROM confident-sweep-444609-i7.1_ecommerce.transactions
WHERE campaign_id = 0;

## profiling gross_revenue < 0 refund_flag = 1 matters
SELECT
  COUNTIF(gross_revenue < 0) AS negative_revenue_rows,
  COUNTIF(refund_flag = 1) AS refunded_rows,
  COUNTIF(refund_flag=0) AS not_refunded_rows
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## Check why negative revenue < count of refund rows = 1
SELECT COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.transactions
WHERE refund_flag = 1 AND gross_revenue >=0;

### 0 count rows on gross_revenue >0 on refund_flag = 1, then what kind of value inside it?
SELECT 
  CASE 
    WHEN gross_revenue = 0 THEN 'zero'
    WHEN gross_revenue > 0 THEN 'positive'
    WHEN gross_revenue is NULL THEN 'null'
  END AS revenue_type,
  COUNT(*) AS rows_count
FROM confident-sweep-444609-i7.1_ecommerce.transactions
WHERE refund_flag = 1 AND (gross_revenue >=0 OR gross_revenue IS NULL)
GROUP BY revenue_type;

## Check repeated non-ID attribute combinations
SELECT COUNT(*) AS duplicate_groups
FROM (
  SELECT timestamp, customer_id, product_id, quantity,
         discount_applied, gross_revenue, campaign_id, refund_flag
  FROM confident-sweep-444609-i7.1_ecommerce.transactions
  GROUP BY timestamp, customer_id, product_id, quantity,
           discount_applied, gross_revenue, campaign_id, refund_flag
  HAVING COUNT(*) > 1
);

## Checking the 10,449 null of product_id and gross_revenue
SELECT COUNTIF(product_id is null and gross_revenue is null) as both_null,
      COUNTIF(product_id is null) as product_null,
      countif(gross_revenue is null) as rev_null
FROM confident-sweep-444609-i7.1_ecommerce.transactions;

## campaign_id else than 0, < 20-Jan Issue 
SELECT 
  COUNT(campaign_id) AS countcamp_notstarted
FROM confident-sweep-444609-i7.1_ecommerce.transactions
WHERE timestamp < '2021-01-20' AND campaign_id > 0;

# PROFILE EVENT TABLE
SELECT 
COUNT(*),
COUNT(DISTINCT event_id)
FROM confident-sweep-444609-i7.1_ecommerce.event;

## Checking nulls 
SELECT 
COUNTIF(timestamp IS NULL) AS missing_timestamp,
COUNTIF(customer_id IS NULL) AS missing_cust_id,
COUNTIF(session_id IS NULL) AS missing_sess_id,
COUNTIF(event_type IS NULL) AS missing_event_type,
COUNTIF(product_id IS NULL) AS missing_prod_id,
COUNTIF(device_type IS NULL) AS missing_dev_type,
COUNTIF(traffic_source IS NULL) AS missing_traff_source,
COUNTIF(campaign_id IS NULL) AS missing_camp_id,
COUNTIF(page_category IS NULL) AS missing_page_cat,
COUNTIF(session_duration_sec IS NULL) AS missing_session_duration,
COUNTIF(experiment_group IS NULL) AS missing_exp_group
FROM confident-sweep-444609-i7.1_ecommerce.event;

## Checking minmax value for dates and numbers
SELECT 
MIN(timestamp) AS earliest_timestamp,
MAX(timestamp) AS latest_timestamp,
MIN(session_duration_sec) AS least_session_dur,
MAX(session_duration_sec) AS bigest_session_dur
FROM confident-sweep-444609-i7.1_ecommerce.event;

##Checking Min, Max, Count Distinct value for foreign keys + session_id
SELECT 
MIN(customer_id) AS min_cust_id, MAX(customer_id) AS max_cust_id,COUNT(DISTINCT customer_id) AS dist_cust_id,
MIN(product_id) AS min_prod_id, MAX(product_id) AS max_prod_id, COUNT(DISTINCT product_id) AS dist_prod_id,
MIN(campaign_id) AS min_camp_id, MAX(campaign_id) AS max_camp_id, COUNT(DISTINCT campaign_id) AS dist_camp_id,
MIN(session_id) AS min_sess_id, MAX(session_id) AS max_sess_id, COUNT(DISTINCT session_id) AS dist_sess_id 
FROM confident-sweep-444609-i7.1_ecommerce.event;

## Checking distinct value
SELECT event_type, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY event_type
ORDER BY total_rows DESC;

SELECT device_type, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY device_type
ORDER BY total_rows DESC;

SELECT traffic_source, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY traffic_source
ORDER BY total_rows DESC;

SELECT page_category, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY page_category
ORDER BY total_rows DESC;

SELECT experiment_group, COUNT(*) AS total_rows
FROM confident-sweep-444609-i7.1_ecommerce.event
GROUP BY experiment_group
ORDER BY total_rows DESC;

SELECT 
  COUNT(*) AS total_camp_id0
FROM confident-sweep-444609-i7.1_ecommerce.event
WHERE campaign_id = 0;

## Checking session id definition
### checking whether one session belongs to only one customer and one experiment group
SELECT
  COUNTIF(n_cust > 1) AS multi_customer_sessions,
  COUNTIF(n_group > 1) AS multi_group_sessions
FROM(SELECT
      session_id,
      COUNT(DISTINCT customer_id) as n_cust,
      COUNT(DISTINCT experiment_group) as n_group
    FROM confident-sweep-444609-i7.1_ecommerce.event
    GROUP BY session_id);

### how many events per session_id? 
SELECT events_per_session, COUNT(*) as sessions
FROM(SELECT
      session_id, COUNT(*)as events_per_session
    FROM confident-sweep-444609-i7.1_ecommerce.event
    GROUP BY session_id)
GROUP BY events_per_session
ORDER BY events_per_session;

SELECT
      session_id, COUNT(*)as events_per_session
    FROM confident-sweep-444609-i7.1_ecommerce.event
    GROUP BY session_id
    ORDER BY events_per_session DESC;

### looking at the largest session to see what its events look like
SELECT *
FROM confident-sweep-444609-i7.1_ecommerce.event
WHERE session_id = 627038;

### is experiment_group consistent per customer instead?
SELECT COUNTIF(n_group>1) AS multi_group_customers, COUNT(*) AS customers
FROM(SELECT customer_id, COUNT(DISTINCT experiment_group) AS n_group
    FROM confident-sweep-444609-i7.1_ecommerce.event
    GROUP BY customer_id
);


## Check repeated non-ID attribute combinations
SELECT COUNT(*) AS duplicate_groups
FROM (
  SELECT timestamp, customer_id, session_id, event_type, product_id,    device_type, traffic_source, campaign_id, page_category, session_duration_sec, experiment_group
  FROM confident-sweep-444609-i7.1_ecommerce.event
  GROUP BY timestamp, customer_id, session_id, event_type, product_id,    device_type, traffic_source, campaign_id, page_category, session_duration_sec, experiment_group
  HAVING COUNT(*) > 1
);

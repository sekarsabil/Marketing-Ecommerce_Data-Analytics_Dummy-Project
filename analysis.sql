# Sales Analyses

##1 How does revenye change by year and month?
WITH monthly_revenue AS (
  SELECT DATE_TRUNC(DATE(timestamp),MONTH) AS month,
  SUM(CASE WHEN refund_flag = 0 THEN gross_revenue ELSE 0 END) AS revenue_after_refunds
  FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions
  GROUP BY 1
)
SELECT month,
      revenue_after_refunds,
      SUM(revenue_after_refunds) OVER (ORDER BY month) AS cumulative_revenue
FROM monthly_revenue
ORDER BY month;

##2 Which categories (and top brands) bring the most revenue?
###2a Category
SELECT p.category,
      SUM(t.gross_revenue) AS revenue_after_refunds,
      avg(base_price) as avg_base_price
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product as p
        ON t.product_id = p.product_id
WHERE t.refund_flag = 0
GROUP BY p.category
ORDER BY revenue_after_refunds DESC;

###2b Brand
SELECT p.brand,
      SUM(t.gross_revenue) AS revenue_after_refunds,
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product as p
        ON t.product_id = p.product_id
WHERE t.refund_flag = 0
GROUP BY p.brand
ORDER BY revenue_after_refunds DESC;

-- checking revenue per brand
WITH all_revenue AS(
  SELECT p.brand,
      SUM(t.gross_revenue) AS revenue_after_refunds,
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product as p
        ON t.product_id = p.product_id
WHERE t.refund_flag = 0
GROUP BY p.brand
  ),
    count_product AS(
  SELECT brand, count(*) as product_per_brand
  FROM confident-sweep-444609-i7.1_ecommerce.product
  GROUP BY brand
  )
SELECT
  r.brand,
  r.revenue_after_refunds,
  p.product_per_brand,
  SAFE_DIVIDE(r.revenue_after_refunds, p.product_per_brand) AS revenue_per_product
FROM all_revenue AS r
LEFT JOIN count_product AS p
  ON r.brand = p.brand
ORDER BY revenue_per_product DESC;

##3 Which categories or customers loyalty tiers have the highest refund share?
###3a category
SELECT p.category,
      ABS((SUM(CASE WHEN t.refund_flag = 1 THEN t.gross_revenue ELSE 0 END))) AS total_refund,
      ROUND((SAFE_DIVIDE(ABS((SUM(CASE WHEN t.refund_flag = 1 THEN t.gross_revenue ELSE 0 END))),SUM(ABS(t.gross_revenue)))*100),2) AS refund_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.product as p
        ON t.product_id = p.product_id
WHERE t.product_id is not null
GROUP BY p.category
ORDER BY refund_share DESC;

###3b customer loyalty tier
SELECT c.loyalty_tier,
      ABS((SUM(CASE WHEN t.refund_flag = 1 THEN t.gross_revenue ELSE 0 END))) AS total_refund,
      ROUND((SAFE_DIVIDE(ABS((SUM(CASE WHEN t.refund_flag = 1 THEN t.gross_revenue ELSE 0 END))),SUM(ABS(t.gross_revenue)))*100),2) AS refund_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.customers as c
        ON t.customer_id = c.customer_id
GROUP BY c.loyalty_tier
ORDER BY refund_share DESC;

##4 How do buyers differ from non-buyers by country or customer loyalty tiers?
###4a country
SELECT c.country,
      COUNT(DISTINCT(c.customer_id)) AS registered,
      COUNT(DISTINCT(t.customer_id)) AS buyers,
      COUNT(DISTINCT(c.customer_id)) - COUNT(DISTINCT(t.customer_id)) AS non_buyers,
      ROUND(SAFE_DIVIDE(COUNT(DISTINCT t.customer_id), COUNT(DISTINCT c.customer_id)) * 100, 2) AS buyer_share
FROM confident-sweep-444609-i7.1_ecommerce.customers as c
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
        ON t.customer_id = c.customer_id
GROUP BY c.country;

###4b customer loyalty tier
SELECT c.loyalty_tier,
      COUNT(DISTINCT(c.customer_id)) AS registered,
      COUNT(DISTINCT(t.customer_id)) AS buyers,
      COUNT(DISTINCT(c.customer_id)) - COUNT(DISTINCT(t.customer_id)) AS non_buyers,
      ROUND(SAFE_DIVIDE(COUNT(DISTINCT t.customer_id), COUNT(DISTINCT c.customer_id)) * 100, 2) AS buyer_share
FROM confident-sweep-444609-i7.1_ecommerce.customers as c
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
        ON t.customer_id = c.customer_id
GROUP BY c.loyalty_tier;


# Campaigns Analyses

##5 Does each campaign's purchase share beat the untagged baseline (about 2.1%), and how does that compare with expected_uplift?
-- expected_uplift assumed to in in percentage points; the dataset doesn't specify
WITH
  baseline AS (
    SELECT  
        (SAFE_DIVIDE
          (COUNTIF(event_type = 'purchase'),
          COUNT(*))
         ) AS baseline_share
    FROM confident-sweep-444609-i7.1_ecommerce.clean_events
    WHERE campaign_id = 0
  ),
  by_campaign AS(
    SELECT campaign_id,
        COUNT(*) AS total_events,
        SAFE_DIVIDE(
          COUNTIF(event_type = 'purchase'),
          COUNT(*)
         ) AS purchase_share
    FROM confident-sweep-444609-i7.1_ecommerce.clean_events
    WHERE campaign_id != 0
    GROUP BY campaign_id
  )
SELECT b.campaign_id AS campaign_id,
    c.channel,
    b.total_events,
    c.expected_uplift,
    b.purchase_share,
    base.baseline_share,
    b.purchase_share - base.baseline_share AS purchase_share_gap,
    (b.purchase_share - base.baseline_share) - c.expected_uplift AS expected_uplift_gap
FROM by_campaign as b
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns as c
    ON b.campaign_id = c.campaign_id
CROSS JOIN baseline AS base
ORDER BY b.campaign_id;

## checking the correlation
WITH
  baseline AS (
    SELECT  
        (SAFE_DIVIDE
          (COUNTIF(event_type = 'purchase'),
          COUNT(*))
         ) AS baseline_share
    FROM confident-sweep-444609-i7.1_ecommerce.clean_events
    WHERE campaign_id = 0
  ),
  by_campaign AS(
    SELECT campaign_id,
        COUNT(*) AS total_events,
        SAFE_DIVIDE(
          COUNTIF(event_type = 'purchase'),
          COUNT(*)
         ) AS purchase_share
    FROM confident-sweep-444609-i7.1_ecommerce.clean_events
    WHERE campaign_id != 0
    GROUP BY campaign_id
  )
SELECT
  c.channel,
  COUNT(*) as campaign_count,
  CORR(c.expected_uplift,(b.purchase_share - base.baseline_share)) AS correlation
FROM by_campaign as b
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns as c
    ON b.campaign_id = c.campaign_id
CROSS JOIN baseline AS base
GROUP BY c.channel
ORDER BY c.channel;

##6 How much revenue is tagged to each channel or objective
###6a channel
SELECT COALESCE(c.channel, 'No Campaign') AS channel_campaign,  
    SUM(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue ELSE 0 END) AS revenue_after_refunds,
    ROUND(SAFE_DIVIDE(
      SUM(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue ELSE 0 END),
      SUM(SUM(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue ELSE 0 END)) OVER()
    )*100,2) AS share_of_revenue_pct
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns as c
      ON t.campaign_id = c.campaign_id
GROUP BY c.channel
ORDER BY revenue_after_refunds DESC;

###6b objective
SELECT COALESCE(c.objective, 'No Campaign') AS objective_campaign,  
    SUM(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue ELSE 0 END) AS revenue_after_refunds,
    ROUND(SAFE_DIVIDE(
      SUM(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue ELSE 0 END),
      SUM(SUM(CASE WHEN t.refund_flag =0 THEN t.gross_revenue ELSE 0 END)) OVER()
    )*100,2) AS share_of_revenue_pct
FROM confident-sweep-444609-i7.1_ecommerce.clean_transactions as t
LEFT JOIN confident-sweep-444609-i7.1_ecommerce.campaigns as c
      ON t.campaign_id = c.campaign_id
GROUP BY c.objective
ORDER BY revenue_after_refunds DESC;

#7 A/B Test Analyses
## Checking purchase share
SELECT experiment_group,
      COUNT(*) as total_events,
      COUNTIF(event_type ='purchase') as total_purchases,
      ROUND(SAFE_DIVIDE(
        COUNTIF(event_type = 'purchase'),
        COUNT(*)
      )*100,2) as purchase_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY experiment_group;

## Do the experiment groups differ in purchase share (4.7% (C) / 5.2% (A) / 6.3%(B)), and is the gap just the campaign tag?
SELECT experiment_group,
    ROUND(SAFE_DIVIDE(
      COUNTIF(event_type = 'purchase' AND campaign_id != 0),
      COUNT(*)
    )*100,2) AS tagged_purchase_events,
    ROUND(SAFE_DIVIDE(
      COUNTIF(event_type = 'purchase' AND campaign_id = 0),
      COUNT(*)
    )*100,2) AS untagged_purchase_events
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY experiment_group;

## the mix: the share of each group's events that are tagged
SELECT experiment_group,
    ROUND(SAFE_DIVIDE(
        COUNTIF(campaign_id != 0),
        COUNT(*)
      )*100,2) as tagged_event_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY experiment_group;

## the rate inside each split
SELECT experiment_group,
  CASE WHEN campaign_id = 0 THEN 'untagged' ELSE 'tagged' END AS tag_status,
  COUNT(*) AS total_events,
  ROUND(SAFE_DIVIDE(COUNTIF(event_type = 'purchase'), COUNT(*)) * 100, 2) AS purchase_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY experiment_group, tag_status
ORDER BY tag_status, experiment_group;

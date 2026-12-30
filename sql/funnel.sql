# Baseline calculations
SELECT
    #view/all
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "click")),(COUNTIF(event_type = "view")))*100,2) AS click_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "add_to_cart")),(COUNTIF(event_type = "click")))*100,2) AS cart_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "add_to_cart")))*100,2) AS purchase_per_cart,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "view")))*100,2) AS view_to_purchase,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNT(*)))*100,2) AS purchase_share,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "bounce")),(COUNT(*)))*100,2) AS bounce_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events;

# 2.1 Segment by device
SELECT
    device_type,
    COUNT(*) AS total_rows,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "click")),(COUNTIF(event_type = "view")))*100,2) AS click_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "add_to_cart")),(COUNTIF(event_type = "click")))*100,2) AS cart_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "add_to_cart")))*100,2) AS purchase_per_cart,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "view")))*100,2) AS view_to_purchase,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNT(*)))*100,2) AS purchase_share,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "bounce")),(COUNT(*)))*100,2) AS bounce_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY device_type;

# 2.2 Segment by traffic_source
SELECT
  traffic_source,
    COUNT(*) AS total_rows,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "click")),(COUNTIF(event_type = "view")))*100,2) AS click_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "add_to_cart")),(COUNTIF(event_type = "click")))*100,2) AS cart_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "add_to_cart")))*100,2) AS purchase_per_cart,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "view")))*100,2) AS view_to_purchase,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNT(*)))*100,2) AS purchase_share,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "bounce")),(COUNT(*)))*100,2) AS bounce_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY traffic_source;

# 2.3 Segment by category
SELECT
    page_category,
    COUNT(*) AS total_rows,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "click")),(COUNTIF(event_type = "view")))*100,2) AS click_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "add_to_cart")),(COUNTIF(event_type = "click")))*100,2) AS cart_rate,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "add_to_cart")))*100,2) AS purchase_per_cart,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNTIF(event_type = "view")))*100,2) AS view_to_purchase,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "purchase")),(COUNT(*)))*100,2) AS purchase_share,
    ROUND(SAFE_DIVIDE((COUNTIF(event_type = "bounce")),(COUNT(*)))*100,2) AS bounce_share
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY page_category;

# Crosstab between campaign_id and its traffic_source
SELECT 
traffic_source,
countif(campaign_id = 0) as non_campaign_tagged,
countif(campaign_id != 0) as campaign_tagged
FROM confident-sweep-444609-i7.1_ecommerce.clean_events
GROUP BY traffic_source;

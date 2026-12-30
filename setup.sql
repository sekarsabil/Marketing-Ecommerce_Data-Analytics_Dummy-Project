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

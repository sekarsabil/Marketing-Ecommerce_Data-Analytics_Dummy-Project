# E-Commerce & Marketing Analytics: What Drives Purchases?

## Question
What drives purchases in this e-commerce dataset, and what can the data support?

## Dataset
- **Source:** [Marketing and E-Commerce Analytics Dataset (Kaggle, Synthetic)](https://www.kaggle.com/datasets/geethasagarbonthu/marketing-and-e-commerce-analytics-dataset/data)
- **Tables & Timeframe:** `products`, `customers`, `campaigns`, `transactions`, and `events` across **2021–2023**
- **Scale:** 2,000 products | 100,000 customers | 50 campaigns | 103,127 transactions | 2,000,000 events

## Tools
- **BigQuery (SQL):** Data Profiling, Modeling, Cleaning, and Analysis
- **Power BI:** Data Modeling and Visualization
- **Microsoft Excel (Power Query & Power Pivot):** Data Profiling, Cleaning, Modeling, and Visualization
- **GitHub:** Portfolio Publication

## Key Findings

1. **Sales & Seasonality**
   - Monthly `revenue_after_refunds` sits around **210k–245k** in most months and peaks at **290k–305k** in November and December across all three years (yearly totals: **~2.90M / 2.88M / 2.85M**).
   - **Electronics** drives **41.18%** of revenue (`3,554,175.61`).
   - *Note: Excludes 10,449 null-revenue transactions.*

2. **Funnel & Traffic Sources**
   - Click and cart rates stay within ~1 point of the baseline across traffic sources.
   - `purchase_share` differs sharply by channel: **2.10%** (Direct) and **2.09%** (Organic) vs. **7.29%** (Social), **8.41%** (Paid Search), and **8.89%** (Email).
   - Direct and Organic are the exact events with no campaign tag (**1,000,251 events**).
   - Device and page category show little funnel variation; checkout accounts for ~10% of events and ~10% of purchases.

3. **Campaign Performance**
   - All 50 campaigns show a higher `purchase_share` than the untagged baseline (**2.09%**) by about **3 to 9 points**, tracking `expected_uplift` closely (correlation: **0.996** overall; **0.990–0.999** within each of the five channels).
   - High `expected_uplift` campaigns fall below expected (e.g., `0.09` vs. `0.14`).
   - *Note: Shares the same tagged/untagged split as Finding 2; `expected_uplift` is assumed to be in percentage points.*

4. **A/B Test (Exploratory)**
   - `Variant_A` (**+0.50 pts**) and `Variant_B` (**+1.56 pts**) have a higher `purchase_share` than `Control` in both *With Campaign* and *Without Campaign* events.
   - Each group is roughly 50% *With Campaign*, so the tag does not explain the gap; *With Campaign* sits **6.13 points** above *Without Campaign* in every group.

5. **Data vs. Description Mismatches**
   - `session_id` does not isolate single visits (**533,914 of 633,462 IDs**, **84.3%**, span multiple customers).
   - `experiment_group` is assigned per event (**99,963 of 100,000 customers** appear in multiple groups).
   - Only **4,070 of 82,172** campaign-tagged transactions (**5.0%**) fall inside their campaign’s date window.

## Data Issues & How They Were Handled
- **Types:** Cast `product_id` from `FLOAT64` to `INT64` in `clean_events` and `clean_transactions`.
- **Missing product & revenue:** 10,449 purchases (**10.03%**) have neither. Flagged (`is_missing_product`, `product_status`), excluded from revenue and product totals, and kept in purchase counts and the funnel. The 189,922 bounce nulls are by design and labeled `"not applicable"`.
- **Casing:** Standardized `traffic_source` with `INITCAP` (10 values reduced to 5).
- **Missing devices:** Labeled the 40,300 null `device_type` rows as `unknown` (2% of events).
- **Description mismatches (Finding 5):**
  - `session_id` → used event-stage ratios
  - `experiment_group` → labeled A/B results as exploratory
  - Campaign dates → added `campaign_date_status` and reported campaign results as tagged patterns
- **Full audit trail:** *[docs/data_documentation.xlsx](docs/data_documentation.xlsx)*

## Dashboard

Three pages plus a definitions page, built in Power BI. The Excel Power Pivot version of page 1 is included for comparison.

![Page 1 - Revenue and Refund](dashboard/page1_revenue_refund.png)
![Page 2 - Customer and Funnel](dashboard/page2_customer_funnel.png)
![Page 3 - Campaign and A/B](dashboard/page3_campaign_ab.png)

[Definitions page](dashboard/page4_definitions.png) | [Excel Power Pivot page](dashboard/excel_power_pivot.png) | [Full dashboard (PDF)](dashboard/dashboard.pdf)

## Limitations
- **No causal claims:** Campaign dates do not line up with event dates, and traffic source and campaign tag are the same split, so campaign results are associations.
- **No user-level journeys or clean A/B:** The funnel uses event ratios, and variant results are exploratory.
- **Synthetic data:** Repeating November–December peaks and proportional page shares fit a synthetic dataset, so treat the results as directional.
- **Assumptions:** Currency is not specified, and `expected_uplift` is read as percentage points.
  
## Notes on the SQL files

- **Run in this order**: `setup.sql`, `profiling.sql`, `modeling.sql`, `cleaning.sql`, `funnel.sql`, `analysis.sql`.
- Queries use the table names `campaigns`, `customers`, `product`, `transactions`, and `event` (the four event files combined in `setup.sql`), plus the views `clean_events` and `clean_transactions` created in `cleaning.sql`.
- Queries reference the BigQuery project and dataset names used in this project (`confident-sweep-444609-i7.1_ecommerce`); replace them to run elsewhere.
- The data source is the Kaggle dataset linked above. The raw files are not included.

## Repository Structure

```
README.md
sql/
  setup.sql        combine the 4 event parts into `event`
  profiling.sql    row counts, nulls, ranges, duplicates, anomalies
  modeling.sql     keys, orphan checks, event-transaction link, revenue definition
  cleaning.sql     clean_events and clean_transactions views
  funnel.sql       event-stage ratios by device, traffic source, page category
  analysis.sql     7 analyses: sales, refunds, customers, campaigns, A/B
docs/
  data_documentation.xlsx   data dictionary, quality log, open checks, measures,
                            validation, findings, Power Query notes, query results
dashboard/
  page1_revenue_refund.png
  page2_customer_funnel.png
  page3_campaign_ab.png
  page4_definitions.png
  excel_power_pivot.png
  dashboard.pdf
```

**Large files (Google Drive):**
- [Power BI file (.pbix)](https://drive.google.com/file/d/12x6hBOJ3K1wtVVRfycyEPDEOejxdr6aZ/view?usp=sharing)
- [Excel Power Pivot workbook](https://docs.google.com/spreadsheets/d/17QTQfU7Mq8FcTgwJU3mqm4135q26Z1Sb/edit?usp=sharing)

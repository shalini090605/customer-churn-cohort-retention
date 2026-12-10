# Customer Churn & Cohort Retention Analysis

**Tools:** PostgreSQL | SQL | Power BI  
**Dataset:** Olist Brazilian E-Commerce Public Dataset

## Project Overview

This project analyses customer purchasing behaviour, repeat purchases, cohort retention, and customer inactivity using the Olist Brazilian E-Commerce dataset.

The objective is to understand how effectively an e-commerce business retains customers after their first delivered purchase, identify patterns in repeat purchasing, and examine customer inactivity segments.

The analysis uses PostgreSQL for data exploration and analysis, and Power BI to build an interactive dashboard.

## Business Questions

- How many customers make repeat purchases?
- What percentage of customers make only one purchase?
- How does revenue differ between one-time and repeat customers?
- How does customer retention change across monthly acquisition cohorts?
- What proportion of customers are active, at risk, or long-inactive?
- Which customer groups could be prioritised for retention campaigns?

## Dataset

The project uses the Olist Brazilian E-Commerce Public Dataset, which contains information about customers, orders, order items, payments, reviews, products, sellers, and geolocation.

Key tables used:
- `customers`
- `orders`
- `order_items`
- `payments`
- `reviews`
- `products`

## Methodology

### 1. Data Exploration and Quality Checks
- Examined table structures, row counts, missing values, and duplicate records.
- Checked order statuses and customer records.
- Investigated relationships between customers, orders, order items, and payments.

### 2. Customer Purchasing Behaviour
- Used `customer_unique_id` to identify customers consistently across multiple customer records.
- Analysed delivered orders to focus on completed purchases.
- Segmented customers into one-time and repeat purchasers.
- Compared customer counts and product revenue across these groups.

### 3. Revenue Analysis
- Calculated product revenue using item prices from delivered orders.
- Aggregated order-level data carefully to avoid multiplying revenue when joining tables with multiple rows per order.
- Compared revenue contribution and average revenue per customer across customer groups.

### 4. Cohort Retention Analysis
- Assigned customers to monthly cohorts based on the month of their first delivered purchase.
- Tracked subsequent delivered purchases by the number of months since the first purchase.
- Calculated monthly customer retention percentages.

### 5. Customer Inactivity Segmentation
Customers were grouped according to the number of days since their last delivered purchase, using the dataset's latest delivered purchase date as the reference date.

| Segment | Inactivity period |
|---|---:|
| Active | Less than 90 days |
| At Risk | 90–180 days |
| Churned (assumed) | More than 180 days |

These are analytical inactivity categories, not confirmed customer churn labels.

## Key Findings

- **93,358** customers made at least one delivered purchase.
- **90,557** customers were one-time purchasers.
- **2,801** customers made repeat purchases.
- The repeat purchase rate was approximately **3.00%**.
- Average delivered orders per customer were approximately **1.03**.
- Total product revenue from delivered orders was approximately **13.22 million**.
- Repeat customers generated approximately **1.88 times** the average product revenue per customer compared with one-time customers.

### Customer Inactivity

| Segment | Customers | Share |
|---|---:|---:|
| Active | 18,390 | 19.70% |
| At Risk | 19,836 | 21.25% |
| Churned (assumed) | 55,132 | 59.05% |

The largest group consisted of customers inactive for more than 180 days. This indicates a substantial long-inactive customer base that may warrant further investigation and targeted re-engagement efforts.

## Power BI Dashboard

The dashboard presents the analysis through three sections:

1. **Customer Overview** – customer KPIs, purchasing behaviour, and revenue analysis.
2. **Cohort Retention** – monthly cohort retention matrix.
3. **Churn Analysis** – customer inactivity segments and revenue comparisons.

## Business Recommendations

- Develop targeted campaigns to encourage first-time buyers to make a second purchase.
- Identify at-risk customers and test personalised re-engagement campaigns.
- Analyse products and categories associated with repeat purchases.
- Monitor cohort retention to evaluate whether customer retention improves over time.
- Track campaign performance using repeat purchase rate and customer retention metrics.

## Limitations

- Customer churn is inferred from inactivity because the dataset does not provide confirmed churn labels.
- The first delivered purchase month is used as an acquisition proxy; actual customer signup dates are unavailable.
- Product revenue is calculated using item prices and excludes freight charges.
- Recent cohorts have shorter observation periods, so their retention figures are not directly comparable with older cohorts.
- Historical revenue from inactive customers should not be interpreted as revenue lost due to churn.

## Project Structure

```text
customer-churn-cohort-retention/
│
├── SQL/
│   └── customer_churn_analysis.sql
│
├── Dashboard/
│   └── customer_churn_dashboard.pbix
│
├── Screenshots/
│
└── README.md
```

## Tools Used

- **PostgreSQL:** Data exploration, cleaning checks, joins, CTEs, aggregations, and cohort analysis.
- **Power BI:** Dashboard development, visualisation, and business insights.
- **SQL:** Customer segmentation, revenue analysis, and retention calculations.

## Conclusion

This project demonstrates how SQL and Power BI can be used to analyse customer purchasing behaviour, repeat purchases, cohort retention, and inactivity patterns. The findings highlight the importance of encouraging repeat purchases and monitoring customer inactivity to support data-driven retention strategies.

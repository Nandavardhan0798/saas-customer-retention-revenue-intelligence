# SaaS Customer Retention & Revenue Intelligence

![MySQL 8.0](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Tableau Public](https://img.shields.io/badge/Tableau-Public-E97627?style=for-the-badge&logo=tableau&logoColor=white)
![Data Analytics](https://img.shields.io/badge/Domain-Data%20Analytics-2E8B57?style=for-the-badge)

## Table of Contents

- [Project Overview](#project-overview)
- [Business Objectives](#business-objectives)
- [Tools & Technologies](#tools--technologies)
- [Dataset Overview](#dataset-overview)
- [Project Structure](#project-structure)
- [Analysis Methodology](#analysis-methodology)
- [SQL Analysis](#sql-analysis)
- [Tableau Dashboards](#tableau-dashboards)
- [Key Performance Indicators](#key-performance-indicators)
- [Key Business Insights](#key-business-insights)
- [Business Recommendations](#business-recommendations)
- [Analytical Limitations](#analytical-limitations)
- [Conclusion](#conclusion)
- [Tableau Public Link](#tableau-public-link)

---

## Project Overview

This project analyzes SaaS subscription invoice data to understand revenue performance, billing patterns, payment collections, customer segments, subscription plans, and potential subscription inactivity.

Using **MySQL 8.0** for SQL-based analysis and **Tableau Public** for visualization, I developed six dashboards to transform invoice-level data into meaningful business insights.

The project focuses on evaluating revenue generation, monitoring collection efficiency, identifying outstanding balances, and understanding billing activity across customer segments and geographical regions.

## Business Objectives

- Analyze overall SaaS revenue performance and monthly revenue trends.
- Evaluate revenue contribution across subscription plans, customer segments, and regions.
- Measure billing performance and payment collection efficiency.
- Identify outstanding invoice balances.
- Identify potentially inactive subscriptions using invoice activity gaps.
- Analyze cohort billing patterns.
- Translate analytical findings into actionable business recommendations.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| MySQL 8.0 | Data exploration, validation, and SQL analysis |
| Tableau Public | Interactive dashboards and data visualization |
| SQL | Data aggregation, joins, CTEs, subqueries, window functions, and date functions |

## Dataset Overview

The dataset contains SaaS subscription invoice records covering **January 2023 to December 2025**.

The analysis uses a single invoice-level table named `invoices`.

### Key Columns

| Column | Description |
|---|---|
| `invoice_id` | Unique invoice identifier |
| `invoice_date` | Invoice generation date |
| `invoice_status` | Invoice payment status |
| `account_id` | Customer account identifier |
| `region` | Geographical region |
| `segment` | Customer business segment |
| `subscription_id` | Subscription identifier |
| `plan_name` | SaaS subscription plan |
| `seats` | Number of subscribed seats |
| `mrr` | Monthly recurring revenue |
| `amount_due` | Amount billed |
| `amount_paid` | Amount collected |

### Dataset Characteristics

- `invoice_id` is the unique invoice identifier.
- `account_id` and `subscription_id` repeat across invoice records due to recurring billing.
- Invoice statuses include `paid`, `open`, and `void`.
- The dataset contains invoice-level billing information rather than complete customer lifecycle records.

For additional information, see [Dataset Schema](dataset_schema.md).

## Project Structure

```text
saas-customer-retention-revenue-intelligence/
│
├── README.md
├── dataset_schema.md
│
├── Sql files/
│   ├── 01_data_validation.sql
│   ├── 02_revenue_analysis.sql
│   ├── 03_billing_collections.sql
│   ├── 04_subscription_analysis.sql
│   └── 05_cohort_and_billing_gaps.sql
│
└── Tableau Dashboards/
    │
    ├── SaaS_Analytics_Dashboard.twbx.twb
    │
    └── Dashboard Images/
        ├── Dashboard 1.png
        ├── Dashboard 2.png
        ├── Dashboard 3.png
        ├── Dashboard 4.png
        ├── Dashboard 5.png
        └── Dashboard 6.png
```

## Analysis Methodology

The project followed a structured analytical workflow:

1. **Data Understanding:** Examined the invoice table, column definitions, data types, and business context.
2. **Data Validation:** Checked missing values, duplicate invoice IDs, repeated account IDs, and invoice status distribution.
3. **Data Exploration:** Analyzed invoice activity across subscription plans, customer segments, regions, and subscriptions.
4. **Revenue Analysis:** Evaluated invoiced revenue, monthly trends, revenue contribution, and growth.
5. **Billing Analysis:** Examined payment collections, collection rates, and outstanding invoice balances.
6. **Subscription Analysis:** Investigated subscription distribution, cohort billing patterns, and invoice activity gaps.
7. **Visualization:** Developed six Tableau dashboards to communicate findings and business implications.

## SQL Analysis

SQL analysis was performed using MySQL 8.0.

### SQL Concepts Used

- Data validation and aggregation
- `GROUP BY` and `HAVING`
- `INNER JOIN` and `LEFT JOIN`
- Common Table Expressions (CTEs)
- Subqueries
- `CASE` statements
- Window functions such as `LAG`, `SUM`, `DENSE_RANK`, and `FIRST_VALUE`
- Date functions such as `DATEDIFF`, `TIMESTAMPDIFF`, and `DATE_FORMAT`

### SQL File Organization

| SQL File | Analysis |
|---|---|
| `01_data_validation.sql` | Data types, missing values, duplicates, and invoice status |
| `02_revenue_analysis.sql` | Revenue by region, segment, plan, and monthly trends |
| `03_billing_collections.sql` | Collections, collection rates, and outstanding balances |
| `04_subscription_analysis.sql` | Subscription distribution, account analysis, and billing activity |
| `05_cohort_and_billing_gaps.sql` | Cohort billing patterns, invoice gaps, and potential inactivity |

## Tableau Dashboards

Six dashboards were developed using Tableau Public.

### Dashboard 1 – Executive Overview

![Executive Overview](Tableau%20Dashboards/Dashboard%20Images/Dashboard%201.png)

Provides a high-level view of SaaS revenue and overall business performance.

### Dashboard 2 – Revenue Performance

![Revenue Performance](Tableau%20Dashboards/Dashboard%20Images/Dashboard%202.png)

Analyzes revenue trends and contribution across subscription plans, customer segments, and geographical regions.

### Dashboard 3 – Billing & Collections

![Billing and Collections](Tableau%20Dashboards/Dashboard%20Images/Dashboard%203.png)

Examines payment collections, collection efficiency, and outstanding invoice balances.

### Dashboard 4 – Subscription & Account Analysis

![Subscription and Account Analysis](Tableau%20Dashboards/Dashboard%20Images/Dashboard%204.png)

Explores subscription distribution, account characteristics, and plan-level patterns.

### Dashboard 5 – Retention & Revenue Risk

![Retention and Revenue Risk](Tableau%20Dashboards/Dashboard%20Images/Dashboard%205.png)

Examines cohort billing patterns, invoice activity gaps, and potentially inactive subscriptions.

### Dashboard 6 – Executive Insights & Business Recommendations

![Executive Insights](Tableau%20Dashboards/Dashboard%20Images/Dashboard%206.png)

Summarizes important analytical findings and translates them into business recommendations.

## Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Invoiced Revenue | 29,506,774 |
| Total Accounts | 5,000 |
| Total Subscriptions | 5,000 |
| Collection Rate | 93.77% |
| Potentially Inactive Subscriptions | 938 |
| Potential Inactivity Rate | 18.76% |
| Associated MRR of Potentially Inactive Subscriptions | 335,424 |

*Note: Monetary values are presented in the dataset's original units. Potential inactivity is based on a 30-day invoice activity gap relative to the latest valid invoice date.*

## Key Business Insights

### 1. Revenue Contribution by Subscription Plan

- Enterprise contributed approximately 40.66% of total invoiced revenue.
- Scale contributed approximately 32.93%.
- Enterprise and Scale together accounted for approximately 73.59% of revenue.

### 2. Customer Segment Performance

- Mid-Market contributed approximately 42.10% of total revenue.
- Enterprise contributed approximately 33.82%.
- SMB contributed approximately 24.08%.

### 3. Payment Collection Performance

- The overall collection rate was approximately 93.77%.
- Enterprise had the highest outstanding invoice balance among the subscription plans.
- Outstanding balances were distributed across all four geographical regions.

### 4. Monthly Revenue Trend

- Revenue peaked in September 2025 at approximately 1,423,151.
- Revenue declined slightly in October, November, and December 2025.

### 5. Potential Subscription Inactivity

- 938 subscriptions were identified as potentially inactive.
- These subscriptions represented 18.76% of total subscriptions.
- Their associated MRR was 335,424.

This is an invoice-activity-based risk indicator, not confirmed customer churn or lost revenue.

## Business Recommendations

1. **Improve Collections:** Prioritize follow-up on open invoices, particularly those associated with higher outstanding balances.
2. **Monitor High-Revenue Plans:** Closely monitor Enterprise and Scale plans because they contribute a substantial share of total revenue.
3. **Investigate Potential Inactivity:** Review subscriptions with extended invoice activity gaps to determine whether customers have cancelled, paused, or changed their billing arrangements.
4. **Monitor Revenue Trends:** Investigate the revenue decline observed after September 2025.
5. **Strengthen Subscription Monitoring:** Establish regular reporting to track billing frequency and changes in subscription activity.

## Analytical Limitations

- The dataset contains invoice-level records rather than complete customer lifecycle information.
- Cancellation dates and subscription termination records are not available.
- Invoice due dates and payment terms are not available; therefore, open invoices cannot automatically be classified as overdue.
- Potential inactivity is identified using a 30-day gap since the latest valid invoice date in the dataset.
- Repeated billing activity does not independently confirm customer retention.
- Associated MRR is an exposure indicator and should not be interpreted as confirmed lost revenue.
- Cohort billing activity is used as an indicator of repeat billing, not verified customer retention.

## Conclusion

This project demonstrates how SQL and Tableau can be used together to analyze SaaS revenue performance, billing efficiency, subscription activity, and potential revenue risks.

MySQL was used for data validation, analytical queries, and business metric calculations, while Tableau Public was used to build six dashboards that communicate the findings.

The analysis provides a structured view of revenue contribution, payment collections, customer segments, and subscription billing patterns, translating invoice-level data into business-oriented insights.

## Tableau Public Link

**Explore the interactive dashboards:**

[View my Tableau Public Profile](https://public.tableau.com/app/profile/nandavardhan.reddy.kopparthi/viz/Saas_17969243554520)

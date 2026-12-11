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

Using **MySQL 8.0** for SQL-based analysis and **Tableau Public** for visualization, I developed six dashboards to transform raw invoice data into meaningful business insights.

The project focuses on evaluating revenue generation, monitoring collection efficiency, identifying potential revenue risks, and understanding billing activity across customer segments and geographical regions.

## Business Objectives

- Analyze overall SaaS revenue performance and monthly revenue trends.
- Evaluate revenue contribution across subscription plans, customer segments, and regions.
- Measure billing performance and payment collection efficiency.
- Identify outstanding invoice balances.
- Identify potentially inactive subscriptions using invoice activity gaps.
- Translate analytical findings into actionable business recommendations.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| MySQL 8.0 | Data exploration, validation, and SQL analysis |
| Tableau Public | Interactive dashboards and visualization |
| SQL | Aggregations, CTEs, joins, subqueries, window functions, and date functions |

## Dataset Overview

The dataset contains SaaS subscription invoice records covering **January 2023 to December 2025**.

### Key Columns

| Column | Description |
|---|---|
| invoice_id | Unique invoice identifier |
| invoice_date | Invoice generation date |
| invoice_status | Invoice payment status |
| account_id | Customer account identifier |
| region | Geographical region |
| segment | Customer business segment |
| subscription_id | Subscription identifier |
| plan_name | SaaS subscription plan |
| seats | Number of subscribed seats |
| mrr | Monthly recurring revenue |
| amount_due | Amount billed |
| amount_paid | Amount collected |

### Dataset Schema

The analysis uses a single invoice-level table named `invoices`.

- `invoice_id` is the unique invoice identifier.
- `account_id` identifies the customer account.
- `subscription_id` identifies the subscription.
- Account and subscription identifiers repeat across invoice records due to recurring billing.

Schema documentation: `./docs/dataset_schema.md` (placeholder).

## Project Structure

```text
saas-customer-retention-revenue-intelligence/
?
??? README.md
??? sql/
?   ??? data_validation.sql
?   ??? revenue_analysis.sql
?   ??? billing_collections.sql
?   ??? subscription_analysis.sql
?   ??? cohort_analysis.sql
?
??? docs/
?   ??? dataset_schema.md
?
??? dashboards/
?   ??? dashboard_1_executive_overview.png
?   ??? dashboard_2_revenue_performance.png
?   ??? dashboard_3_billing_collections.png
?   ??? dashboard_4_subscription_account_analysis.png
?   ??? dashboard_5_retention_revenue_risk.png
?   ??? dashboard_6_executive_insights.png
?
??? tableau/
    ??? saas_analysis.twbx

# SaaS Customer Retention & Revenue Intelligence
### An End-to-End SQL and Tableau Analytics Project

![MySQL 8.0.40](https://img.shields.io/badge/MySQL-8.0.40-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Tableau Public](https://img.shields.io/badge/Tableau-Public-E97627?style=for-the-badge&logo=tableau&logoColor=white)
![SQL Analysis](https://img.shields.io/badge/SQL-Data%20Analytics-2E8B57?style=for-the-badge)
![GitHub Portfolio](https://img.shields.io/badge/GitHub-Portfolio-181717?style=for-the-badge&logo=github&logoColor=white)

> **Live Interactive Dashboards:** Explore the full workbook on [Tableau Public — SaaS Customer Retention & Revenue Intelligence](https://public.tableau.com/app/profile/nandavardhan.reddy.kopparthi/viz/Saas_17969243554520) | Jump directly to [Dashboard 1: Executive Overview](https://public.tableau.com/views/Saas_17969243554520/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link) or [Dashboard 6: Executive Insights & Business Recommendations](https://public.tableau.com/views/Saas_17969243554520/Dashboard6?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link).

---

## Table of Contents

- [Project Overview](#project-overview)
- [Business Problem & Objectives](#business-problem--objectives)
- [Tools & Technologies](#tools--technologies)
- [Dataset Description & Schema](#dataset-description--schema)
- [Project Workflow](#project-workflow)
- [SQL Analysis](#sql-analysis)
- [Tableau Dashboards](#tableau-dashboards)
- [Key KPIs & Findings](#key-kpis--findings)
- [Business Insights](#business-insights)
- [Business Recommendations](#business-recommendations)
- [Project Limitations & Analytical Assumptions](#project-limitations--analytical-assumptions)
- [Repository Structure](#repository-structure)
- [Conclusion](#conclusion)

---

## Project Overview

This portfolio project analyzes invoice-level SaaS subscription billing records spanning **January 2023 to December 2025** (with the latest valid invoice recorded on **December 28, 2025**). Using **MySQL 8.0.40** for structured data exploration, validation, and querying—and **Tableau Public** for interactive reporting—the project investigates revenue concentration, payment collection efficiency, account and subscription activity, repeat-billing continuity, and potential revenue risk across six dashboards.

---

## Business Problem & Objectives

Recurring revenue businesses depend on predictable billing cycles and timely invoice collections. When explicit subscription cancellation or product-usage logs are unavailable, finance and revenue operations teams must evaluate invoice histories to detect collection bottlenecks and early signs of billing inactivity.

The core objectives of this project were to:
1. **Evaluate Revenue Performance:** Quantify total invoiced and collected revenue, monthly growth trends, and revenue contributions by subscription plan, customer segment, and region.
2. **Assess Billing & Collection Efficiency:** Measure payment collection rates and isolate open invoice balances requiring collection follow-up.
3. **Analyze Account & Subscription Behavior:** Examine seat allocation, multi-subscription accounts, and plan distribution across segments and regions.
4. **Investigate Repeat-Billing & Inactivity Signals:** Track cohort repeat-billing activity and identify subscriptions with extended billing gaps as potential revenue exposure.
5. **Translate Findings into Business Actions:** Formulate practical, evidence-based recommendations while explicitly documenting analytical boundaries.

---

## Tools & Technologies

| Tool | Purpose |
| :--- | :--- |
| **MySQL 8.0.40** | Schema inspection, data validation, primary key preparation, and 31 structured analytical queries |
| **Tableau Public** | Design and publication of six interactive executive and operational dashboards |
| **SQL** | CTEs, window functions (`LAG()`, `OVER`, `PARTITION BY`, ranking), conditional aggregation, subqueries, date functions (`DATE_FORMAT()`, `DATEDIFF()`, `TIMESTAMPDIFF()`), cohort analysis, and billing-gap modeling |
| **GitHub** | Project documentation, repository organization, and portfolio presentation |

---

## Dataset Description & Schema

The analysis is based on a single invoice-level table named **`invoices`** covering **January 2023 through December 2025**.

### Table Schema (`invoices`)

| Column | Description |
| :--- | :--- |
| `invoice_id` | Unique invoice identifier (Primary Key, `VARCHAR(100) NOT NULL`) |
| `invoice_date` | Date of invoice generation (`DATE`) |
| `invoice_status` | Invoice status: `paid`, `open`, or `void` |
| `account_id` | Customer account identifier (repeats across multiple invoice records) |
| `region` | Geographical region (`EMEA`, `NA`, `LATAM`, `APAC`) |
| `segment` | Customer business segment (`Enterprise`, `Mid-Market`, `SMB`) |
| `subscription_id` | Subscription identifier (repeats across recurring invoice histories) |
| `plan_name` | SaaS subscription plan (`Enterprise`, `Scale`, `Growth`, `Starter`) |
| `seats` | Number of subscribed seats |
| `mrr` | Monthly recurring revenue |
| `amount_due` | Invoice amount due |
| `amount_paid` | Amount collected against the invoice |

### Dataset Characteristics & Business Definitions

- **Data Integrity:** Validation queries confirmed zero `NULL` values across columns and zero duplicate `invoice_id` records.
- **Financial Field Consistency:** At the invoice level, `mrr` and `amount_due` are identical. Paid invoices have `amount_paid = amount_due`, open invoices have `amount_paid = 0`, and zero partial-payment records exist.
- **Paid Invoice:** An invoice with `invoice_status = 'paid'`.
- **Open Invoice:** An invoice with `invoice_status = 'open'`, representing an outstanding uncollected balance in this dataset.
- **Void Invoice:** An invoice with `invoice_status = 'void'`, excluded where business definitions require valid billing activity.
- **Collection Rate:** Amount collected divided by the relevant valid invoiced amount, expressed as a percentage.
- **Potentially Inactive Subscription:** A subscription whose latest valid invoice date is more than **30 days** before the dataset's latest valid invoice date (**December 28, 2025**).
- **MRR Associated with Potentially Inactive Subscriptions:** Total MRR tied to potentially inactive subscriptions—treated as a revenue exposure indicator rather than confirmed lost revenue.
- **Repeat Billing:** Observed billing activity for a subscription across multiple periods (an operational proxy rather than confirmed customer retention).

---

## Project Workflow

1. **Business Understanding:** Defined key analytical questions across revenue concentration, collection efficiency, subscription behavior, repeat billing, and inactivity risk.
2. **Data Understanding:** Reviewed table structure, date coverage, invoice statuses, and the many-to-one relationship between invoices, subscriptions, and customer accounts.
3. **Data Validation & Preparation:** Verified column types via `INFORMATION_SCHEMA.COLUMNS`, standardized `invoice_date` as `DATE`, converted `invoice_id` from a text/BLOB import type to `VARCHAR(100) NOT NULL` to establish a Primary Key, and validated nulls, duplicates, and partial payments.
4. **SQL Analysis:** Built 31 numbered SQL queries covering validation, billing, collections, subscriptions, revenue trends, cohorts, and billing gaps.
5. **Metric Validation:** Audited metric logic to distinguish `open` vs. `void` invoices and separate analytical proxies from confirmed churn or overdue status.
6. **Tableau Visualization:** Designed and published six interactive dashboards on Tableau Public.
7. **Business Interpretation:** Synthesized findings into prioritized business recommendations grounded in dataset limitations.

---

## SQL Analysis

The SQL analysis consists of **31 numbered queries**, organized into five logical script modules:

### A. Data Exploration & Validation (`01_data_validation.sql` — Queries 1–3B)
- Inspected column names and data types (`Query 1`) and standardized `invoice_date` to `DATE` (`Query 1A`).
- Verified zero `NULL` values using conditional aggregation (`Query 2`) and zero duplicate `invoice_id` values (`Query 3`).
- Confirmed repeating `account_id` behavior (`Query 3A`) and converted `invoice_id` to `VARCHAR(100) NOT NULL` before enforcing the Primary Key (`Query 3B`).

### B. Invoice & Billing Analysis (`03_billing_collections.sql` — Queries 4–5, 18, 21–24)
- Calculated invoice counts and percentage shares across `paid`, `open`, and `void` statuses using window aggregation (`Query 4`).
- Verified zero partial payments and calculated total invoiced, collected, and outstanding balances (`Query 5`).
- Tracked monthly collected revenue trends (`Query 18`), payment collection rates by plan excluding void invoices (`Query 21`), outstanding revenue by region (`Query 22`) and subscription plan (`Query 23`), and a segment-level billing summary (`Query 24`).

### C. Subscription & Account Analysis (`04_subscription_analysis.sql` — Queries 6–13)
- Evaluated latest valid invoice dates and 30-day inactivity flags by subscription (`Query 6`), region (`Queries 7–8`), and subscription plan (`Query 9`).
- Analyzed subscription distributions by segment (`Query 10`) and region/plan (`Query 11`), average seats per subscription by plan (`Query 12`), and accounts holding multiple distinct subscriptions (`Query 13`).

### D. Revenue Analysis (`02_revenue_analysis.sql` — Queries 14–17, 19–20, 27–28)
- Quantified total revenue, revenue share, and average invoice value by region (`Query 14`), customer segment (`Query 15`), and subscription plan (`Query 16`), plus average invoice value across plan-region combinations (`Query 19`).
- Analyzed monthly invoiced revenue trends (`Query 17`), plan revenue ranking with cumulative contribution (`Query 20`), month-over-month revenue growth using `LAG()` (`Query 27`), and top accounts by recurring revenue (`Query 28`).

### E. Cohort & Billing Gap Analysis (`05_cohort_and_billing_gaps.sql` — Queries 25–26, 29–31)
- Constructed monthly subscription cohorts based on first valid invoice month (`Query 25`) and calculated repeat-billing percentages over time (`Query 26`).
- Used `LAG()` partitioned by `account_id` (`DATEDIFF` > 30 days, `Query 29`) and `subscription_id` (`TIMESTAMPDIFF(MONTH)` > 1, `Query 30`) to detect billing gaps.
- Executed reconciled inactivity and MRR exposure modeling excluding void invoices (`Query 31`), identifying **938 potentially inactive subscriptions** and **335,424 in associated MRR**.

---

## Tableau Dashboards

Six interactive dashboards are published on **[Tableau Public](https://public.tableau.com/app/profile/nandavardhan.reddy.kopparthi/viz/Saas_17969243554520)**:

1. **[Dashboard 1 — Executive Overview](https://public.tableau.com/views/Saas_17969243554520/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link):** Primary entry point summarizing core KPIs, overall revenue, collection efficiency, account/subscription counts, and inactivity risk.
2. **Dashboard 2 — Revenue Performance:** Multi-dimensional revenue breakdown across monthly trends, regions, customer segments, and subscription plans.
3. **Dashboard 3 — Billing & Collections:** Analysis of total amount due, collected revenue, open invoice volume, collection rates, and outstanding balances by region and plan.
4. **Dashboard 4 — Subscription & Account Analysis:** Subscription distribution across segments, regions, and plans, alongside seat counts per subscription and multi-subscription account patterns.
5. **Dashboard 5 — Retention & Revenue Risk:** Subscription cohort repeat-billing progression, account- and subscription-level billing gaps, potentially inactive subscriptions, and associated MRR exposure.
6. **[Dashboard 6 — Executive Insights & Business Recommendations](https://public.tableau.com/views/Saas_17969243554520/Dashboard6?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link):** Summary of key analytical findings paired with prioritized business actions.

*(Upload exported dashboard PNGs to a `screenshots/` directory in this repository to embed visual previews directly in this section.)*

---

## Key KPIs & Findings

### Overall Executive Metrics

| Metric | Value | Analytical Note |
| :--- | ---: | :--- |
| **Total Invoiced Revenue** | **29,506,774** | Cumulative invoiced volume across Jan 2023 – Dec 2025 |
| **Collection Rate** | **~93.77%** | Share of valid invoiced amount collected |
| **Total Accounts** | **5,000** | Distinct customer accounts |
| **Total Subscriptions** | **5,000** | Distinct subscription records |
| **Potentially Inactive Subscriptions** | **938** | **18.76%** of subscriptions (>30 days since latest valid invoice) |
| **Associated MRR Exposure** | **335,424** | Sum of MRR tied to potentially inactive subscriptions |

---

### Revenue by Subscription Plan

| Subscription Plan | Revenue | Revenue Contribution |
| :--- | ---: | ---: |
| **Enterprise** | 11,997,561 | 40.66% |
| **Scale** | 9,715,591 | 32.93% |
| **Growth** | 5,698,023 | 19.31% |
| **Starter** | 2,095,599 | 7.10% |

> **Key Finding:** **Enterprise** and **Scale** together contribute approximately **73.59%** of total invoiced revenue.

---

### Revenue by Customer Segment

| Segment | Revenue | Revenue Contribution | Average Invoice Value | Accounts |
| :--- | ---: | ---: | ---: | ---: |
| **Mid-Market** | 12,422,094 | 42.10% | 621.17 | 1,173 |
| **Enterprise** | 9,979,993 | 33.82% | 1,929.25 | 305 |
| **SMB** | 7,104,687 | 24.08% | 117.87 | 3,522 |

> **Key Finding:** **Mid-Market** generates the largest revenue share (42.10%), while **Enterprise** achieves the highest average invoice value (1,929.25) across 305 accounts.

---

### Revenue by Region

| Region | Revenue | Revenue Contribution | Average Invoice Value |
| :--- | ---: | ---: | ---: |
| **EMEA** | 7,771,842 | 26.34% | 355.04 |
| **NA** | 7,471,800 | 25.32% | 345.63 |
| **LATAM** | 7,200,712 | 24.40% | 339.11 |
| **APAC** | 7,062,420 | 23.93% | 341.08 |

> **Key Finding:** **EMEA** leads regional revenue contribution (26.34%), though revenue is balanced fairly evenly across all four regions.

---

### Collection Performance & Outstanding Balances

#### Collection Performance by Subscription Plan (Excluding Void Invoices)

| Plan | Amount Due | Amount Paid | Outstanding | Collection Rate |
| :--- | ---: | ---: | ---: | ---: |
| **Enterprise** | 11,995,062 | 11,226,713 | 768,349 | 93.59% |
| **Scale** | 9,711,236 | 9,105,658 | 605,578 | 93.76% |
| **Growth** | 5,696,343 | 5,342,148 | 354,195 | 93.78% |
| **Starter** | 2,094,481 | 1,964,882 | 129,599 | 93.81% |

#### Outstanding Revenue by Region

| Region | Outstanding Amount | Share of Total Outstanding |
| :--- | ---: | ---: |
| **NA** | 482,059 | 25.95% |
| **EMEA** | 467,449 | 25.16% |
| **LATAM** | 458,156 | 24.66% |
| **APAC** | 450,057 | 24.23% |

> **Key Finding:** Collection rates are consistent across tiers (~93.59%–93.81%), while **Enterprise** (768,349) and **Scale** (605,578) account for approximately **73.96%** of total outstanding invoice value.

---

### Late-2025 Monthly Revenue Trend & December Billing Position

Monthly revenue peaked in **September 2025** and declined across three consecutive months:

| Month | Revenue | Month-over-Month Change |
| :--- | ---: | ---: |
| **September 2025** | 1,423,151 | Peak |
| **October 2025** | 1,421,217 | -0.14% |
| **November 2025** | 1,407,844 | -0.94% |
| **December 2025** | 1,393,744 | -1.00% |

#### December 2025 Billing Snapshot

| Metric | Value |
| :--- | ---: |
| **Open invoices** | 4,058 |
| **Void invoices** | 4 |
| **Paid invoices** | 0 |
| **Amount due on open invoices** | 1,393,744 |

---

### Potentially Inactive Subscriptions & Cohort Repeat Billing

#### Potentially Inactive Subscriptions by Region

| Region | Potentially Inactive Subscriptions | Associated MRR |
| :--- | ---: | ---: |
| **EMEA** | 235 | 92,939 |
| **NA** | 240 | 87,906 |
| **LATAM** | 223 | 79,861 |
| **APAC** | 240 | 74,718 |
| **Total** | **938 (18.76%)** | **335,424** |

#### Cohort Repeat-Billing Example (January 2023 Cohort — Initial Size: 82)

| Cohort Period | Month 0 | Month 1 | Month 2 | Month 3 | Month 4 | Month 11 | Month 20 | Month 35 |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Subscriptions with Billing Activity** | 82 | 82 | 82 | 82 | 78 | 67 | 58 | 57 |

- By **Month 35**, **57 of 82** subscriptions in the January 2023 cohort exhibited valid billing activity (**~69.51% observed repeat-billing rate**).

---

## Business Insights

1. **Revenue Concentration in Enterprise & Scale:** Accounting for **73.59%** of invoiced revenue, Enterprise and Scale represent the financial core of the business and warrant close executive monitoring.
2. **Strong Collection Rate, Material Uncollected Balances:** While an overall collection rate of **~93.77%** indicates healthy billing operations, substantial open balances remain across Enterprise and Scale.
3. **Concentration of Outstanding Invoice Value:** **73.96%** of outstanding invoice value resides in Enterprise and Scale plans, making targeted high-value collections the most efficient path to cash recovery.
4. **Potential Subscription Inactivity Signal:** **938 subscriptions (18.76%)** had no valid invoice activity within 30 days of December 28, 2025, representing **335,424** in associated MRR—highest in EMEA (92,939) and NA (87,906).
5. **Three-Month Revenue Softening in Q4 2025:** Consecutive monthly declines from September to December 2025 (-0.14%, -0.94%, and -1.00%) warrant segment- and plan-level investigation to isolate root drivers.
6. **Balanced Regional Performance:** Revenue is evenly distributed across EMEA, NA, LATAM, and APAC (23.93%–26.34%), requiring balanced monitoring of both revenue volume and open receivables across regions.

---

## Business Recommendations

1. **Prioritize High-Value Open Invoice Collections:** Focus accounts-receivable follow-up on open **Enterprise** (768,349) and **Scale** (605,578) balances to recover the largest share of uncollected revenue.
2. **Audit the 938 Potentially Inactive Subscriptions:** Review flagged subscriptions—beginning with EMEA and NA—to verify whether billing gaps reflect normal multi-month/annual billing cycles, temporary pauses, or unrecorded churn.
3. **Triage Outreach Using Associated MRR (335,424):** Use associated MRR exposure to prioritize customer-success reviews rather than treating the figure as confirmed lost revenue.
4. **Investigate Q4 2025 Revenue Contraction:** Decompose the September–December 2025 decline by subscription plan, segment, and region to pinpoint where billings softened.
5. **Monitor Collection & Inactivity KPIs Continuously:** Track collection rates, open balances, and 30-day billing-gap flags regularly across plans and regions.
6. **Standardize Invoice Status Definitions Across SQL & BI:** Enforce uniform exclusion of `void` invoices and clear separation of `open` vs. `void` counts across all SQL queries and Tableau views.

---

## Project Limitations & Analytical Assumptions

To ensure transparent interpretation, the following analytical distinctions and technical caveats apply:

- **Invoice-Level Data Only:** The dataset contains billing records (`invoices`) without subscription cancellation dates, contract terms, or product-usage telemetry.
- **Inactivity Proxy vs. Confirmed Churn:** A gap greater than 30 days since a subscription's latest valid invoice indicates *potential inactivity*, not confirmed cancellation.
- **Open vs. Overdue Invoices:** Because invoice due dates and payment terms are not present in the schema, `open` invoices represent *outstanding* balances rather than verified *overdue* receivables.
- **Repeat Billing vs. Customer Retention:** Cohort repeat-billing rates reflect observed billing continuity rather than contractual customer retention.
- **MRR Exposure vs. Lost Revenue:** The **335,424** MRR tied to potentially inactive subscriptions represents *potential revenue exposure*, not confirmed lost revenue.
- **Invoice Field Structure:** In the supplied dataset, `mrr` equals `amount_due` at the invoice level, and no partial payments occur.
- **SQL Reconciliation & Technical Notes:**
  - Early exploratory queries (`Queries 5, 6–9, and 18`) require standardized `invoice_status <> 'void'` filtering and explicit separation of `open` vs. `void` counts to reconcile completely with final definitions (`Query 31`).
  - Early regional inactivity joins (`Query 8`) should use `LEFT JOIN` with `COALESCE` rather than `INNER JOIN` so regions with zero inactive subscriptions remain visible.
  - Account-level attribute aggregation using `MAX()` (`Query 28`) assumes segment, region, plan, and MRR remain static per account.
  - Calendar-month gap checks using `TIMESTAMPDIFF(MONTH)` (`Query 30`) evaluate month boundaries rather than exact 30-day intervals.

---

## Repository Structure

Planned repository layout for organizing the SQL scripts, Tableau workbook, and dashboard screenshots *(upload the respective files to these paths to activate direct repository links)*:

```text
saas-customer-retention-revenue-intelligence/
?
??? README.md
?
??? sql/
?   ??? 01_data_validation.sql
?   ??? 02_revenue_analysis.sql
?   ??? 03_billing_collections.sql
?   ??? 04_subscription_analysis.sql
?   ??? 05_cohort_and_billing_gaps.sql
?
??? tableau/
?   ??? saas_analysis.twbx
?
??? screenshots/
    ??? dashboard_1_executive_overview.png
    ??? dashboard_2_revenue_performance.png
    ??? dashboard_3_billing_collections.png
    ??? dashboard_4_subscription_account_analysis.png
    ??? dashboard_5_retention_revenue_risk.png
    ??? dashboard_6_executive_insights.png

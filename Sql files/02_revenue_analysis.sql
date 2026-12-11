-- ============================================================
-- Project   : SaaS Customer Retention & Revenue Intelligence
-- Database  : MySQL 8.0.40
-- Table     : invoices
-- File      : 02_revenue_analysis.sql
-- Purpose   : Evaluate revenue performance, regional/segment/plan
--             contributions, monthly trends, MoM growth, and top accounts.
-- ============================================================

-- ------------------------------------------------------------
-- Query 14: Revenue by Region
-- Analyzes: Total invoiced revenue, revenue share, and average invoice value
--           across geographical regions.
-- Purpose : Compare regional revenue distribution.
-- Result  : Regional revenue summary ordered from highest to lowest.
-- Note    : Includes all rows in `invoices` per original reporting definition;
--           add `WHERE invoice_status <> 'void'` if restricting strictly to
--           non-void billing.
-- ------------------------------------------------------------
SELECT
    region AS `Region`,
    SUM(amount_due) AS `Total Invoiced Revenue`,
    ROUND(SUM(amount_due) * 100.0 / SUM(SUM(amount_due)) OVER (), 2) AS `Revenue Share (%)`,
    ROUND(AVG(amount_due), 2) AS `Average Invoice Value`
FROM invoices
GROUP BY region
ORDER BY `Total Invoiced Revenue` DESC;


-- ------------------------------------------------------------
-- Query 15: Revenue by Customer Segment
-- Analyzes: Invoiced revenue, revenue share, average invoice value, and
--           distinct account counts by customer segment.
-- Purpose : Evaluate revenue concentration across Enterprise, Mid-Market, and SMB.
-- Result  : Segment-level revenue and account summary.
-- ------------------------------------------------------------
SELECT
    segment AS `Customer Segment`,
    SUM(amount_due) AS `Total Invoiced Revenue`,
    ROUND(SUM(amount_due) * 100.0 / SUM(SUM(amount_due)) OVER (), 2) AS `Revenue Share (%)`,
    ROUND(AVG(amount_due), 2) AS `Average Invoice Value`,
    COUNT(DISTINCT account_id) AS `Unique Accounts`
FROM invoices
GROUP BY segment
ORDER BY `Total Invoiced Revenue` DESC;


-- ------------------------------------------------------------
-- Query 16: Revenue by Subscription Plan
-- Analyzes: Invoiced revenue, revenue share, average invoice value, and
--           unique subscription counts across subscription tiers.
-- Purpose : Identify top-performing subscription plans.
-- Result  : Plan-level revenue breakdown.
-- ------------------------------------------------------------
SELECT
    plan_name AS `Subscription Plan`,
    SUM(amount_due) AS `Total Invoiced Revenue`,
    ROUND(SUM(amount_due) * 100.0 / SUM(SUM(amount_due)) OVER (), 2) AS `Revenue Share (%)`,
    ROUND(AVG(amount_due), 2) AS `Average Invoice Value`,
    COUNT(DISTINCT subscription_id) AS `Unique Subscriptions`
FROM invoices
GROUP BY plan_name
ORDER BY `Total Invoiced Revenue` DESC;


-- ------------------------------------------------------------
-- Query 17: Monthly Invoiced Revenue Trend
-- Analyzes: Longitudinal invoiced revenue, share of total revenue, invoice
--           volume, and billed subscriptions per month.
-- Purpose : Track monthly top-line billing trajectory from Jan 2023 to Dec 2025.
-- Result  : Chronological monthly revenue series.
-- ------------------------------------------------------------
SELECT
    DATE_FORMAT(invoice_date, '%Y-%b') AS `Invoice Month`,
    SUM(amount_due) AS `Total Invoiced Revenue`,
    ROUND(SUM(amount_due) * 100.0 / SUM(SUM(amount_due)) OVER (), 2) AS `Revenue Share (%)`,
    COUNT(DISTINCT invoice_id) AS `Total Invoices`,
    COUNT(DISTINCT subscription_id) AS `Unique Subscriptions`
FROM invoices
GROUP BY
    EXTRACT(YEAR FROM invoice_date),
    EXTRACT(MONTH FROM invoice_date),
    DATE_FORMAT(invoice_date, '%Y-%b')
ORDER BY
    EXTRACT(YEAR FROM invoice_date),
    EXTRACT(MONTH FROM invoice_date);


-- ------------------------------------------------------------
-- Query 19: Average Invoice Value by Plan and Region
-- Analyzes: Cross-tabulation of revenue, revenue share, average invoice size,
--           and invoice count across region and plan combinations.
-- Purpose : Identify high-value regional plan combinations.
-- Result  : Region-plan performance breakdown ordered by revenue.
-- ------------------------------------------------------------
SELECT
    region AS `Region`,
    plan_name AS `Subscription Plan`,
    SUM(amount_due) AS `Total Invoiced Revenue`,
    ROUND(SUM(amount_due) * 100.0 / SUM(SUM(amount_due)) OVER (), 2) AS `Revenue Share (%)`,
    ROUND(AVG(amount_due), 2) AS `Average Invoice Value`,
    COUNT(DISTINCT invoice_id) AS `Total Invoices`
FROM invoices
GROUP BY region, plan_name
ORDER BY `Total Invoiced Revenue` DESC;


-- ------------------------------------------------------------
-- Query 20: Revenue Contribution and Cumulative Contribution by Subscription Plan
-- Analyzes: Pareto-style cumulative revenue share and dense rank across plans.
-- Purpose : Quantify revenue concentration in top subscription tiers.
-- Result  : Ranked plans with cumulative revenue contribution percentage.
-- ------------------------------------------------------------
WITH subscription_analysis AS (
    SELECT
        plan_name AS `Subscription Plan`,
        SUM(amount_due) AS `Total Invoiced Revenue`,
        ROUND(SUM(amount_due) * 100.0 / SUM(SUM(amount_due)) OVER (), 2) AS `Revenue Contribution (%)`
    FROM invoices
    GROUP BY plan_name
)
SELECT
    `Subscription Plan`,
    `Total Invoiced Revenue`,
    `Revenue Contribution (%)`,
    SUM(`Revenue Contribution (%)`) OVER (
        ORDER BY `Revenue Contribution (%)` DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS `Cumulative Revenue Contribution (%)`,
    DENSE_RANK() OVER (
        ORDER BY `Total Invoiced Revenue` DESC
    ) AS `Revenue Rank`
FROM subscription_analysis
ORDER BY `Revenue Rank`;


-- ------------------------------------------------------------
-- Query 27: Month-over-Month Revenue Growth (Excluding Void Invoices)
-- Analyzes: Valid monthly invoiced revenue, prior-month revenue, absolute
--           variance, and MoM percentage growth using LAG().
-- Purpose : Measure month-to-month momentum and detect consecutive declines.
-- Result  : Monthly growth series excluding void invoices.
-- ------------------------------------------------------------
SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS `Invoice Month`,
    SUM(amount_due) AS `Monthly Revenue`,
    IFNULL(
        LAG(SUM(amount_due)) OVER (ORDER BY YEAR(invoice_date), MONTH(invoice_date)),
        0
    ) AS `Previous Revenue`,
    IFNULL(
        SUM(amount_due) - LAG(SUM(amount_due)) OVER (ORDER BY YEAR(invoice_date), MONTH(invoice_date)),
        0
    ) AS `Revenue Change`,
    IFNULL(
        ROUND(
            (SUM(amount_due) - LAG(SUM(amount_due)) OVER (ORDER BY YEAR(invoice_date), MONTH(invoice_date))) * 100.0
            / NULLIF(LAG(SUM(amount_due)) OVER (ORDER BY YEAR(invoice_date), MONTH(invoice_date)), 0),
            2
        ),
        0
    ) AS `MoM Growth (%)`
FROM invoices
WHERE invoice_status <> 'void'
GROUP BY
    YEAR(invoice_date),
    MONTH(invoice_date),
    DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY
    YEAR(invoice_date),
    MONTH(invoice_date);


-- ------------------------------------------------------------
-- Query 28: Top Accounts by Recurring Revenue
-- Analyzes: Account-level MRR ranking using DENSE_RANK() on valid invoices.
-- Purpose : Identify highest-value customer accounts.
-- Result  : Accounts ranked by recurring revenue.
-- Limitation: Uses MAX() for segment, region, plan_name, and mrr, which assumes
--             these attributes remain static across all valid invoices for an account.
-- ------------------------------------------------------------
WITH accounts AS (
    SELECT
        account_id,
        MAX(segment) AS segment,
        MAX(region) AS region,
        MAX(plan_name) AS `Plan Name`,
        MAX(mrr) AS `Monthly Recurring Revenue`
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY account_id
)
SELECT
    account_id AS `Account ID`,
    segment AS `Segment`,
    region AS `Region`,
    `Plan Name`,
    `Monthly Recurring Revenue`,
    DENSE_RANK() OVER (
        ORDER BY `Monthly Recurring Revenue` DESC
    ) AS `Revenue Rank`
FROM accounts
ORDER BY `Revenue Rank`, account_id;
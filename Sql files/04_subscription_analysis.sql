-- ============================================================
-- Project   : SaaS Customer Retention & Revenue Intelligence
-- Database  : MySQL 8.0.40
-- Table     : invoices
-- File      : 04_subscription_analysis.sql
-- Purpose   : Analyze subscription distribution, seat counts, multi-subscription
--             accounts, and 30-day potential inactivity across regions and plans.
-- ============================================================

-- ------------------------------------------------------------
-- Query 6: Latest Valid Invoice Date per Subscription & Potential Inactivity
-- Analyzes: Count of subscriptions whose latest valid (`<> 'void'`) invoice
--           is more than 30 days before the dataset's latest valid invoice date.
-- Purpose : Identify potentially inactive subscriptions (operational proxy,
--           not confirmed churn).
-- Result  : Total count of potentially inactive subscriptions.
-- Note    : Reconciled to exclude `void` invoices consistently with Query 31.
-- ------------------------------------------------------------
WITH latest_invoice AS (
    SELECT
        subscription_id,
        MAX(invoice_date) AS latest_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
dataset_date AS (
    SELECT
        MAX(invoice_date) AS max_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
)
SELECT
    COUNT(*) AS `Potentially Inactive Subscriptions`
FROM latest_invoice
CROSS JOIN dataset_date
WHERE DATEDIFF(max_invoice_date, latest_invoice_date) > 30;


-- ------------------------------------------------------------
-- Query 7: Potentially Inactive Subscriptions by Region
-- Analyzes: Regional count and share of subscriptions with >30 days since
--           their latest valid invoice.
-- Purpose : Assess regional distribution of potentially inactive subscriptions.
-- Result  : Regional count and percentage share of potentially inactive
--           subscriptions.
-- Note    : Reconciled to exclude `void` invoices.
-- ------------------------------------------------------------
WITH latest_invoice AS (
    SELECT
        subscription_id,
        MAX(invoice_date) AS latest_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
dataset_date AS (
    SELECT
        MAX(invoice_date) AS max_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
)
SELECT
    i.region AS `Region`,
    COUNT(DISTINCT li.subscription_id) AS `Potentially Inactive Subscriptions`,
    ROUND(
        COUNT(DISTINCT li.subscription_id) * 100.0
        / NULLIF(SUM(COUNT(DISTINCT li.subscription_id)) OVER (), 0),
        2
    ) AS `Share of Inactive Total (%)`
FROM latest_invoice li
JOIN invoices i
    ON li.subscription_id = i.subscription_id
CROSS JOIN dataset_date d
WHERE i.invoice_status <> 'void'
  AND DATEDIFF(d.max_invoice_date, li.latest_invoice_date) > 30
GROUP BY i.region
ORDER BY `Potentially Inactive Subscriptions` DESC;


-- ------------------------------------------------------------
-- Query 8: Regional Inactivity Rate
-- Analyzes: Total valid subscriptions vs. potentially inactive subscriptions
--           and regional inactivity percentage.
-- Purpose : Measure relative inactivity incidence across regions without
--           dropping regions that have zero inactive subscriptions.
-- Result  : Regional inactivity rates ordered highest to lowest.
-- Note    : Reconciled to exclude `void` invoices and updated to use LEFT JOIN
--           with COALESCE so regions with 0 inactive subscriptions are preserved.
-- ------------------------------------------------------------
WITH latest_invoice AS (
    SELECT
        subscription_id,
        MAX(invoice_date) AS latest_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
dataset_date AS (
    SELECT
        MAX(invoice_date) AS max_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
),
regional_totals AS (
    SELECT
        region,
        COUNT(DISTINCT subscription_id) AS total_subscriptions
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY region
),
inactive AS (
    SELECT
        i.region,
        COUNT(DISTINCT li.subscription_id) AS inactive_subscriptions
    FROM latest_invoice li
    JOIN invoices i
        ON li.subscription_id = i.subscription_id
    CROSS JOIN dataset_date d
    WHERE i.invoice_status <> 'void'
      AND DATEDIFF(d.max_invoice_date, li.latest_invoice_date) > 30
    GROUP BY i.region
)
SELECT
    rt.region AS `Region`,
    rt.total_subscriptions AS `Total Subscriptions`,
    COALESCE(ia.inactive_subscriptions, 0) AS `Potentially Inactive Subscriptions`,
    ROUND(
        COALESCE(ia.inactive_subscriptions, 0) * 100.0
        / NULLIF(rt.total_subscriptions, 0),
        2
    ) AS `Inactivity Rate (%)`
FROM regional_totals rt
LEFT JOIN inactive ia
    ON rt.region = ia.region
ORDER BY `Inactivity Rate (%)` DESC;


-- ------------------------------------------------------------
-- Query 9: Inactivity Rate by Subscription Plan
-- Analyzes: Total valid subscriptions vs. potentially inactive subscriptions
--           by subscription plan.
-- Purpose : Compare potential inactivity rates across Starter, Growth, Scale,
--           and Enterprise tiers.
-- Result  : Plan-level potential inactivity summary.
-- Note    : Reconciled to exclude `void` invoices and use LEFT JOIN + COALESCE.
-- ------------------------------------------------------------
WITH latest AS (
    SELECT
        subscription_id,
        MAX(invoice_date) AS latest_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
max_date AS (
    SELECT
        MAX(invoice_date) AS latest_date
    FROM invoices
    WHERE invoice_status <> 'void'
),
plan_data AS (
    SELECT
        plan_name,
        COUNT(DISTINCT subscription_id) AS total_subscriptions
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY plan_name
),
inactive_data AS (
    SELECT
        i.plan_name,
        COUNT(DISTINCT l.subscription_id) AS inactive_subscriptions
    FROM invoices i
    JOIN latest l
        ON i.subscription_id = l.subscription_id
    CROSS JOIN max_date
    WHERE i.invoice_status <> 'void'
      AND DATEDIFF(latest_date, l.latest_invoice_date) > 30
    GROUP BY i.plan_name
)
SELECT
    r.plan_name AS `Subscription Plan`,
    r.total_subscriptions AS `Total Subscriptions`,
    COALESCE(i.inactive_subscriptions, 0) AS `Potentially Inactive Subscriptions`,
    ROUND(
        COALESCE(i.inactive_subscriptions, 0) * 100.0
        / NULLIF(r.total_subscriptions, 0),
        2
    ) AS `Inactive Share (%)`
FROM plan_data r
LEFT JOIN inactive_data i
    ON r.plan_name = i.plan_name
ORDER BY `Inactive Share (%)` DESC;


-- ------------------------------------------------------------
-- Query 10: Subscription Distribution by Customer Segment
-- Analyzes: Unique subscription counts and percentage shares across customer
--           segments.
-- Purpose : Understand subscription footprint by segment.
-- Result  : Segment-level subscription distribution.
-- ------------------------------------------------------------
SELECT
    segment AS `Customer Segment`,
    COUNT(DISTINCT subscription_id) AS `Total Subscriptions`,
    ROUND(
        COUNT(DISTINCT subscription_id) * 100.0
        / SUM(COUNT(DISTINCT subscription_id)) OVER (),
        2
    ) AS `Subscription Share (%)`
FROM invoices
GROUP BY segment
ORDER BY `Total Subscriptions` DESC;


-- ------------------------------------------------------------
-- Query 11: Subscription Distribution by Region and Plan
-- Analyzes: Unique subscription counts and percentage shares across every
--           region-plan combination.
-- Purpose : Map product tier adoption across geographical territories.
-- Result  : Region-plan subscription breakdown.
-- ------------------------------------------------------------
SELECT
    region AS `Region`,
    plan_name AS `Plan`,
    COUNT(DISTINCT subscription_id) AS `Total Subscriptions`,
    ROUND(
        COUNT(DISTINCT subscription_id) * 100.0
        / SUM(COUNT(DISTINCT subscription_id)) OVER (),
        2
    ) AS `Subscription Share (%)`
FROM invoices
GROUP BY region, plan_name
ORDER BY `Total Subscriptions` DESC;


-- ------------------------------------------------------------
-- Query 12: Average Seats per Subscription by Plan
-- Analyzes: Average, maximum, and minimum seat counts per subscription across
--           plans using peak seats per subscription-plan pair.
-- Purpose : Evaluate user seat sizing across subscription tiers.
-- Result  : Seat statistics per plan.
-- ------------------------------------------------------------
WITH subscription_data AS (
    SELECT
        subscription_id,
        plan_name,
        MAX(seats) AS seats
    FROM invoices
    GROUP BY subscription_id, plan_name
)
SELECT
    plan_name AS `Plan`,
    COUNT(DISTINCT subscription_id) AS `Total Subscriptions`,
    ROUND(AVG(seats), 1) AS `Average Seats`,
    MAX(seats) AS `Maximum Seats`,
    MIN(seats) AS `Minimum Seats`
FROM subscription_data
GROUP BY plan_name
ORDER BY `Total Subscriptions` DESC;


-- ------------------------------------------------------------
-- Query 13: Identify Accounts with Multiple Subscriptions
-- Analyzes: Customer accounts linked to more than one distinct subscription_id.
-- Purpose : Detect multi-subscription account expansion or separate product lines.
-- Result  : Accounts with subscription_count <> 1 (0 rows if 1:1 mapping holds).
-- ------------------------------------------------------------
SELECT
    account_id AS `Account ID`,
    COUNT(DISTINCT subscription_id) AS `Subscription Count`
FROM invoices
GROUP BY account_id
HAVING COUNT(DISTINCT subscription_id) <> 1;
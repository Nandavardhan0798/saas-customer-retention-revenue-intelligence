-- ============================================================
-- Project   : SaaS Customer Retention & Revenue Intelligence
-- Database  : MySQL 8.0.40
-- Table     : invoices
-- File      : 05_cohort_and_billing_gaps.sql
-- Purpose   : Analyze monthly subscription cohorts, repeat-billing rates,
--             account/subscription billing gaps, and MRR exposure from
--             potentially inactive subscriptions.
-- ============================================================

-- ------------------------------------------------------------
-- Query 25: Monthly Subscription Cohorts
-- Analyzes: Subscription billing activity grouped by initial valid invoice
--           month (`Cohort Month`) and elapsed months (`Month Index`).
-- Purpose : Track longitudinal repeat-billing counts across monthly cohorts
--           (observed billing continuity, not confirmed retention).
-- Result  : Active billed subscription counts per cohort and month index.
-- ------------------------------------------------------------
WITH subscription_cohorts AS (
    SELECT
        subscription_id,
        MIN(invoice_date) AS first_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
cohort_activity AS (
    SELECT
        DATE_FORMAT(sc.first_invoice_date, '%Y-%m') AS `Cohort Month`,
        DATE_FORMAT(i.invoice_date, '%Y-%m') AS `Invoice Month`,
        TIMESTAMPDIFF(
            MONTH,
            CAST(DATE_FORMAT(sc.first_invoice_date, '%Y-%m-01') AS DATE),
            CAST(DATE_FORMAT(i.invoice_date, '%Y-%m-01') AS DATE)
        ) AS `Month Index`,
        COUNT(DISTINCT i.subscription_id) AS `Active Billed Subscriptions`
    FROM invoices i
    JOIN subscription_cohorts sc
        ON i.subscription_id = sc.subscription_id
    WHERE i.invoice_status <> 'void'
    GROUP BY
        DATE_FORMAT(sc.first_invoice_date, '%Y-%m'),
        DATE_FORMAT(i.invoice_date, '%Y-%m'),
        TIMESTAMPDIFF(
            MONTH,
            CAST(DATE_FORMAT(sc.first_invoice_date, '%Y-%m-01') AS DATE),
            CAST(DATE_FORMAT(i.invoice_date, '%Y-%m-01') AS DATE)
        )
)
SELECT
    `Cohort Month`,
    `Invoice Month`,
    `Month Index`,
    `Active Billed Subscriptions`
FROM cohort_activity
ORDER BY
    `Cohort Month`,
    `Month Index`;


-- ------------------------------------------------------------
-- Query 26: Cohort-Based Repeat-Billing Percentage
-- Analyzes: Cohort repeat-billing percentage relative to Month 0 cohort size
--           using FIRST_VALUE() window function.
-- Purpose : Quantify ongoing billing continuity across cohort ages.
-- Result  : Cohort size, active billed subscriptions, and repeat-billing rate (%).
-- Note    : Measures observed repeat billing rather than verified customer
--           retention due to absence of lifecycle cancellation records.
-- ------------------------------------------------------------
WITH subscription_cohorts AS (
    SELECT
        subscription_id,
        MIN(invoice_date) AS first_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
cohort_activity AS (
    SELECT
        DATE_FORMAT(sc.first_invoice_date, '%Y-%m') AS `Cohort Month`,
        DATE_FORMAT(i.invoice_date, '%Y-%m') AS `Invoice Month`,
        TIMESTAMPDIFF(
            MONTH,
            CAST(DATE_FORMAT(sc.first_invoice_date, '%Y-%m-01') AS DATE),
            CAST(DATE_FORMAT(i.invoice_date, '%Y-%m-01') AS DATE)
        ) AS `Month Index`,
        COUNT(DISTINCT i.subscription_id) AS `Active Billed Subscriptions`
    FROM invoices i
    JOIN subscription_cohorts sc
        ON i.subscription_id = sc.subscription_id
    WHERE i.invoice_status <> 'void'
    GROUP BY
        DATE_FORMAT(sc.first_invoice_date, '%Y-%m'),
        DATE_FORMAT(i.invoice_date, '%Y-%m'),
        TIMESTAMPDIFF(
            MONTH,
            CAST(DATE_FORMAT(sc.first_invoice_date, '%Y-%m-01') AS DATE),
            CAST(DATE_FORMAT(i.invoice_date, '%Y-%m-01') AS DATE)
        )
)
SELECT
    `Cohort Month`,
    `Month Index`,
    FIRST_VALUE(`Active Billed Subscriptions`) OVER (
        PARTITION BY `Cohort Month`
        ORDER BY `Month Index`
    ) AS `Cohort Size`,
    `Active Billed Subscriptions`,
    ROUND(
        `Active Billed Subscriptions` * 100.0 /
        FIRST_VALUE(`Active Billed Subscriptions`) OVER (
            PARTITION BY `Cohort Month`
            ORDER BY `Month Index`
        ),
        2
    ) AS `Repeat Billing Rate (%)`
FROM cohort_activity
ORDER BY
    `Cohort Month`,
    `Month Index`;


-- ------------------------------------------------------------
-- Query 29: Account-Level Billing Gaps (> 30 Days)
-- Analyzes: Consecutive valid invoice dates per account using LAG() and
--           DATEDIFF().
-- Purpose : Detect irregular billing intervals or billing pauses at the
--           account level.
-- Result  : Account billing intervals exceeding 30 days.
-- ------------------------------------------------------------
WITH invoice_history AS (
    SELECT
        account_id,
        invoice_date,
        LAG(invoice_date) OVER (
            PARTITION BY account_id
            ORDER BY invoice_date
        ) AS previous_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
),
billing_gaps AS (
    SELECT
        account_id,
        previous_invoice_date,
        invoice_date AS current_invoice_date,
        DATEDIFF(invoice_date, previous_invoice_date) AS gap_days
    FROM invoice_history
    WHERE previous_invoice_date IS NOT NULL
)
SELECT
    account_id AS `Account ID`,
    previous_invoice_date AS `Previous Invoice Date`,
    current_invoice_date AS `Current Invoice Date`,
    gap_days AS `Gap (Days)`
FROM billing_gaps
WHERE gap_days > 30
ORDER BY account_id, current_invoice_date;


-- ------------------------------------------------------------
-- Query 30: Subscription-Level Billing Gaps (> 1 Month)
-- Analyzes: Consecutive valid invoice dates per subscription using LAG() and
--           TIMESTAMPDIFF(MONTH).
-- Purpose : Identify missed monthly billing cycles at the subscription level.
-- Result  : Subscription billing gaps exceeding 1 calendar month.
-- Note    : TIMESTAMPDIFF(MONTH) evaluates full month boundaries rather than
--           exact 30-day intervals.
-- ------------------------------------------------------------
WITH invoice_history AS (
    SELECT
        subscription_id,
        invoice_date,
        LAG(invoice_date) OVER (
            PARTITION BY subscription_id
            ORDER BY invoice_date
        ) AS previous_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
),
billing_gaps AS (
    SELECT
        subscription_id,
        previous_invoice_date,
        invoice_date AS current_invoice_date,
        TIMESTAMPDIFF(
            MONTH,
            previous_invoice_date,
            invoice_date
        ) AS gap_months
    FROM invoice_history
    WHERE previous_invoice_date IS NOT NULL
)
SELECT
    subscription_id AS `Subscription ID`,
    previous_invoice_date AS `Previous Invoice Date`,
    current_invoice_date AS `Current Invoice Date`,
    gap_months AS `Gap (Months)`
FROM billing_gaps
WHERE gap_months > 1
ORDER BY subscription_id, current_invoice_date;


-- ------------------------------------------------------------
-- Query 31: Potentially Inactive Subscriptions & MRR Exposure by Region
-- Analyzes: Subscriptions with >30 days since their latest valid invoice
--           relative to the dataset's latest valid invoice date (Dec 28, 2025),
--           aggregated with associated MRR by region.
-- Purpose : Quantify regional potential inactivity and MRR exposure (revenue
--           at risk, not confirmed lost revenue).
-- Result  : Regional count of potentially inactive subscriptions and MRR at risk
--           (938 total subscriptions; 335,424 total associated MRR).
-- Note    : Uses MAX() for account_id, region, and mrr per subscription,
--           assuming single-region and stable MRR attributes per subscription.
-- ------------------------------------------------------------
WITH subscription_activity AS (
    SELECT
        subscription_id,
        MAX(account_id) AS account_id,
        MAX(region) AS region,
        MAX(mrr) AS mrr,
        MAX(invoice_date) AS latest_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
    GROUP BY subscription_id
),
latest_dataset_date AS (
    SELECT
        MAX(invoice_date) AS max_invoice_date
    FROM invoices
    WHERE invoice_status <> 'void'
),
potentially_inactive AS (
    SELECT
        sa.subscription_id,
        sa.account_id,
        sa.region,
        sa.mrr,
        sa.latest_invoice_date,
        DATEDIFF(
            ld.max_invoice_date,
            sa.latest_invoice_date
        ) AS days_since_last_invoice
    FROM subscription_activity sa
    CROSS JOIN latest_dataset_date ld
    WHERE DATEDIFF(
        ld.max_invoice_date,
        sa.latest_invoice_date
    ) > 30
)
SELECT
    region AS `Region`,
    COUNT(DISTINCT subscription_id) AS `Potentially Inactive Subscriptions`,
    SUM(mrr) AS `Associated MRR Exposure`
FROM potentially_inactive
GROUP BY region
ORDER BY `Associated MRR Exposure` DESC;
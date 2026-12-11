-- ============================================================
-- Project   : SaaS Customer Retention & Revenue Intelligence
-- Database  : MySQL 8.0.40
-- Table     : invoices
-- File      : 03_billing_collections.sql
-- Purpose   : Analyze invoice statuses, payment behavior, collection rates,
--             and outstanding balances across plans, regions, and segments.
-- ============================================================

-- ------------------------------------------------------------
-- Query 4: Invoice Status Distribution
-- Analyzes: Counts and percentage distribution of `paid`, `open`, and `void`
--           invoices.
-- Purpose : Understand overall billing status composition.
-- Result  : Invoice counts and share (%) per status.
-- ------------------------------------------------------------
SELECT
    invoice_status AS `Invoice Status`,
    COUNT(*) AS `Invoice Count`,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS `Invoice Count (%)`
FROM invoices
GROUP BY invoice_status;


-- ------------------------------------------------------------
-- Query 5: Partial Payment Validation & Reconciled Financial Totals
-- Analyzes: Presence of partial payments and overall valid billing totals
--           (excluding void invoices).
-- Purpose : Verify whether invoices are settled in full or remain completely
--           unpaid, and compute total valid invoiced, collected, and open amounts.
-- Result  : Part A returns 0 partial-payment rows; Part B returns reconciled
--           financial totals for valid (non-void) billing activity.
-- Note    : Reconciled to exclude `void` invoices so totals align with valid
--           billing definitions.
-- ------------------------------------------------------------
-- Part A: Check for partial payments
SELECT *
FROM invoices
WHERE amount_due <> amount_paid
  AND amount_paid <> 0;

-- Part B: Reconciled financial totals (excluding void invoices)
SELECT
    SUM(amount_due) AS `Total Valid Invoiced Amount`,
    SUM(CASE WHEN invoice_status = 'paid' THEN amount_paid ELSE 0 END) AS `Total Collected Amount`,
    SUM(CASE WHEN invoice_status = 'open' THEN amount_due ELSE 0 END) AS `Total Outstanding Amount`
FROM invoices
WHERE invoice_status <> 'void';


-- ------------------------------------------------------------
-- Query 18: Monthly Collected Revenue Trend (Reconciled Status Separation)
-- Analyzes: Monthly collected revenue, paid invoices, open (outstanding)
--           invoices, void invoices, and valid collection rate.
-- Purpose : Track monthly cash collection efficiency while separating `open`
--           invoices from `void` invoices.
-- Result  : Chronological monthly collection performance.
-- Note    : Updated from original `invoice_status <> 'paid'` to explicitly
--           separate `open` invoices from `void` invoices and compute collection
--           rate over valid (`<> 'void'`) billings.
-- ------------------------------------------------------------
SELECT
    DATE_FORMAT(invoice_date, '%Y-%b') AS `Invoice Month`,
    SUM(CASE WHEN invoice_status = 'paid' THEN amount_paid ELSE 0 END) AS `Total Collected Revenue`,
    COUNT(DISTINCT CASE WHEN invoice_status = 'paid' THEN invoice_id END) AS `Paid Invoices`,
    COUNT(DISTINCT CASE WHEN invoice_status = 'open' THEN invoice_id END) AS `Open Invoices`,
    COUNT(DISTINCT CASE WHEN invoice_status = 'void' THEN invoice_id END) AS `Void Invoices`,
    ROUND(
        SUM(CASE WHEN invoice_status <> 'void' THEN amount_paid ELSE 0 END) * 100.0
        / NULLIF(SUM(CASE WHEN invoice_status <> 'void' THEN amount_due ELSE 0 END), 0),
        2
    ) AS `Collection Rate (%)`
FROM invoices
GROUP BY
    YEAR(invoice_date),
    MONTH(invoice_date),
    DATE_FORMAT(invoice_date, '%Y-%b')
ORDER BY
    YEAR(invoice_date),
    MONTH(invoice_date);


-- ------------------------------------------------------------
-- Query 21: Payment Collection Rate by Subscription Plan
-- Analyzes: Valid invoiced amount, collected amount, outstanding amount, and
--           collection rate by subscription plan (excluding void invoices).
-- Purpose : Evaluate whether collection efficiency varies across plan tiers.
-- Result  : Plan-level collection summary.
-- ------------------------------------------------------------
SELECT
    plan_name AS `Subscription Plan`,
    SUM(amount_due) AS `Total Valid Invoiced Revenue`,
    SUM(amount_paid) AS `Total Amount Paid`,
    SUM(amount_due) - SUM(amount_paid) AS `Outstanding Amount`,
    ROUND(SUM(amount_paid) * 100.0 / NULLIF(SUM(amount_due), 0), 2) AS `Collection Rate (%)`
FROM invoices
WHERE invoice_status <> 'void'
GROUP BY plan_name
ORDER BY `Outstanding Amount` DESC;


-- ------------------------------------------------------------
-- Query 22: Outstanding Revenue by Region
-- Analyzes: Open invoice volume, outstanding dollar balance, and share of
--           total outstanding revenue across regions.
-- Purpose : Identify regional concentration of uncollected open invoices.
-- Result  : Regional breakdown of open invoice balances (not classified as
--           overdue due to absence of payment due dates).
-- ------------------------------------------------------------
SELECT
    region AS `Region`,
    COUNT(DISTINCT invoice_id) AS `Number of Open Invoices`,
    SUM(amount_due) - SUM(amount_paid) AS `Total Outstanding Amount`,
    SUM(amount_due) AS `Total Amount Due`,
    ROUND(
        (SUM(amount_due) - SUM(amount_paid)) * 100.0
        / NULLIF(SUM(SUM(amount_due) - SUM(amount_paid)) OVER (), 0),
        2
    ) AS `Outstanding Share (%)`
FROM invoices
WHERE invoice_status = 'open'
GROUP BY region
ORDER BY `Outstanding Share (%)` DESC;


-- ------------------------------------------------------------
-- Query 23: Outstanding Revenue by Subscription Plan
-- Analyzes: Open invoice count, outstanding dollar amount, share of total
--           outstanding revenue, and affected subscriptions by plan.
-- Purpose : Prioritize collection follow-up by subscription tier.
-- Result  : Plan-level breakdown of open invoice balances.
-- ------------------------------------------------------------
SELECT
    plan_name AS `Subscription Plan`,
    COUNT(DISTINCT invoice_id) AS `Number of Open Invoices`,
    SUM(amount_due) - SUM(amount_paid) AS `Total Outstanding Amount`,
    ROUND(
        (SUM(amount_due) - SUM(amount_paid)) * 100.0
        / NULLIF(SUM(SUM(amount_due) - SUM(amount_paid)) OVER (), 0),
        2
    ) AS `Outstanding Revenue Contribution (%)`,
    COUNT(DISTINCT subscription_id) AS `Unique Subscriptions with Open Invoices`
FROM invoices
WHERE invoice_status = 'open'
GROUP BY plan_name
ORDER BY `Outstanding Revenue Contribution (%)` DESC;


-- ------------------------------------------------------------
-- Query 24: Segment-Level Billing Summary
-- Analyzes: Total, paid, open, and void invoice counts alongside outstanding
--           balances and valid collection rates by customer segment.
-- Purpose : Compare billing and collection performance across Enterprise,
--           Mid-Market, and SMB segments.
-- Result  : Segment-level billing and collection summary.
-- Note    : Renamed from "Monthly unpaid invoice trend" to match actual
--           segment-level grouping.
-- ------------------------------------------------------------
SELECT
    segment AS `Customer Segment`,
    COUNT(DISTINCT invoice_id) AS `Total Invoices`,
    COUNT(DISTINCT CASE WHEN invoice_status = 'paid' THEN invoice_id END) AS `Paid Invoices`,
    COUNT(DISTINCT CASE WHEN invoice_status = 'open' THEN invoice_id END) AS `Open Invoices`,
    COUNT(DISTINCT CASE WHEN invoice_status = 'void' THEN invoice_id END) AS `Void Invoices`,
    SUM(CASE WHEN invoice_status = 'open' THEN amount_due ELSE 0 END)
        - SUM(CASE WHEN invoice_status = 'open' THEN amount_paid ELSE 0 END) AS `Total Outstanding Amount from Open Invoices`,
    ROUND(
        SUM(CASE WHEN invoice_status <> 'void' THEN amount_paid ELSE 0 END) * 100.0
        / NULLIF(SUM(CASE WHEN invoice_status <> 'void' THEN amount_due ELSE 0 END), 0),
        2
    ) AS `Collection Rate (%)`
FROM invoices
GROUP BY segment
ORDER BY `Total Outstanding Amount from Open Invoices` DESC;
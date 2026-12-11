-- ============================================================
-- Project   : SaaS Customer Retention & Revenue Intelligence
-- Database  : MySQL 8.0.40
-- Table     : invoices
-- File      : 01_data_validation.sql
-- Purpose   : Data exploration, schema validation, null/duplicate checks,
--             and primary key preparation.
-- ============================================================

-- ------------------------------------------------------------
-- Query 1: Inspect Column Names and Data Types
-- Analyzes: Table schema metadata from INFORMATION_SCHEMA.
-- Purpose : Verify imported column names and initial data types
--           in the active database schema.
-- Result  : Lists every column in `invoices` and its MySQL data type.
-- ------------------------------------------------------------
SELECT
    column_name,
    data_type
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_schema = DATABASE()
  AND table_name = 'invoices';


-- ------------------------------------------------------------
-- Query 1A: Standardize Invoice Date Column to DATE
-- Analyzes: Schema DDL modification (run manually once during setup).
-- Purpose : Ensure `invoice_date` is stored as a proper DATE type
--           for accurate date arithmetic and cohort grouping.
-- Result  : Converts `invoice_date` to DATE.
-- ------------------------------------------------------------
-- CAUTION: Schema-modifying statement; execute once during initial setup.
ALTER TABLE invoices
MODIFY COLUMN invoice_date DATE;


-- ------------------------------------------------------------
-- Query 2: NULL Value Validation
-- Analyzes: Completeness across all 12 columns in `invoices`.
-- Purpose : Detect missing values before running financial or cohort queries.
-- Result  : Count of NULL records per column (0 NULLs confirmed).
-- ------------------------------------------------------------
SELECT
    SUM(CASE WHEN invoice_id IS NULL THEN 1 ELSE 0 END) AS null_invoice_id,
    SUM(CASE WHEN invoice_date IS NULL THEN 1 ELSE 0 END) AS null_invoice_date,
    SUM(CASE WHEN invoice_status IS NULL THEN 1 ELSE 0 END) AS null_invoice_status,
    SUM(CASE WHEN account_id IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN region IS NULL THEN 1 ELSE 0 END) AS null_region,
    SUM(CASE WHEN segment IS NULL THEN 1 ELSE 0 END) AS null_segment,
    SUM(CASE WHEN subscription_id IS NULL THEN 1 ELSE 0 END) AS null_subscription_id,
    SUM(CASE WHEN plan_name IS NULL THEN 1 ELSE 0 END) AS null_plan_name,
    SUM(CASE WHEN seats IS NULL THEN 1 ELSE 0 END) AS null_seats,
    SUM(CASE WHEN mrr IS NULL THEN 1 ELSE 0 END) AS null_mrr,
    SUM(CASE WHEN amount_due IS NULL THEN 1 ELSE 0 END) AS null_amount_due,
    SUM(CASE WHEN amount_paid IS NULL THEN 1 ELSE 0 END) AS null_amount_paid
FROM invoices;


-- ------------------------------------------------------------
-- Query 3: Duplicate Invoice ID Validation
-- Analyzes: Uniqueness of `invoice_id`.
-- Purpose : Verify whether `invoice_id` serves as a valid invoice-level grain.
-- Result  : Returns any duplicate `invoice_id` values (0 duplicates found).
-- ------------------------------------------------------------
SELECT
    invoice_id,
    COUNT(*) AS duplicate_count
FROM invoices
GROUP BY invoice_id
HAVING COUNT(*) > 1;


-- ------------------------------------------------------------
-- Query 3A: Repeated Account ID Validation
-- Analyzes: Multi-record presence of `account_id`.
-- Purpose : Confirm relational grain—accounts repeat across billing cycles
--           while `invoice_id` remains unique.
-- Result  : Accounts appearing more than once across invoice records.
-- ------------------------------------------------------------
SELECT
    account_id,
    COUNT(*) AS invoice_records
FROM invoices
GROUP BY account_id
HAVING COUNT(*) > 1;


-- ------------------------------------------------------------
-- Query 3B: Primary Key Preparation & Enforcement
-- Analyzes: Schema DDL modification (run manually once during setup).
-- Purpose : Convert `invoice_id` from text/BLOB import type to VARCHAR(100)
--           and enforce primary key integrity.
-- Result  : Sets `invoice_id` as NOT NULL PRIMARY KEY.
-- ------------------------------------------------------------
-- CAUTION: Schema-modifying statements; execute once during initial setup.
ALTER TABLE invoices
MODIFY COLUMN invoice_id VARCHAR(100) NOT NULL;

ALTER TABLE invoices
ADD PRIMARY KEY (invoice_id);
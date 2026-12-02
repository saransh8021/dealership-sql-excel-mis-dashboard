-- Audits and cleans extra spaces, name case, locality case and missing financier names. Run after 02. Expected: 25 dirty customer records before, 0 after.
USE agency_operations_db;
SET SQL_SAFE_UPDATES = 0;

-- 1. AUDIT: Check dirty whitespace, casing anomalies & missing values before cleaning
SELECT COUNT(*) AS dirty_customer_records
FROM customers
WHERE full_name != TRIM(full_name)
   OR locality != TRIM(locality)
   OR phone IS NULL
   OR full_name = BINARY UPPER(full_name)
   OR full_name = BINARY LOWER(full_name);

SELECT invoice_no, payment_mode, financier_name, on_road_price, payout_status
FROM sales_invoices
WHERE (payment_mode = 'Finance' AND financier_name IS NULL)
   OR financier_name != TRIM(financier_name);

-- 2. CLEAN WHITESPACE: Trim leading & trailing spaces
UPDATE customers
SET full_name = TRIM(full_name),
    locality = TRIM(locality),
    phone = NULLIF(TRIM(phone), '');

UPDATE sales_invoices
SET financier_name = TRIM(financier_name)
WHERE financier_name IS NOT NULL;

-- 3. STANDARDIZE CASING: Proper Case for both 2-word and 3-word names (e.g., MANOJ KUMAR GUPTA)
UPDATE customers
SET full_name = CASE
    WHEN LENGTH(full_name) - LENGTH(REPLACE(full_name, ' ', '')) = 2 THEN CONCAT(
        UPPER(LEFT(SUBSTRING_INDEX(full_name, ' ', 1), 1)),
        LOWER(SUBSTRING(SUBSTRING_INDEX(full_name, ' ', 1), 2)),
        ' ',
        UPPER(LEFT(SUBSTRING_INDEX(SUBSTRING_INDEX(full_name, ' ', 2), ' ', -1), 1)),
        LOWER(SUBSTRING(SUBSTRING_INDEX(SUBSTRING_INDEX(full_name, ' ', 2), ' ', -1), 2)),
        ' ',
        UPPER(LEFT(SUBSTRING_INDEX(full_name, ' ', -1), 1)),
        LOWER(SUBSTRING(SUBSTRING_INDEX(full_name, ' ', -1), 2))
    )
    ELSE CONCAT(
        UPPER(LEFT(SUBSTRING_INDEX(full_name, ' ', 1), 1)),
        LOWER(SUBSTRING(SUBSTRING_INDEX(full_name, ' ', 1), 2)),
        ' ',
        UPPER(LEFT(SUBSTRING_INDEX(full_name, ' ', -1), 1)),
        LOWER(SUBSTRING(SUBSTRING_INDEX(full_name, ' ', -1), 2))
    )
END
WHERE full_name = BINARY UPPER(full_name)
   OR full_name = BINARY LOWER(full_name);

UPDATE customers
SET locality = CASE LOWER(locality)
    WHEN 'gomti nagar' THEN 'Gomti Nagar'
    WHEN 'alambagh' THEN 'Alambagh'
    WHEN 'chinhat' THEN 'Chinhat'
    WHEN 'indira nagar' THEN 'Indira Nagar'
    WHEN 'aliganj' THEN 'Aliganj'
    WHEN 'mahanagar' THEN 'Mahanagar'
    WHEN 'telibagh' THEN 'Telibagh'
    WHEN 'jankipuram' THEN 'Jankipuram'
    WHEN 'hazratganj' THEN 'Hazratganj'
    WHEN 'bkt' THEN 'BKT'
    ELSE locality
END;

-- 4. HANDLE MISSING FINANCIERS (Keep phone as true NULL in DB; format via COALESCE in reports)
UPDATE sales_invoices
SET financier_name = 'Unassigned - Verify'
WHERE payment_mode = 'Finance'
  AND financier_name IS NULL;

SET SQL_SAFE_UPDATES = 1;

-- 5. FINAL VERIFICATION: Confirm 0 whitespace or casing issues remain
SELECT COUNT(*) AS remaining_formatting_issues
FROM customers
WHERE full_name != TRIM(full_name)
   OR locality != TRIM(locality)
   OR full_name = BINARY UPPER(full_name)
   OR full_name = BINARY LOWER(full_name);
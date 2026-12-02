-- 11 analysis queries: sales and finance, workshop, stock and spare parts. Run the whole file in one go. The snapshot date is set in one variable at the top.
USE agency_operations_db;

-- Snapshot date: dataset "as-of" audit date (static dataset, not CURDATE()).
-- Update only this variable if evaluating a different cutoff date.
SET @snapshot_date = '2026-11-30';

-- MODULE 1: SHOWROOM SALES & FINANCE PAYOUT RECONCILIATION

-- Q1. Monthly Retail Volume, Revenue (in Lakhs) & Month-over-Month (MoM) Growth
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(sale_date, '%Y-%m') AS sale_month,
        COUNT(invoice_no) AS units_sold,
        ROUND(SUM(on_road_price) / 100000, 2) AS revenue_lakhs
    FROM sales_invoices
    GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
)
SELECT
    sale_month,
    units_sold,
    revenue_lakhs,
    LAG(revenue_lakhs) OVER (ORDER BY sale_month) AS prev_month_lakhs,
    ROUND(
        (revenue_lakhs - LAG(revenue_lakhs) OVER (ORDER BY sale_month)) * 100.0
        / NULLIF(LAG(revenue_lakhs) OVER (ORDER BY sale_month), 0),
        1
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY sale_month;

-- Q2. Model-Wise Sales & Gross Vehicle Margin Contribution
SELECT
    v.model_name,
    COUNT(s.invoice_no) AS units_sold,
    ROUND(SUM(s.on_road_price) / 100000, 2) AS total_revenue_lakhs,
    ROUND(SUM(v.ex_showroom_price - v.dealer_cost) / 100000, 2) AS gross_margin_lakhs,
    ROUND(AVG(DATEDIFF(s.sale_date, v.arrival_date)), 1) AS avg_days_to_sell
FROM sales_invoices s
JOIN vehicles_stock v ON s.chassis_no = v.chassis_no
GROUP BY v.model_name
ORDER BY total_revenue_lakhs DESC;

-- Q3. Finance vs. Cash Split & Pending Financier Payout Audit
SELECT
    COALESCE(financier_name, 'Cash (Direct)') AS payment_channel,
    COUNT(invoice_no) AS total_deals,
    ROUND(SUM(on_road_price), 0) AS total_billed_inr,
    ROUND(SUM(CASE WHEN payout_status = 'Received' THEN on_road_price ELSE 0 END), 0) AS amount_received_inr,
    ROUND(SUM(CASE WHEN payout_status = 'Pending' THEN on_road_price ELSE 0 END), 0) AS pending_payout_inr
FROM sales_invoices
GROUP BY COALESCE(financier_name, 'Cash (Direct)')
ORDER BY pending_payout_inr DESC, total_billed_inr DESC;

-- Q4. Sales Executive Performance & Finance Penetration Leaderboard
SELECT
    sales_exec,
    COUNT(invoice_no) AS units_sold,
    ROUND(SUM(on_road_price) / 100000, 2) AS revenue_lakhs,
    ROUND(AVG(on_road_price), 0) AS avg_ticket_size,
    ROUND(SUM(CASE WHEN payment_mode = 'Finance' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS finance_penetration_pct,
    DENSE_RANK() OVER (ORDER BY COUNT(invoice_no) DESC, SUM(on_road_price) DESC) AS performance_rank
FROM sales_invoices
GROUP BY sales_exec
ORDER BY performance_rank ASC;

-- MODULE 2: WORKSHOP SERVICE TAT, SLA BREACH & RETENTION

-- Q5. Workshop Revenue Mix & Average Turnaround Time (TAT) by Service Type
SELECT
    service_type,
    COUNT(job_card_no) AS total_jobs,
    ROUND(SUM(labour_charges), 0) AS labour_revenue,
    ROUND(SUM(parts_charges), 0) AS parts_revenue,
    ROUND(SUM(labour_charges + parts_charges), 0) AS total_service_revenue,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, check_in_time, delivery_time) / 60.0), 1) AS avg_tat_hours
FROM service_job_cards
WHERE jc_status = 'Delivered'
GROUP BY service_type
ORDER BY total_service_revenue DESC;

-- Q6. Mechanic Productivity & SLA Breach (>24 Hrs / >1440 Mins) Scorecard
SELECT
    mechanic_name,
    COUNT(job_card_no) AS delivered_jobs,
    ROUND(SUM(labour_charges + parts_charges), 0) AS revenue_generated,
    SUM(CASE WHEN TIMESTAMPDIFF(MINUTE, check_in_time, delivery_time) <= 480 THEN 1 ELSE 0 END) AS same_day_deliveries,
    SUM(CASE WHEN TIMESTAMPDIFF(MINUTE, check_in_time, delivery_time) > 1440 THEN 1 ELSE 0 END) AS sla_breach_over_24h,
    ROUND(
        SUM(CASE WHEN TIMESTAMPDIFF(MINUTE, check_in_time, delivery_time) > 1440 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        1
    ) AS breach_rate_pct
FROM service_job_cards
WHERE jc_status = 'Delivered'
GROUP BY mechanic_name
ORDER BY revenue_generated DESC;

-- Q7. Active Workshop Bottlenecks (Parts Hold & In-Progress Job Cards)
SELECT
    j.job_card_no,
    v.model_name,
    c.full_name AS customer_name,
    COALESCE(c.phone, 'Not Provided') AS contact_phone,
    j.service_type,
    j.mechanic_name,
    j.jc_status,
    j.check_in_time,
    DATEDIFF(@snapshot_date, DATE(j.check_in_time)) AS days_pending
FROM service_job_cards j
JOIN vehicles_stock v ON j.chassis_no = v.chassis_no
JOIN customers c ON j.customer_id = c.customer_id
WHERE j.jc_status != 'Delivered'
ORDER BY days_pending DESC;

-- Q8. Workshop Customer Retention (Repeat Service Visits & Lifetime Spend)
WITH customer_visits AS (
    SELECT
        c.customer_id,
        c.full_name,
        c.locality,
        v.model_name,
        COUNT(j.job_card_no) AS visit_count,
        ROUND(SUM(j.labour_charges + j.parts_charges), 0) AS total_service_spend
    FROM service_job_cards j
    JOIN customers c ON j.customer_id = c.customer_id
    JOIN vehicles_stock v ON j.chassis_no = v.chassis_no
    GROUP BY c.customer_id, c.full_name, c.locality, v.model_name
)
SELECT
    customer_id,
    full_name,
    locality,
    model_name,
    visit_count,
    total_service_spend
FROM customer_visits
WHERE visit_count >= 3
ORDER BY visit_count DESC, total_service_spend DESC
LIMIT 15;

-- MODULE 3: VEHICLE INVENTORY AGING & SPARE PARTS DEAD STOCK AUDIT

-- Q9. Showroom Unsold Vehicle Aging & Blocked Working Capital
SELECT
    model_name,
    variant_color,
    chassis_no,
    arrival_date,
    DATEDIFF(@snapshot_date, arrival_date) AS days_in_stock,
    CASE
        WHEN DATEDIFF(@snapshot_date, arrival_date) > 90 THEN 'Critical (>90 Days)'
        WHEN DATEDIFF(@snapshot_date, arrival_date) BETWEEN 45 AND 90 THEN 'Slow Moving (45-90 Days)'
        ELSE 'Fresh Stock (<45 Days)'
    END AS aging_bucket,
    dealer_cost AS blocked_capital_inr
FROM vehicles_stock
WHERE stock_status = 'In Stock'
ORDER BY days_in_stock DESC;

-- Q10. Spare Parts Stockout & Reorder Alert (Restock up to 2x Reorder Buffer)
SELECT
    part_code,
    part_name,
    category,
    stock_qty,
    reorder_level,
    (reorder_level * 2) AS target_buffer_qty,
    ((reorder_level * 2) - stock_qty) AS units_to_order,
    ROUND(((reorder_level * 2) - stock_qty) * unit_cost, 0) AS est_restock_cost_inr
FROM spare_parts_ledger
WHERE stock_qty <= reorder_level
ORDER BY stock_qty ASC, est_restock_cost_inr DESC;

-- Q11. Spare Parts Dead Stock Audit (No Movement >120 Days or Never Issued)
SELECT
    part_code,
    part_name,
    category,
    stock_qty,
    unit_cost,
    ROUND(stock_qty * unit_cost, 0) AS dead_stock_value_inr,
    COALESCE(CAST(last_issued_date AS CHAR), 'Never Issued') AS last_movement,
    CASE
        WHEN last_issued_date IS NULL THEN NULL
        ELSE DATEDIFF(@snapshot_date, last_issued_date)
    END AS days_since_last_issue
FROM spare_parts_ledger
WHERE last_issued_date IS NULL
   OR DATEDIFF(@snapshot_date, last_issued_date) > 120
ORDER BY dead_stock_value_inr DESC;
-- Loads synthetic (dummy) data: 120 customers, 160 vehicles, 135 sales, 230 service jobs, 40 parts. Some rows are dirty on purpose for the cleaning step. Warning: empties the tables first (TRUNCATE). Last query shows row counts and sanity checks (expected 0, 0, 0, 0, 4, 5).
USE agency_operations_db;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE service_job_cards;
TRUNCATE TABLE sales_invoices;
TRUNCATE TABLE spare_parts_ledger;
TRUNCATE TABLE vehicles_stock;
TRUNCATE TABLE customers;
SET FOREIGN_KEY_CHECKS = 1;

SET SESSION cte_max_recursion_depth = 1000;

-- PART 1: BASE MASTER RECORDS (Includes intentional dirty rows for 03_data_cleaning)

-- 1. Customers (18 Base Rows)
INSERT INTO customers (customer_id, full_name, phone, locality, created_date) VALUES
('CUST-1001', '  Rajesh Kumar ', '9839102401', 'Gomti Nagar', '2026-05-02'),
('CUST-1002', 'SUNITA DEVI', '9839102402', 'alambagh', '2026-05-04'),
('CUST-1003', 'Anjali Gupta', '9839102403', 'chinhat', '2026-05-06'),
('CUST-1004', 'Saurabh Dubey', NULL, 'Indira Nagar', '2026-05-08'),
('CUST-1005', 'Meera Verma', '9839102405', 'Aliganj', '2026-05-10'),
('CUST-1006', 'VIKAS TIWARI', '9839102406', 'Mahanagar', '2026-05-12'),
('CUST-1007', '  Pankaj Tiwari', '9839102407', 'Alambagh', '2026-05-14'),
('CUST-1008', 'Kiran Gupta', '9839102408', 'Telibagh', '2026-05-15'),
('CUST-1009', 'Prashant Dubey', '9839102409', 'Jankipuram', '2026-05-17'),
('CUST-1010', 'Swati Verma', NULL, 'Hazratganj', '2026-05-18'),
('CUST-1011', 'Priya Singh', '9839102411', 'Alambagh', '2026-05-20'),
('CUST-1012', 'MANOJ KUMAR GUPTA', '9839102412', 'bkt', '2026-05-21'),
('CUST-1013', 'Nidhi Gupta', '9839102413', 'Gomti Nagar', '2026-05-23'),
('CUST-1014', 'Alok Dubey', '9839102414', 'Alambagh', '2026-05-24'),
('CUST-1015', 'Rashmi Verma', '9839102415', 'Chinhat', '2026-05-26'),
('CUST-1016', 'Sumit Tiwari', '9839102416', 'Indira Nagar', '2026-05-27'),
('CUST-1017', 'Divya Gupta', '9839102417', 'Aliganj', '2026-05-28'),
('CUST-1018', 'Mohd. Asif Khan', '9839102418', 'Chinhat', '2026-05-29');

-- 2. Vehicles Stock (22 Base Rows: 15 Sold, 7 In Stock)
INSERT INTO vehicles_stock (chassis_no, model_name, variant_color, dealer_cost, ex_showroom_price, arrival_date, stock_status) VALUES
('MD626AG48R1A00101', 'Jupiter 125', 'Pearl White', 79800.00, 86405.00, '2026-05-10', 'Sold'),
('MD626AG48R1A00102', 'Raider 125', 'Fiery Yellow', 88400.00, 95910.00, '2026-05-12', 'Sold'),
('MD626AG48R1A00103', 'Apache RTR 160 4V', 'Racing Red', 114200.00, 124870.00, '2026-05-15', 'Sold'),
('MD626AG48R1A00104', 'XL100 Heavy Duty', 'Knight Black', 53100.00, 57950.00, '2026-05-18', 'Sold'),
('MD626AG48R1A00105', 'Ntorq 125 Race XP', 'Racing Red', 89200.00, 96850.00, '2026-05-20', 'Sold'),
('MD626AG48R1A00106', 'iQube Electric 3.4kWh', 'Titanium Grey', 129500.00, 138400.00, '2026-05-22', 'Sold'),
('MD626AG48R1A00107', 'Ronin 225', 'Magma Red', 136900.00, 147850.00, '2026-05-25', 'Sold'),
('MD626AG48R1A00108', 'Jupiter 125', 'Titanium Grey', 79800.00, 86405.00, '2026-06-01', 'Sold'),
('MD626AG48R1A00109', 'Raider 125', 'Knight Black', 88400.00, 95910.00, '2026-06-04', 'Sold'),
('MD626AG48R1A00110', 'Apache RTR 160 4V', 'Knight Black', 114200.00, 124870.00, '2026-06-08', 'Sold'),
('MD626AG48R1A00111', 'XL100 Heavy Duty', 'Starlight Blue', 53100.00, 57950.00, '2026-06-11', 'Sold'),
('MD626AG48R1A00112', 'Jupiter 110', 'Pristine White', 71500.00, 77390.00, '2026-06-14', 'Sold'),
('MD626AG48R1A00113', 'Ntorq 125 Race XP', 'Knight Black', 89200.00, 96850.00, '2026-06-18', 'Sold'),
('MD626AG48R1A00114', 'Apache RTR 200 4V', 'Gloss Black', 136900.00, 147850.00, '2026-06-21', 'Sold'),
('MD626AG48R1A00115', 'Raider 125', 'Racing Red', 88400.00, 95910.00, '2026-06-25', 'Sold'),
('MD626AG48R1A00116', 'Ronin 225', 'Magma Red', 136900.00, 147850.00, '2026-07-12', 'In Stock'),
('MD626AG48R1A00117', 'iQube Electric 3.4kWh', 'Titanium Grey', 129500.00, 138400.00, '2026-08-16', 'In Stock'),
('MD626AG48R1A00118', 'Apache RTR 200 4V', 'Gloss Black', 136900.00, 147850.00, '2026-09-21', 'In Stock'),
('MD626AG48R1A00119', 'Jupiter 125', 'Pristine White', 79800.00, 86405.00, '2026-10-19', 'In Stock'),
('MD626AG48R1A00120', 'Raider 125', 'Fiery Yellow', 88400.00, 95910.00, '2026-11-02', 'In Stock'),
('MD626AG48R1A00121', 'Jupiter 110', 'Starlight Blue', 71500.00, 77390.00, '2026-11-10', 'In Stock'),
('MD626AG48R1A00122', 'Apache RTR 160 4V', 'Pearl White', 114200.00, 124870.00, '2026-11-14', 'In Stock');

-- 3. Sales Invoices (15 Base Rows)
INSERT INTO sales_invoices (invoice_no, chassis_no, customer_id, sales_exec, sale_date, payment_mode, financier_name, on_road_price, payout_status) VALUES
('INV-26-0101', 'MD626AG48R1A00101', 'CUST-1001', 'Amitabh Shukla', '2026-06-02', 'Finance', '  TVS Credit ', 99820.00, 'Received'),
('INV-26-0102', 'MD626AG48R1A00102', 'CUST-1002', 'Neha Dubey', '2026-06-06', 'Finance', 'IDFC First Bank', 110910.00, 'Received'),
('INV-26-0103', 'MD626AG48R1A00103', 'CUST-1003', 'Rohit Kashyap', '2026-06-11', 'Finance', 'HDFC Bank', 144680.00, 'Received'),
('INV-26-0104', 'MD626AG48R1A00104', 'CUST-1004', 'Priyanka Tiwari', '2026-06-15', 'Cash', NULL, 67460.00, 'Received'),
('INV-26-0105', 'MD626AG48R1A00105', 'CUST-1005', 'Amitabh Shukla', '2026-06-20', 'Finance', 'Bajaj Auto Finance', 111850.00, 'Received'),
('INV-26-0106', 'MD626AG48R1A00106', 'CUST-1006', 'Neha Dubey', '2026-06-26', 'Finance', 'TVS Credit', 159800.00, 'Received'),
('INV-26-0107', 'MD626AG48R1A00107', 'CUST-1007', 'Rohit Kashyap', '2026-07-04', 'Finance', 'IDFC First Bank', 170900.00, 'Received'),
('INV-26-0108', 'MD626AG48R1A00108', 'CUST-1008', 'Priyanka Tiwari', '2026-07-10', 'Cash', NULL, 99820.00, 'Received'),
('INV-26-0109', 'MD626AG48R1A00109', 'CUST-1009', 'Amitabh Shukla', '2026-07-18', 'Finance', 'HDFC Bank', 110910.00, 'Received'),
('INV-26-0110', 'MD626AG48R1A00110', 'CUST-1010', 'Neha Dubey', '2026-07-25', 'Finance', 'TVS Credit', 144680.00, 'Received'),
('INV-26-0111', 'MD626AG48R1A00111', 'CUST-1011', 'Rohit Kashyap', '2026-08-03', 'Cash', NULL, 67460.00, 'Received'),
('INV-26-0112', 'MD626AG48R1A00112', 'CUST-1012', 'Priyanka Tiwari', '2026-08-12', 'Finance', 'IDFC First Bank', 89570.00, 'Received'),
('INV-26-0113', 'MD626AG48R1A00113', 'CUST-1013', 'Amitabh Shukla', '2026-08-21', 'Finance', 'TVS Credit', 111850.00, 'Received'),
('INV-26-0114', 'MD626AG48R1A00114', 'CUST-1014', 'Neha Dubey', '2026-09-05', 'Finance', 'Bajaj Auto Finance', 170900.00, 'Received'),
('INV-26-0115', 'MD626AG48R1A00115', 'CUST-1015', 'Rohit Kashyap', '2026-09-18', 'Finance', 'HDFC Bank', 110910.00, 'Received');

-- 4. Service Job Cards (14 Base Rows)
INSERT INTO service_job_cards (job_card_no, chassis_no, customer_id, service_type, mechanic_name, check_in_time, delivery_time, labour_charges, parts_charges, jc_status) VALUES
('JC-26-0401', 'MD626AG48R1A00101', 'CUST-1001', 'Free Service', 'Rakesh Verma', '2026-06-28 09:30:00', '2026-06-28 13:15:00', 0.00, 540.00, 'Delivered'),
('JC-26-0402', 'MD626AG48R1A00102', 'CUST-1002', 'Free Service', 'Suresh Yadav', '2026-07-02 10:00:00', '2026-07-02 14:20:00', 0.00, 580.00, 'Delivered'),
('JC-26-0403', 'MD626AG48R1A00103', 'CUST-1003', 'Free Service', 'Imran Khan', '2026-07-09 10:15:00', '2026-07-09 15:00:00', 0.00, 680.00, 'Delivered'),
('JC-26-0404', 'MD626AG48R1A00104', 'CUST-1004', 'Free Service', 'Deepak Nishad', '2026-07-14 09:45:00', '2026-07-14 12:30:00', 0.00, 420.00, 'Delivered'),
('JC-26-0405', 'MD626AG48R1A00105', 'CUST-1005', 'Free Service', 'Manoj Pal', '2026-07-19 11:00:00', '2026-07-19 15:30:00', 0.00, 560.00, 'Delivered'),
('JC-26-0406', 'MD626AG48R1A00101', 'CUST-1001', 'Paid Service', 'Rakesh Verma', '2026-08-16 09:30:00', '2026-08-16 15:45:00', 500.00, 1480.00, 'Delivered'),
('JC-26-0407', 'MD626AG48R1A00102', 'CUST-1002', 'Paid Service', 'Suresh Yadav', '2026-08-22 10:00:00', '2026-08-22 16:10:00', 550.00, 1620.00, 'Delivered'),
('JC-26-0408', 'MD626AG48R1A00103', 'CUST-1003', 'Accidental', 'Imran Khan', '2026-08-29 10:30:00', '2026-08-31 14:30:00', 1850.00, 4650.00, 'Delivered'),
('JC-26-0409', 'MD626AG48R1A00106', 'CUST-1006', 'Free Service', 'Deepak Nishad', '2026-07-24 10:00:00', '2026-07-24 13:45:00', 0.00, 350.00, 'Delivered'),
('JC-26-0410', 'MD626AG48R1A00107', 'CUST-1007', 'Paid Service', 'Manoj Pal', '2026-09-12 09:40:00', '2026-09-12 16:20:00', 600.00, 1950.00, 'Delivered'),
('JC-26-0411', 'MD626AG48R1A00108', 'CUST-1008', 'Free Service', 'Rakesh Verma', '2026-07-28 11:10:00', '2026-07-28 15:00:00', 0.00, 540.00, 'Delivered'),
('JC-26-0412', 'MD626AG48R1A00109', 'CUST-1009', 'Accidental', 'Suresh Yadav', '2026-09-25 11:00:00', '2026-09-27 12:00:00', 1650.00, 3890.00, 'Delivered'),
('JC-26-0413', 'MD626AG48R1A00110', 'CUST-1010', 'Paid Service', 'Imran Khan', '2026-10-14 09:30:00', '2026-10-14 15:15:00', 550.00, 1740.00, 'Delivered'),
('JC-26-0414', 'MD626AG48R1A00111', 'CUST-1011', 'Paid Service', 'Deepak Nishad', '2026-10-28 10:20:00', '2026-10-28 15:40:00', 450.00, 1120.00, 'Delivered');

-- 5. Spare Parts Ledger (25 Base Rows)
INSERT INTO spare_parts_ledger (part_code, part_name, category, unit_cost, mrp, stock_qty, reorder_level, last_issued_date) VALUES
('PRT-101', 'Tru4 Synthetic 10W30 Engine Oil (1L)', 'Lubricants', 340.00, 465.00, 84, 30, '2026-11-28'),
('PRT-102', 'Front Disc Brake Pad Set - Apache/Raider', 'Brakes', 280.00, 410.00, 6, 15, '2026-11-27'),
('PRT-103', 'Air Filter Element - Jupiter 125', 'Filters', 145.00, 220.00, 32, 12, '2026-11-25'),
('PRT-104', 'Drive Chain & Sprocket Kit - Apache 160', 'Transmission', 960.00, 1340.00, 4, 10, '2026-11-26'),
('PRT-105', 'LED Headlamp Assembly - Ntorq 125', 'Electricals', 2450.00, 3290.00, 2, 5, '2026-11-20'),
('PRT-106', 'Drive Chain & Sprocket Kit - Raider 125', 'Transmission', 890.00, 1240.00, 11, 6, '2026-11-19'),
('PRT-107', 'Front Fork Oil Seal Pair - Universal', 'Suspension', 135.00, 210.00, 28, 10, '2026-11-24'),
('PRT-108', 'Throttle Cable Assembly - Jupiter', 'Transmission', 120.00, 185.00, 5, 12, '2026-11-26'),
('PRT-109', 'Rear Shock Absorber - Ronin 225', 'Suspension', 3100.00, 4150.00, 5, 2, '2026-06-08'),
('PRT-110', 'Speedometer Console - Apache 200', 'Electricals', 3850.00, 5120.00, 4, 2, '2026-06-19'),
('PRT-111', 'Fuel Tank Assembly - XL100 HD', 'Body Parts', 2650.00, 3490.00, 6, 2, '2026-06-14'),
('PRT-112', 'Side Mirror Set - Jupiter', 'Body Parts', 210.00, 315.00, 25, 10, '2026-11-22'),
('PRT-113', 'Battery 12V 5Ah MF - Exide', 'Electricals', 1020.00, 1380.00, 7, 10, '2026-11-24'),
('PRT-114', 'Crankshaft Assembly - Sport 110', 'Engine', 3400.00, 4480.00, 3, 1, NULL),
('PRT-115', 'Throttle Body Sensor - iQube', 'EV Parts', 2900.00, 3850.00, 4, 2, '2026-07-02'),
('PRT-116', 'Semi-Synthetic 10W30 Engine Oil (900ml)', 'Lubricants', 265.00, 360.00, 95, 35, '2026-11-28'),
('PRT-117', 'Rear Brake Shoe - XL100 / Sport', 'Brakes', 165.00, 245.00, 30, 12, '2026-11-27'),
('PRT-118', 'Clutch Plate Set - Apache RTR 160', 'Transmission', 540.00, 760.00, 3, 8, '2026-11-23'),
('PRT-119', 'Front Disc Rotor Plate - Apache 160', 'Brakes', 920.00, 1280.00, 6, 4, '2026-11-18'),
('PRT-120', 'Stator Coil Assembly - Raider 125', 'Electricals', 1180.00, 1620.00, 2, 4, '2026-11-15'),
('PRT-121', 'Engine Oil Filter - Apache/Ronin', 'Filters', 85.00, 135.00, 42, 15, '2026-11-28'),
('PRT-122', 'Front Mudguard Painted - Jupiter 125', 'Body Parts', 680.00, 950.00, 8, 4, '2026-11-12'),
('PRT-123', 'Drive Belt V-Type - Jupiter 125', 'Transmission', 490.00, 680.00, 16, 8, '2026-11-25'),
('PRT-124', 'Roller Weight Set - Ntorq 125', 'Transmission', 240.00, 345.00, 19, 8, '2026-11-21'),
('PRT-125', 'Starter Motor Assembly - Jupiter/Ntorq', 'Electricals', 1380.00, 1890.00, 3, 4, '2026-11-17');

-- PART 2: SCALE DATASET TO 685 ROWS (120 Customers, 160 Vehicles, 135 Sales, 230 Jobs, 40 Parts)

-- 1. Scale Customers (+102 rows -> Total 120, using 11x10 = 110 unique name combinations)
INSERT INTO customers (customer_id, full_name, phone, locality, created_date)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 102
),
name_gen AS (
    SELECT
        n,
        CONCAT(
            ELT(1 + (n % 11), 'Ramesh', 'Suresh', 'Pooja', 'Ankit', 'Neha', 'Vikas', 'Kavita', 'Deepak', 'Manish', 'Shweta', 'Gaurav'),
            ' ',
            ELT(1 + (n % 10), 'Verma', 'Sharma', 'Tiwari', 'Yadav', 'Gupta', 'Singh', 'Pandey', 'Mishra', 'Srivastava', 'Shukla')
        ) AS raw_name
    FROM seq
)
SELECT
    CONCAT('CUST-', 1018 + n),
    CASE
        WHEN n % 17 = 0 THEN UPPER(raw_name)
        WHEN n % 13 = 0 THEN CONCAT('  ', raw_name, ' ')
        ELSE raw_name
    END,
    CASE WHEN n % 19 = 0 THEN NULL ELSE CONCAT('98', LPAD(39000000 + (n * 7919), 8, '0')) END,
    CASE
        WHEN n % 15 = 0 THEN LOWER(ELT(1 + (n % 10), 'Gomti Nagar', 'Alambagh', 'Chinhat', 'Indira Nagar', 'Aliganj', 'Mahanagar', 'Telibagh', 'Jankipuram', 'Hazratganj', 'BKT'))
        ELSE ELT(1 + (n % 10), 'Gomti Nagar', 'Alambagh', 'Chinhat', 'Indira Nagar', 'Aliganj', 'Mahanagar', 'Telibagh', 'Jankipuram', 'Hazratganj', 'BKT')
    END,
    DATE_ADD('2026-05-01', INTERVAL (n % 29) DAY)
FROM name_gen;

-- 2. Scale Vehicles Stock (+138 rows -> Total 160: 135 Sold, 25 In Stock)
INSERT INTO vehicles_stock (chassis_no, model_name, variant_color, dealer_cost, ex_showroom_price, arrival_date, stock_status)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 138
),
veh_base AS (
    SELECT
        n,
        1 + ((n * 3) % 10) AS model_slot,
        CASE
            WHEN n <= 8 THEN DATE_ADD('2026-06-03', INTERVAL (n * 3) DAY)
            WHEN n BETWEEN 9 AND 21 THEN DATE_ADD('2026-07-02', INTERVAL ((n - 9) * 2) DAY)
            WHEN n BETWEEN 22 AND 36 THEN DATE_ADD('2026-08-02', INTERVAL ((n - 22) * 2) DAY)
            WHEN n BETWEEN 37 AND 55 THEN DATE_ADD('2026-09-01', INTERVAL ((n - 37) % 29) DAY)
            WHEN n BETWEEN 56 AND 90 THEN DATE_ADD('2026-10-01', INTERVAL ((n - 56) % 30) DAY)
            WHEN n BETWEEN 91 AND 120 THEN DATE_ADD('2026-11-01', INTERVAL ((n - 91) % 28) DAY)
            ELSE NULL
        END AS planned_sale_date
    FROM seq
)
SELECT
    CONCAT('MD626AG48R1A', LPAD(122 + n, 5, '0')),
    ELT(model_slot, 'Jupiter 125', 'Raider 125', 'XL100 Heavy Duty', 'Apache RTR 160 4V', 'Jupiter 125', 'Ntorq 125 Race XP', 'Raider 125', 'Jupiter 110', 'iQube Electric 3.4kWh', 'Ronin 225'),
    ELT(1 + (n % 5), 'Racing Red', 'Knight Black', 'Pearl White', 'Titanium Grey', 'Fiery Yellow'),
    ELT(model_slot, 79800.00, 88400.00, 53100.00, 114200.00, 79800.00, 89200.00, 88400.00, 71500.00, 129500.00, 136900.00),
    ELT(model_slot, 86405.00, 95910.00, 57950.00, 124870.00, 86405.00, 96850.00, 95910.00, 77390.00, 138400.00, 147850.00),
    CASE
        WHEN n <= 120 THEN DATE_SUB(planned_sale_date, INTERVAL (10 + (n % 24)) DAY)
        ELSE DATE_ADD('2026-07-15', INTERVAL ((n - 120) * 7) DAY)
    END,
    CASE WHEN n <= 120 THEN 'Sold' ELSE 'In Stock' END
FROM veh_base;

-- 3. Scale Sales Invoices (+120 rows -> Total 135; monthly curve: 14, 17, 18, 21, 35, 30)
INSERT INTO sales_invoices (invoice_no, chassis_no, customer_id, sales_exec, sale_date, payment_mode, financier_name, on_road_price, payout_status)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 120
)
SELECT
    CONCAT('INV-26-', LPAD(115 + n, 4, '0')),
    v.chassis_no,
    CONCAT('CUST-', LPAD(1001 + ((n * 7) % 120), 4, '0')),
    ELT(1 + (n % 4), 'Amitabh Shukla', 'Neha Dubey', 'Rohit Kashyap', 'Priyanka Tiwari'),
    CASE
        WHEN n <= 8 THEN DATE_ADD('2026-06-03', INTERVAL (n * 3) DAY)
        WHEN n BETWEEN 9 AND 21 THEN DATE_ADD('2026-07-02', INTERVAL ((n - 9) * 2) DAY)
        WHEN n BETWEEN 22 AND 36 THEN DATE_ADD('2026-08-02', INTERVAL ((n - 22) * 2) DAY)
        WHEN n BETWEEN 37 AND 55 THEN DATE_ADD('2026-09-01', INTERVAL ((n - 37) % 29) DAY)
        WHEN n BETWEEN 56 AND 90 THEN DATE_ADD('2026-10-01', INTERVAL ((n - 56) % 30) DAY)
        ELSE DATE_ADD('2026-11-01', INTERVAL ((n - 91) % 28) DAY)
    END,
    CASE WHEN n % 11 IN (0, 3, 7) THEN 'Cash' ELSE 'Finance' END,
    CASE
        WHEN n % 11 IN (0, 3, 7) THEN NULL
        WHEN n IN (48, 96) THEN NULL
        ELSE ELT(1 + (n % 7), 'TVS Credit', 'IDFC First Bank', 'HDFC Bank', 'TVS Credit', 'Bajaj Auto Finance', 'TVS Credit', 'HDFC Bank')
    END,
    ROUND(v.ex_showroom_price * 1.155, 0),
    CASE
        WHEN n % 11 IN (0, 3, 7) THEN 'Received'
        WHEN n > 103 THEN 'Pending'
        ELSE 'Received'
    END
FROM seq
JOIN vehicles_stock v ON v.chassis_no = CONCAT('MD626AG48R1A', LPAD(122 + n, 5, '0'));

-- 4. Scale Service Job Cards (+216 rows -> Total 230, spread across vehicles & mechanics)
INSERT INTO service_job_cards (job_card_no, chassis_no, customer_id, service_type, mechanic_name, check_in_time, delivery_time, labour_charges, parts_charges, jc_status)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 216
),
jc_base AS (
    SELECT
        n,
        s.chassis_no,
        s.customer_id,
        CASE
            WHEN n % 10 = 0 THEN 'Accidental'
            WHEN n % 3 = 0 THEN 'Paid Service'
            ELSE 'Free Service'
        END AS service_type,
        ELT(1 + (n % 7), 'Rakesh Verma', 'Suresh Yadav', 'Imran Khan', 'Deepak Nishad', 'Manoj Pal', 'Rakesh Verma', 'Imran Khan') AS mechanic_name,
        CASE
            WHEN n >= 211 THEN 'Parts Hold'
            WHEN n >= 208 THEN 'In Progress'
            ELSE 'Delivered'
        END AS jc_status,
        CASE
            WHEN n >= 208 THEN TIMESTAMP(
                DATE_SUB('2026-11-29', INTERVAL (216 - n) DAY),
                SEC_TO_TIME(34200 + ((n * 1140) % 14400))
            )
            ELSE TIMESTAMP(
                DATE_ADD(
                    s.sale_date,
                    INTERVAL (7 + ((n * 17) % (DATEDIFF('2026-11-28', s.sale_date) - 7))) DAY
                ),
                SEC_TO_TIME(32400 + ((n * 1320) % 18000))
            )
        END AS check_in_time
    FROM seq
    JOIN sales_invoices s ON s.invoice_no = CONCAT('INV-26-', LPAD(101 + ((n * 7) % 110), 4, '0'))
)
SELECT
    CONCAT('JC-26-', LPAD(414 + n, 4, '0')),
    chassis_no,
    customer_id,
    service_type,
    mechanic_name,
    check_in_time,
    CASE
        WHEN jc_status != 'Delivered' THEN NULL
        WHEN service_type = 'Accidental' THEN DATE_ADD(check_in_time, INTERVAL (26 + (n % 42)) HOUR)
        WHEN service_type = 'Paid Service' AND n % 9 = 0 THEN DATE_ADD(check_in_time, INTERVAL (25 + (n % 12)) HOUR)
        WHEN service_type = 'Paid Service' THEN DATE_ADD(check_in_time, INTERVAL (240 + (n % 180)) MINUTE)
        WHEN service_type = 'Free Service' AND n % 14 = 0 THEN DATE_ADD(check_in_time, INTERVAL (25 + (n % 8)) HOUR)
        ELSE DATE_ADD(check_in_time, INTERVAL (150 + (n % 150)) MINUTE)
    END,
    CASE service_type
        WHEN 'Free Service' THEN 0.00
        WHEN 'Paid Service' THEN 450.00 + ((n % 4) * 50)
        ELSE 1450.00 + ((n % 5) * 200)
    END,
    CASE service_type
        WHEN 'Free Service' THEN 420.00 + ((n % 6) * 65)
        WHEN 'Paid Service' THEN 980.00 + ((n % 8) * 140)
        ELSE 2850.00 + ((n % 6) * 420)
    END,
    jc_status
FROM jc_base;

-- 5. Scale Spare Parts Ledger (+15 rows -> Total 40, exact category & price mapping)
INSERT INTO spare_parts_ledger (part_code, part_name, category, unit_cost, mrp, stock_qty, reorder_level, last_issued_date)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 15
)
SELECT
    CONCAT('PRT-', 125 + n),
    ELT(n,
        'Spark Plug - Jupiter / XL100',
        'Rear Brake Shoe Set - Raider 125',
        'LED Headlight Bulb - Apache RTR 160',
        'Clutch Cable Assembly - Raider 125',
        'Engine Oil Filter - Ntorq 125',
        'Front Brake Pad Set - Ronin 225',
        'Indicator Buzzer Unit - Jupiter 110',
        'Air Filter Foam - XL100 Heavy Duty',
        'Speedometer Cable - Sport 110',
        'Horn Assembly 12V - Apache RTR',
        'Rear View Mirror LH - Ntorq 125',
        'Fork Oil 175ml - Universal TVS',
        'Disc Brake Caliper Seal Kit - Apache',
        'Battery Terminal Cap Set - iQube EV',
        'Chain Lube 150ml - Tru4 Maintenance'
    ),
    ELT(n,
        'Electricals', 'Brakes', 'Electricals', 'Transmission', 'Filters',
        'Brakes', 'Electricals', 'Filters', 'Electricals', 'Electricals',
        'Body Parts', 'Lubricants', 'Brakes', 'EV Parts', 'Lubricants'
    ),
    ELT(n,
        95.00, 175.00, 220.00, 130.00, 90.00,
        380.00, 85.00, 110.00, 145.00, 260.00,
        190.00, 125.00, 160.00, 75.00, 140.00
    ),
    ELT(n,
        135.00, 250.00, 310.00, 195.00, 140.00,
        520.00, 130.00, 165.00, 210.00, 360.00,
        275.00, 180.00, 230.00, 115.00, 195.00
    ),
    CASE WHEN n % 4 = 0 THEN 3 ELSE 14 + n END,
    8,
    CASE WHEN n IN (6, 9, 13) THEN '2026-06-15' ELSE DATE_SUB('2026-11-28', INTERVAL (n % 20) DAY) END
FROM seq;

-- FINAL ROW COUNT & DATA SANITY VERIFICATION
SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL SELECT 'vehicles_stock', COUNT(*) FROM vehicles_stock
UNION ALL SELECT 'sales_invoices', COUNT(*) FROM sales_invoices
UNION ALL SELECT 'service_job_cards', COUNT(*) FROM service_job_cards
UNION ALL SELECT 'spare_parts_ledger', COUNT(*) FROM spare_parts_ledger;

SELECT
    (SELECT COUNT(*) FROM sales_invoices s JOIN vehicles_stock v ON s.chassis_no = v.chassis_no WHERE s.on_road_price <= v.ex_showroom_price) AS invalid_on_road_prices,
    (SELECT COUNT(*) FROM service_job_cards j JOIN sales_invoices s ON j.chassis_no = s.chassis_no WHERE DATE(j.check_in_time) < s.sale_date) AS service_before_sale,
    (SELECT COUNT(*) FROM sales_invoices s JOIN vehicles_stock v ON s.chassis_no = v.chassis_no WHERE s.sale_date < v.arrival_date) AS sold_before_arrival,
    (SELECT COUNT(*) FROM sales_invoices s JOIN customers c ON s.customer_id = c.customer_id WHERE c.created_date > s.sale_date) AS customer_created_after_sale,
    (SELECT MAX(visits) FROM (SELECT COUNT(*) AS visits FROM service_job_cards GROUP BY chassis_no) t) AS max_services_per_vehicle,
    (SELECT COUNT(DISTINCT mechanic_name) FROM service_job_cards WHERE service_type = 'Accidental') AS accidental_mechanics_count;
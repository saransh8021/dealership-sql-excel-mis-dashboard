-- Creates the database agency_operations_db and 5 tables. Run this once, first. Needs MySQL 8.0 or higher.
CREATE DATABASE IF NOT EXISTS agency_operations_db;
USE agency_operations_db;

-- 1. Customer Master Table
CREATE TABLE customers (
    customer_id VARCHAR(12) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    locality VARCHAR(60),
    created_date DATE NOT NULL
);

-- 2. Showroom Vehicle Stock & Aging Table
CREATE TABLE vehicles_stock (
    chassis_no VARCHAR(20) PRIMARY KEY,
    model_name VARCHAR(60) NOT NULL,
    variant_color VARCHAR(40) NOT NULL,
    arrival_date DATE NOT NULL,
    dealer_cost DECIMAL(10, 2) NOT NULL,
    ex_showroom_price DECIMAL(10, 2) NOT NULL,
    stock_status VARCHAR(20) NOT NULL DEFAULT 'In Stock'
);

-- 3. Vehicle Retail Sales & Finance Reconciliation Table
CREATE TABLE sales_invoices (
    invoice_no VARCHAR(15) PRIMARY KEY,
    chassis_no VARCHAR(20) UNIQUE NOT NULL,
    customer_id VARCHAR(12) NOT NULL,
    sale_date DATE NOT NULL,
    sales_exec VARCHAR(50) NOT NULL,
    payment_mode VARCHAR(20) NOT NULL,
    financier_name VARCHAR(50) NULL,
    on_road_price DECIMAL(10, 2) NOT NULL,
    payout_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (chassis_no) REFERENCES vehicles_stock(chassis_no),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 4. Workshop Service Job Cards & TAT Table
CREATE TABLE service_job_cards (
    job_card_no VARCHAR(15) PRIMARY KEY,
    chassis_no VARCHAR(20) NOT NULL,
    customer_id VARCHAR(12) NOT NULL,
    service_type VARCHAR(25) NOT NULL,
    mechanic_name VARCHAR(50) NOT NULL,
    check_in_time DATETIME NOT NULL,
    delivery_time DATETIME NULL,
    labour_charges DECIMAL(8, 2) DEFAULT 0.00,
    parts_charges DECIMAL(8, 2) DEFAULT 0.00,
    jc_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (chassis_no) REFERENCES vehicles_stock(chassis_no),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 5. Spare Parts Inventory & Dead Stock Ledger
CREATE TABLE spare_parts_ledger (
    part_code VARCHAR(20) PRIMARY KEY,
    part_name VARCHAR(100) NOT NULL,
    category VARCHAR(40) NOT NULL,
    unit_cost DECIMAL(8, 2) NOT NULL,
    mrp DECIMAL(8, 2) NOT NULL,
    stock_qty INT NOT NULL,
    reorder_level INT NOT NULL,
    last_issued_date DATE NULL
);
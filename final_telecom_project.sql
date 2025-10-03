-- Telecommunications Provider Database Schema
-- This schema includes at least 10 entities and 4 many-to-many relationships

-- Drop database if exists and create a new one
DROP DATABASE IF EXISTS telecom_provider;
CREATE DATABASE telecom_provider;
USE telecom_provider;

-- Create Customer table
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    date_of_birth DATE NOT NULL,
    registration_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    credit_score INT,
    is_active BOOLEAN DEFAULT TRUE,
    INDEX idx_customer_email (email),
    INDEX idx_customer_phone (phone_number)
);

-- Create Service Area table
CREATE TABLE ServiceArea (
    area_id INT AUTO_INCREMENT PRIMARY KEY,
    area_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    postal_code_range VARCHAR(50) NOT NULL,
    coverage_type ENUM('Urban', 'Suburban', 'Rural') NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

-- Create Service Type table
CREATE TABLE ServiceType (
    service_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT NOT NULL,
    base_cost DECIMAL(10, 2) NOT NULL,
    setup_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.00
);

-- Create Plan table
CREATE TABLE Plan (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    service_type_id INT NOT NULL,
    plan_name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    monthly_cost DECIMAL(10, 2) NOT NULL,
    contract_length INT NOT NULL, -- in months
    early_termination_fee DECIMAL(10, 2) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (service_type_id) REFERENCES ServiceType(service_type_id)
);

-- Create Equipment table
CREATE TABLE Equipment (
    equipment_id INT AUTO_INCREMENT PRIMARY KEY,
    equipment_name VARCHAR(100) NOT NULL,
    model_number VARCHAR(50) NOT NULL,
    manufacturer VARCHAR(100) NOT NULL,
    equipment_type ENUM('Router', 'Modem', 'Phone', 'Set-top Box', 'Other') NOT NULL,
    purchase_cost DECIMAL(10, 2) NOT NULL,
    rental_cost_monthly DECIMAL(10, 2) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE
);

-- Create Department table
CREATE TABLE Department (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL,
    manager_id INT NULL -- Will be updated after Employee table is created
);

-- Create Employee table
CREATE TABLE Employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    hire_date DATE NOT NULL,
    position VARCHAR(100) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (department_id) REFERENCES Department(department_id)
);

-- Update Department table with manager_id foreign key
ALTER TABLE Department
ADD CONSTRAINT fk_department_manager
FOREIGN KEY (manager_id) REFERENCES Employee(employee_id);

-- Create NetworkInfrastructure table
CREATE TABLE NetworkInfrastructure (
    infrastructure_id INT AUTO_INCREMENT PRIMARY KEY,
    area_id INT NOT NULL,
    infrastructure_type ENUM('Cell Tower', 'Data Center', 'Fiber Node', 'Cable Hub', 'Satellite') NOT NULL,
    location_coordinates VARCHAR(50) NOT NULL,
    installation_date DATE NOT NULL,
    capacity VARCHAR(50) NOT NULL,
    maintenance_schedule VARCHAR(100) NOT NULL,
    last_maintenance_date DATE,
    next_maintenance_date DATE,
    status ENUM('Operational', 'Maintenance', 'Offline', 'Under Construction') NOT NULL,
    FOREIGN KEY (area_id) REFERENCES ServiceArea(area_id)
);

-- Create Subscription table
CREATE TABLE Subscription (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    status ENUM('Active', 'Suspended', 'Cancelled', 'Pending') NOT NULL DEFAULT 'Pending',
    auto_renewal BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (plan_id) REFERENCES Plan(plan_id)
);

-- Create Bill table
CREATE TABLE Bill (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    subscription_id INT NOT NULL,
    bill_date DATE NOT NULL,
    due_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    tax_amount DECIMAL(10, 2) NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status ENUM('Unpaid', 'Paid', 'Overdue', 'Disputed') NOT NULL DEFAULT 'Unpaid',
    FOREIGN KEY (subscription_id) REFERENCES Subscription(subscription_id)
);

-- Create Payment table
CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    bill_id INT NOT NULL,
    payment_date DATETIME NOT NULL,
    payment_method ENUM('Credit Card', 'Debit Card', 'Bank Transfer', 'Cash', 'Check', 'Digital Wallet') NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    transaction_id VARCHAR(100) UNIQUE NOT NULL,
    status ENUM('Completed', 'Pending', 'Failed', 'Refunded') NOT NULL,
    FOREIGN KEY (bill_id) REFERENCES Bill(bill_id)
);

-- Create SupportTicket table
CREATE TABLE SupportTicket (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    employee_id INT,
    subject VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    created_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_date DATETIME,
    priority ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL DEFAULT 'Medium',
    status ENUM('Open', 'In Progress', 'Resolved', 'Closed') NOT NULL DEFAULT 'Open',
    resolution_notes TEXT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);

-- Create UsageRecord table
CREATE TABLE UsageRecord (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    subscription_id INT NOT NULL,
    usage_date DATE NOT NULL,
    data_used DECIMAL(10, 2), -- in GB
    minutes_used INT,
    texts_sent INT,
    roaming_charges DECIMAL(10, 2) DEFAULT 0.00,
    additional_charges DECIMAL(10, 2) DEFAULT 0.00,
    FOREIGN KEY (subscription_id) REFERENCES Subscription(subscription_id)
);

-- Create Promotion table
CREATE TABLE Promotion (
    promotion_id INT AUTO_INCREMENT PRIMARY KEY,
    promotion_name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    discount_amount DECIMAL(10, 2) NOT NULL,
    discount_type ENUM('Percentage', 'Fixed Amount') NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

-- Many-to-Many Relationship Tables

-- 1. Customer_ServiceArea (Many-to-Many): Customers can have service in multiple areas
CREATE TABLE Customer_ServiceArea (
    customer_id INT NOT NULL,
    area_id INT NOT NULL,
    registration_date DATE NOT NULL,
    PRIMARY KEY (customer_id, area_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (area_id) REFERENCES ServiceArea(area_id)
);

-- 2. Subscription_Equipment (Many-to-Many): Subscriptions can have multiple equipment items
CREATE TABLE Subscription_Equipment (
    subscription_id INT NOT NULL,
    equipment_id INT NOT NULL,
    provision_date DATE NOT NULL,
    return_date DATE,
    status ENUM('Active', 'Returned', 'Damaged', 'Lost') NOT NULL DEFAULT 'Active',
    monthly_rental_fee DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (subscription_id, equipment_id, provision_date),
    FOREIGN KEY (subscription_id) REFERENCES Subscription(subscription_id),
    FOREIGN KEY (equipment_id) REFERENCES Equipment(equipment_id)
);

-- 3. Plan_Promotion (Many-to-Many): Plans can have multiple promotions
CREATE TABLE Plan_Promotion (
    plan_id INT NOT NULL,
    promotion_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    PRIMARY KEY (plan_id, promotion_id),
    FOREIGN KEY (plan_id) REFERENCES Plan(plan_id),
    FOREIGN KEY (promotion_id) REFERENCES Promotion(promotion_id)
);

-- 4. Employee_SupportTicket (Many-to-Many): Support tickets can be handled by multiple employees
CREATE TABLE Employee_SupportTicket (
    employee_id INT NOT NULL,
    ticket_id INT NOT NULL,
    assignment_date DATETIME NOT NULL,
    notes TEXT,
    PRIMARY KEY (employee_id, ticket_id),
    FOREIGN KEY (employee_id) REFERENCES Employee(employee_id),
    FOREIGN KEY (ticket_id) REFERENCES SupportTicket(ticket_id)
);

-- Create indexes for performance optimization
CREATE INDEX idx_subscription_customer ON Subscription(customer_id);
CREATE INDEX idx_subscription_plan ON Subscription(plan_id);
CREATE INDEX idx_bill_subscription ON Bill(subscription_id);
CREATE INDEX idx_payment_bill ON Payment(bill_id);
CREATE INDEX idx_support_ticket_customer ON SupportTicket(customer_id);
CREATE INDEX idx_usage_subscription ON UsageRecord(subscription_id);
CREATE INDEX idx_network_area ON NetworkInfrastructure(area_id);

-- Sample data for Telecommunications Provider Database
USE telecom_provider;

-- Insert data into ServiceType table
INSERT INTO ServiceType (type_name, description, base_cost, setup_fee) VALUES
('Mobile', 'Mobile phone service with voice, text, and data', 20.00, 10.00),
('Internet', 'High-speed internet service', 35.00, 50.00),
('Cable TV', 'Television service with various channel packages', 40.00, 25.00),
('Landline', 'Traditional telephone service', 15.00, 20.00),
('VoIP', 'Voice over Internet Protocol phone service', 18.00, 15.00);

-- Insert data into ServiceArea table
INSERT INTO ServiceArea (area_name, city, state, postal_code_range, coverage_type, is_active) VALUES
('Downtown Metro', 'New York', 'NY', '10001-10018', 'Urban', TRUE),
('Westside', 'Los Angeles', 'CA', '90001-90050', 'Urban', TRUE),
('North County', 'San Diego', 'CA', '92000-92100', 'Suburban', TRUE),
('East Valley', 'Phoenix', 'AZ', '85001-85050', 'Suburban', TRUE),
('Rural Plains', 'Omaha', 'NE', '68000-68100', 'Rural', TRUE),
('Lakeview', 'Chicago', 'IL', '60601-60640', 'Urban', TRUE),
('South Side', 'Houston', 'TX', '77001-77050', 'Urban', TRUE);

-- Insert data into Department table
INSERT INTO Department (department_name, location) VALUES
('Customer Service', 'New York'),
('Technical Support', 'Los Angeles'),
('Sales', 'Chicago'),
('Network Operations', 'Dallas'),
('Billing', 'Atlanta'),
('Human Resources', 'New York');

-- Insert data into Employee table
INSERT INTO Employee (department_id, first_name, last_name, email, phone_number, hire_date, position, salary, is_active) VALUES
(1, 'John', 'Smith', 'john.smith@telecom.com', '555-1001', '2018-06-15', 'Customer Service Rep', 45000.00, TRUE),
(1, 'Mary', 'Johnson', 'mary.johnson@telecom.com', '555-1002', '2019-03-22', 'Customer Service Manager', 65000.00, TRUE),
(2, 'Robert', 'Williams', 'robert.williams@telecom.com', '555-1003', '2017-11-10', 'Technical Support Specialist', 52000.00, TRUE),
(2, 'Patricia', 'Brown', 'patricia.brown@telecom.com', '555-1004', '2020-01-05', 'Technical Support Manager', 72000.00, TRUE),
(3, 'Michael', 'Jones', 'michael.jones@telecom.com', '555-1005', '2018-09-18', 'Sales Representative', 48000.00, TRUE),
(3, 'Linda', 'Garcia', 'linda.garcia@telecom.com', '555-1006', '2019-07-30', 'Sales Manager', 68000.00, TRUE),
(4, 'James', 'Miller', 'james.miller@telecom.com', '555-1007', '2017-05-12', 'Network Engineer', 75000.00, TRUE),
(4, 'Jennifer', 'Davis', 'jennifer.davis@telecom.com', '555-1008', '2018-08-20', 'Network Operations Manager', 85000.00, TRUE),
(5, 'David', 'Rodriguez', 'david.rodriguez@telecom.com', '555-1009', '2019-02-14', 'Billing Specialist', 47000.00, TRUE),
(5, 'Elizabeth', 'Martinez', 'elizabeth.martinez@telecom.com', '555-1010', '2020-04-01', 'Billing Manager', 67000.00, TRUE);

-- Update Department table with manager_id
UPDATE Department SET manager_id = 2 WHERE department_id = 1;
UPDATE Department SET manager_id = 4 WHERE department_id = 2;
UPDATE Department SET manager_id = 6 WHERE department_id = 3;
UPDATE Department SET manager_id = 8 WHERE department_id = 4;
UPDATE Department SET manager_id = 10 WHERE department_id = 5;

-- Insert data into Customer table
INSERT INTO Customer (first_name, last_name, email, phone_number, address, city, state, postal_code, date_of_birth, registration_date, credit_score, is_active) VALUES
('Alice', 'Anderson', 'alice.anderson@email.com', '555-2001', '123 Main St', 'New York', 'NY', '10001', '1985-04-12', '2019-01-15', 720, TRUE),
('Bob', 'Baker', 'bob.baker@email.com', '555-2002', '456 Oak Ave', 'Los Angeles', 'CA', '90001', '1990-07-23', '2019-03-22', 680, TRUE),
('Charlie', 'Clark', 'charlie.clark@email.com', '555-2003', '789 Pine Rd', 'Chicago', 'IL', '60601', '1978-11-05', '2018-12-10', 750, TRUE),
('Diana', 'Davis', 'diana.davis@email.com', '555-2004', '321 Elm St', 'Houston', 'TX', '77001', '1982-09-18', '2020-02-05', 700, TRUE),
('Edward', 'Evans', 'edward.evans@email.com', '555-2005', '654 Maple Dr', 'Phoenix', 'AZ', '85001', '1995-03-30', '2020-05-12', 630, TRUE),
('Fiona', 'Fisher', 'fiona.fisher@email.com', '555-2006', '987 Cedar Ln', 'San Diego', 'CA', '92000', '1988-12-15', '2019-07-20', 710, TRUE),
('George', 'Gordon', 'george.gordon@email.com', '555-2007', '159 Birch Rd', 'New York', 'NY', '10010', '1975-06-22', '2018-09-30', 760, TRUE),
('Hannah', 'Harris', 'hannah.harris@email.com', '555-2008', '357 Spruce Ave', 'Los Angeles', 'CA', '90020', '1992-01-08', '2020-01-18', 690, TRUE),
('Ian', 'Ingram', 'ian.ingram@email.com', '555-2009', '246 Willow St', 'Chicago', 'IL', '60610', '1980-08-17', '2019-04-25', 730, TRUE),
('Julia', 'Jones', 'julia.jones@email.com', '555-2010', '135 Aspen Ct', 'Omaha', 'NE', '68000', '1993-05-29', '2020-03-15', 670, TRUE);

-- Insert data into Plan table
INSERT INTO Plan (service_type_id, plan_name, description, monthly_cost, contract_length, early_termination_fee, is_active) VALUES
(1, 'Mobile Basic', '2GB data, unlimited talk and text', 30.00, 12, 100.00, TRUE),
(1, 'Mobile Premium', '10GB data, unlimited talk and text', 45.00, 12, 150.00, TRUE),
(1, 'Mobile Unlimited', 'Unlimited data, talk, and text', 60.00, 24, 200.00, TRUE),
(2, 'Internet Basic', '50Mbps download, 10Mbps upload', 40.00, 12, 120.00, TRUE),
(2, 'Internet Plus', '100Mbps download, 20Mbps upload', 55.00, 12, 150.00, TRUE),
(2, 'Internet Premium', '500Mbps download, 50Mbps upload', 75.00, 24, 200.00, TRUE),
(3, 'TV Basic', '50 channels including local', 35.00, 12, 100.00, TRUE),
(3, 'TV Plus', '100 channels including sports', 50.00, 12, 150.00, TRUE),
(3, 'TV Premium', '200+ channels including premium movie channels', 70.00, 24, 200.00, TRUE),
(4, 'Landline Basic', 'Local calls only', 20.00, 12, 50.00, TRUE),
(4, 'Landline Plus', 'Local and long-distance calls', 30.00, 12, 75.00, TRUE),
(5, 'VoIP Basic', 'Internet phone with basic features', 25.00, 12, 60.00, TRUE),
(5, 'VoIP Premium', 'Internet phone with advanced features', 40.00, 12, 100.00, TRUE);

-- Insert data into Equipment table
INSERT INTO Equipment (equipment_name, model_number, manufacturer, equipment_type, purchase_cost, rental_cost_monthly, is_available) VALUES
('Standard Router', 'RT-1000', 'NetGear', 'Router', 80.00, 5.00, TRUE),
('Premium Router', 'RT-2000', 'Cisco', 'Router', 150.00, 10.00, TRUE),
('Basic Modem', 'MD-100', 'Motorola', 'Modem', 60.00, 3.00, TRUE),
('Advanced Modem', 'MD-200', 'Arris', 'Modem', 100.00, 7.00, TRUE),
('Standard Set-top Box', 'STB-10', 'Samsung', 'Set-top Box', 70.00, 4.00, TRUE),
('DVR Set-top Box', 'STB-20', 'LG', 'Set-top Box', 120.00, 8.00, TRUE),
('Basic Phone', 'PH-100', 'Panasonic', 'Phone', 40.00, 2.00, TRUE),
('Cordless Phone', 'PH-200', 'VTech', 'Phone', 60.00, 3.00, TRUE),
('Smartphone', 'SP-1000', 'Samsung', 'Phone', 600.00, 25.00, TRUE),
('Premium Smartphone', 'SP-2000', 'Apple', 'Phone', 1000.00, 40.00, TRUE);

-- Insert data into NetworkInfrastructure table
INSERT INTO NetworkInfrastructure (area_id, infrastructure_type, location_coordinates, installation_date, capacity, maintenance_schedule, last_maintenance_date, next_maintenance_date, status) VALUES
(1, 'Cell Tower', '40.7128,-74.0060', '2018-03-15', '1000 connections', 'Quarterly', '2023-03-15', '2023-06-15', 'Operational'),
(1, 'Data Center', '40.7135,-74.0070', '2017-06-20', '5000 servers', 'Monthly', '2023-04-20', '2023-05-20', 'Operational'),
(2, 'Cell Tower', '34.0522,-118.2437', '2018-07-10', '1200 connections', 'Quarterly', '2023-04-10', '2023-07-10', 'Operational'),
(2, 'Fiber Node', '34.0530,-118.2450', '2019-02-05', '500 connections', 'Semi-annually', '2023-02-05', '2023-08-05', 'Operational'),
(3, 'Cable Hub', '32.7157,-117.1611', '2019-05-12', '300 connections', 'Semi-annually', '2023-05-12', '2023-11-12', 'Operational'),
(4, 'Cell Tower', '33.4484,-112.0740', '2020-01-15', '800 connections', 'Quarterly', '2023-04-15', '2023-07-15', 'Maintenance'),
(5, 'Satellite', '41.2565,-95.9345', '2020-03-20', '200 connections', 'Annually', '2023-03-20', '2024-03-20', 'Operational');

-- Insert data into Customer_ServiceArea table
INSERT INTO Customer_ServiceArea (customer_id, area_id, registration_date) VALUES
(1, 1, '2019-01-15'),
(2, 2, '2019-03-22'),
(3, 6, '2018-12-10'),
(4, 7, '2020-02-05'),
(5, 4, '2020-05-12'),
(6, 3, '2019-07-20'),
(7, 1, '2018-09-30'),
(8, 2, '2020-01-18'),
(9, 6, '2019-04-25'),
(10, 5, '2020-03-15');

-- Insert data into Subscription table
INSERT INTO Subscription (customer_id, plan_id, start_date, end_date, status, auto_renewal) VALUES
(1, 3, '2019-01-20', '2021-01-20', 'Active', TRUE),
(1, 6, '2019-02-05', '2021-02-05', 'Active', TRUE),
(2, 2, '2019-04-01', '2020-04-01', 'Active', TRUE),
(3, 5, '2019-01-15', '2020-01-15', 'Active', TRUE),
(3, 8, '2019-01-15', '2020-01-15', 'Active', TRUE),
(4, 1, '2020-02-10', '2021-02-10', 'Active', TRUE),
(5, 4, '2020-05-20', '2021-05-20', 'Active', TRUE),
(6, 3, '2019-08-01', '2021-08-01', 'Active', TRUE),
(7, 9, '2018-10-10', '2020-10-10', 'Active', TRUE),
(8, 2, '2020-02-01', '2021-02-01', 'Active', TRUE),
(9, 5, '2019-05-10', '2020-05-10', 'Suspended', FALSE),
(10, 4, '2020-04-01', '2021-04-01', 'Active', TRUE);

-- Insert data into Subscription_Equipment table
INSERT INTO Subscription_Equipment (subscription_id, equipment_id, provision_date, return_date, status, monthly_rental_fee) VALUES
(1, 9, '2019-01-20', NULL, 'Active', 25.00),
(2, 2, '2019-02-05', NULL, 'Active', 10.00),
(2, 4, '2019-02-05', NULL, 'Active', 7.00),
(3, 10, '2019-04-01', NULL, 'Active', 40.00),
(4, 1, '2019-01-15', NULL, 'Active', 5.00),
(4, 3, '2019-01-15', NULL, 'Active', 3.00),
(5, 5, '2019-01-15', NULL, 'Active', 4.00),
(6, 9, '2020-02-10', NULL, 'Active', 25.00),
(7, 1, '2020-05-20', NULL, 'Active', 5.00),
(7, 3, '2020-05-20', NULL, 'Active', 3.00),
(8, 9, '2019-08-01', NULL, 'Active', 25.00),
(9, 6, '2018-10-10', NULL, 'Active', 8.00),
(10, 10, '2020-02-01', NULL, 'Active', 40.00);

-- Insert data into Bill table
INSERT INTO Bill (subscription_id, bill_date, due_date, amount, tax_amount, total_amount, status) VALUES
(1, '2023-04-01', '2023-04-15', 60.00, 4.80, 64.80, 'Paid'),
(1, '2023-05-01', '2023-05-15', 60.00, 4.80, 64.80, 'Unpaid'),
(2, '2023-04-01', '2023-04-15', 75.00, 6.00, 81.00, 'Paid'),
(2, '2023-05-01', '2023-05-15', 75.00, 6.00, 81.00, 'Unpaid'),
(3, '2023-04-01', '2023-04-15', 45.00, 3.60, 48.60, 'Paid'),
(3, '2023-05-01', '2023-05-15', 45.00, 3.60, 48.60, 'Unpaid'),
(4, '2023-04-01', '2023-04-15', 55.00, 4.40, 59.40, 'Paid'),
(4, '2023-05-01', '2023-05-15', 55.00, 4.40, 59.40, 'Overdue'),
(5, '2023-04-01', '2023-04-15', 50.00, 4.00, 54.00, 'Paid'),
(5, '2023-05-01', '2023-05-15', 50.00, 4.00, 54.00, 'Unpaid'),
(6, '2023-04-01', '2023-04-15', 30.00, 2.40, 32.40, 'Paid'),
(7, '2023-04-01', '2023-04-15', 40.00, 3.20, 43.20, 'Paid'),
(8, '2023-04-01', '2023-04-15', 60.00, 4.80, 64.80, 'Paid'),
(9, '2023-04-01', '2023-04-15', 70.00, 5.60, 75.60, 'Paid'),
(10, '2023-04-01', '2023-04-15', 45.00, 3.60, 48.60, 'Paid');

-- Insert data into Payment table
INSERT INTO Payment (bill_id, payment_date, payment_method, amount, transaction_id, status) VALUES
(1, '2023-04-10 10:15:00', 'Credit Card', 64.80, 'TXN-2023-04-10-001', 'Completed'),
(3, '2023-04-12 14:30:00', 'Bank Transfer', 81.00, 'TXN-2023-04-12-001', 'Completed'),
(5, '2023-04-08 09:45:00', 'Debit Card', 48.60, 'TXN-2023-04-08-001', 'Completed'),
(7, '2023-04-14 16:20:00', 'Digital Wallet', 59.40, 'TXN-2023-04-14-001', 'Completed'),
(9, '2023-04-11 11:30:00', 'Credit Card', 54.00, 'TXN-2023-04-11-001', 'Completed'),
(11, '2023-04-09 13:15:00', 'Bank Transfer', 32.40, 'TXN-2023-04-09-001', 'Completed'),
(12, '2023-04-13 10:45:00', 'Debit Card', 43.20, 'TXN-2023-04-13-001', 'Completed'),
(13, '2023-04-07 15:30:00', 'Credit Card', 64.80, 'TXN-2023-04-07-001', 'Completed'),
(14, '2023-04-06 12:00:00', 'Digital Wallet', 75.60, 'TXN-2023-04-06-001', 'Completed'),
(15, '2023-04-10 14:00:00', 'Credit Card', 48.60, 'TXN-2023-04-10-002', 'Completed');

-- Insert data into SupportTicket table
INSERT INTO SupportTicket (customer_id, employee_id, subject, description, created_date, resolved_date, priority, status, resolution_notes) VALUES
(1, 1, 'Internet Connection Issue', 'Customer reports intermittent internet connection', '2023-04-05 09:30:00', '2023-04-05 14:15:00', 'Medium', 'Resolved', 'Reset modem remotely and confirmed connection is stable'),
(2, 3, 'Billing Inquiry', 'Customer questions charge on recent bill', '2023-04-08 11:45:00', '2023-04-08 13:30:00', 'Low', 'Resolved', 'Explained equipment rental fee and provided billing details'),
(3, 1, 'TV Service Outage', 'Customer reports no signal on TV channels', '2023-04-10 15:20:00', '2023-04-10 17:45:00', 'High', 'Resolved', 'Identified signal issue in the area and restored service'),
(4, 3, 'Mobile Data Speed', 'Customer complains about slow mobile data', '2023-04-12 10:10:00', '2023-04-12 16:30:00', 'Medium', 'Resolved', 'Adjusted network settings and confirmed improved speed'),
(5, 5, 'Payment Issue', 'Customer unable to make payment online', '2023-04-15 13:25:00', NULL, 'Medium', 'In Progress', NULL),
(6, 7, 'Equipment Malfunction', 'Router not powering on', '2023-04-18 09:15:00', NULL, 'High', 'In Progress', NULL),
(7, 1, 'Service Upgrade Inquiry', 'Customer interested in faster internet plan', '2023-04-20 14:30:00', '2023-04-20 15:15:00', 'Low', 'Resolved', 'Provided plan options and scheduled upgrade for next billing cycle'),
(8, 3, 'Mobile Coverage Issue', 'Poor signal in customer area', '2023-04-22 11:05:00', NULL, 'Medium', 'Open', NULL),
(9, 5, 'Account Access Problem', 'Customer cannot log into online account', '2023-04-25 16:40:00', '2023-04-25 17:20:00', 'Low', 'Resolved', 'Reset password and verified customer can access account'),
(10, 7, 'Service Cancellation Request', 'Customer moving to non-service area', '2023-04-28 10:50:00', '2023-04-28 11:30:00', 'Medium', 'Resolved', 'Processed cancellation request effective end of billing cycle');

-- Insert data into Employee_SupportTicket table
INSERT INTO Employee_SupportTicket (employee_id, ticket_id, assignment_date, notes) VALUES
(1, 1, '2023-04-05 09:35:00', 'Initial troubleshooting performed'),
(3, 2, '2023-04-08 11:50:00', 'Reviewed billing history'),
(1, 3, '2023-04-10 15:25:00', 'Checked network status in customer area'),
(3, 4, '2023-04-12 10:15:00', 'Verified account settings and plan details'),
(5, 5, '2023-04-15 13:30:00', 'Investigating payment gateway issue'),
(7, 6, '2023-04-18 09:20:00', 'Scheduled technician visit'),
(1, 7, '2023-04-20 14:35:00', 'Provided upgrade options and pricing'),
(3, 8, '2023-04-22 11:10:00', 'Checking coverage map and nearby towers'),
(5, 9, '2023-04-25 16:45:00', 'Verified identity and reset credentials'),
(7, 10, '2023-04-28 10:55:00', 'Processed cancellation request');

-- Insert data into UsageRecord table
INSERT INTO UsageRecord (subscription_id, usage_date, data_used, minutes_used, texts_sent, roaming_charges, additional_charges) VALUES
(1, '2023-04-01', 1.5, 120, 45, 0.00, 0.00),
(1, '2023-04-02', 0.8, 85, 30, 0.00, 0.00),
(1, '2023-04-03', 2.2, 150, 60, 0.00, 0.00),
(2, '2023-04-01', 3.5, NULL, NULL, 0.00, 0.00),
(2, '2023-04-02', 4.2, NULL, NULL, 0.00, 0.00),
(2, '2023-04-03', 2.8, NULL, NULL, 0.00, 0.00),
(3, '2023-04-01', 0.9, 95, 40, 0.00, 0.00),
(3, '2023-04-02', 1.1, 110, 35, 0.00, 0.00),
(3, '2023-04-03', 0.7, 75, 25, 0.00, 0.00),
(4, '2023-04-01', 2.5, NULL, NULL, 0.00, 0.00),
(4, '2023-04-02', 3.0, NULL, NULL, 0.00, 0.00),
(4, '2023-04-03', 1.8, NULL, NULL, 0.00, 0.00),
(6, '2023-04-01', 0.5, 60, 20, 0.00, 0.00),
(6, '2023-04-02', 0.3, 45, 15, 0.00, 0.00),
(6, '2023-04-03', 0.6, 70, 25, 0.00, 0.00);

-- Insert data into Promotion table
INSERT INTO Promotion (promotion_name, description, discount_amount, discount_type, start_date, end_date, is_active) VALUES
('Spring Sale', '20% off all plans for 3 months', 20.00, 'Percentage', '2023-03-01', '2023-05-31', TRUE),
('New Customer', '$50 credit for new sign-ups', 50.00, 'Fixed Amount', '2023-01-01', '2023-12-31', TRUE),
('Bundle Discount', '15% off when bundling 2 or more services', 15.00, 'Percentage', '2023-02-15', '2023-08-15', TRUE),
('Loyalty Reward', '$10 monthly discount for customers of 2+ years', 10.00, 'Fixed Amount', '2023-04-01', '2023-06-30', TRUE),
('Referral Bonus', '$25 credit for each successful referral', 25.00, 'Fixed Amount', '2023-01-01', '2023-12-31', TRUE);

-- Insert data into Plan_Promotion table
INSERT INTO Plan_Promotion (plan_id, promotion_id, start_date, end_date) VALUES
(1, 1, '2023-03-01', '2023-05-31'),
(2, 1, '2023-03-01', '2023-05-31'),
(3, 1, '2023-03-01', '2023-05-31'),
(4, 1, '2023-03-01', '2023-05-31'),
(5, 1, '2023-03-01', '2023-05-31'),
(6, 3, '2023-02-15', '2023-08-15'),
(7, 3, '2023-02-15', '2023-08-15'),
(8, 3, '2023-02-15', '2023-08-15'),
(9, 3, '2023-02-15', '2023-08-15'),
(3, 4, '2023-04-01', '2023-06-30'),
(6, 4, '2023-04-01', '2023-06-30'),
(9, 4, '2023-04-01', '2023-06-30');

-- SQL Views for Telecommunications Provider Database
USE telecom_provider;

-- View 1: Revenue Summary by Service Area
-- This view provides aggregated revenue data by service area, helping to identify
-- the most profitable regions and track performance across different areas.
CREATE VIEW RevenueByServiceArea AS
SELECT 
    sa.area_id,
    sa.area_name,
    sa.city,
    sa.state,
    sa.coverage_type,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT s.subscription_id) AS total_subscriptions,
    SUM(b.total_amount) AS total_revenue,
    AVG(b.total_amount) AS average_bill_amount
FROM 
    ServiceArea sa
    JOIN Customer_ServiceArea csa ON sa.area_id = csa.area_id
    JOIN Customer c ON csa.customer_id = c.customer_id
    JOIN Subscription s ON c.customer_id = s.customer_id
    JOIN Bill b ON s.subscription_id = b.subscription_id
GROUP BY 
    sa.area_id, sa.area_name, sa.city, sa.state, sa.coverage_type;

-- View 2: Customer Service Performance Trends
-- This view tracks support ticket resolution performance over time,
-- helping to identify trends in customer service quality and efficiency.
CREATE VIEW CustomerServicePerformance AS
SELECT 
    DATE_FORMAT(st.created_date, '%Y-%m') AS month_year,
    COUNT(st.ticket_id) AS total_tickets,
    SUM(CASE WHEN st.status = 'Resolved' OR st.status = 'Closed' THEN 1 ELSE 0 END) AS resolved_tickets,
    ROUND((SUM(CASE WHEN st.status = 'Resolved' OR st.status = 'Closed' THEN 1 ELSE 0 END) / COUNT(st.ticket_id)) * 100, 2) AS resolution_rate,
    AVG(CASE 
        WHEN st.resolved_date IS NOT NULL 
        THEN TIMESTAMPDIFF(HOUR, st.created_date, st.resolved_date) 
        ELSE NULL 
    END) AS avg_resolution_time_hours,
    COUNT(CASE WHEN st.priority = 'High' OR st.priority = 'Critical' THEN 1 ELSE NULL END) AS high_priority_tickets,
    SUM(CASE 
        WHEN (st.priority = 'High' OR st.priority = 'Critical') AND (st.status = 'Resolved' OR st.status = 'Closed')
        THEN 1 ELSE 0 
    END) AS resolved_high_priority,
    COUNT(DISTINCT st.employee_id) AS employees_involved
FROM 
    SupportTicket st
GROUP BY 
    DATE_FORMAT(st.created_date, '%Y-%m')
ORDER BY 
    month_year;
    
    -- Advanced SQL Queries for Telecommunications Provider Database
USE telecom_provider;

-- Query 1: Customer Lifetime Value Analysis with Multi-table Join
-- This query calculates the total revenue generated by each customer across all their subscriptions,
-- along with their subscription duration and average monthly spending.
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(DISTINCT s.subscription_id) AS total_subscriptions,
    SUM(b.total_amount) AS total_revenue,
    ROUND(SUM(b.total_amount) / COUNT(DISTINCT b.bill_id), 2) AS average_bill_amount,
    DATEDIFF(
        COALESCE(MAX(s.end_date), CURDATE()),
        MIN(s.start_date)
    ) / 30 AS subscription_months,
    CASE
        WHEN SUM(b.total_amount) > 500 THEN 'High Value'
        WHEN SUM(b.total_amount) > 200 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM 
    Customer c
    JOIN Subscription s ON c.customer_id = s.customer_id
    JOIN Bill b ON s.subscription_id = b.subscription_id
    JOIN Payment p ON b.bill_id = p.bill_id
GROUP BY 
    c.customer_id, customer_name
ORDER BY 
    total_revenue DESC;

-- Query 2: Service Performance Analysis with Aggregation and HAVING
-- This query analyzes the performance of different service types and plans,
-- showing which are most popular and profitable.
SELECT 
    st.service_type_id,
    st.type_name AS service_type,
    p.plan_id,
    p.plan_name,
    COUNT(s.subscription_id) AS subscription_count,
    ROUND(AVG(p.monthly_cost), 2) AS average_monthly_cost,
    SUM(p.monthly_cost * 
        CASE 
            WHEN s.end_date IS NULL THEN 
                TIMESTAMPDIFF(MONTH, s.start_date, CURDATE())
            ELSE 
                TIMESTAMPDIFF(MONTH, s.start_date, s.end_date)
        END
    ) AS estimated_total_revenue,
    ROUND(
        COUNT(CASE WHEN s.status = 'Active' THEN 1 ELSE NULL END) / 
        COUNT(s.subscription_id) * 100, 
    2) AS active_rate
FROM 
    ServiceType st
    JOIN Plan p ON st.service_type_id = p.service_type_id
    LEFT JOIN Subscription s ON p.plan_id = s.plan_id
GROUP BY 
    st.service_type_id, st.type_name, p.plan_id, p.plan_name
HAVING 
    subscription_count > 0
ORDER BY 
    estimated_total_revenue DESC;

-- Query 3: Customer Support Efficiency Analysis with Window Functions
-- This query ranks employees based on their support ticket resolution efficiency,
-- using window functions to calculate comparative metrics.
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    COUNT(st.ticket_id) AS tickets_handled,
    ROUND(AVG(
        CASE 
            WHEN st.resolved_date IS NOT NULL 
            THEN TIMESTAMPDIFF(HOUR, st.created_date, st.resolved_date)
            ELSE NULL
        END
    ), 2) AS avg_resolution_hours,
    COUNT(CASE WHEN st.status = 'Resolved' OR st.status = 'Closed' THEN 1 ELSE NULL END) AS resolved_tickets,
    ROUND(
        COUNT(CASE WHEN st.status = 'Resolved' OR st.status = 'Closed' THEN 1 ELSE NULL END) / 
        COUNT(st.ticket_id) * 100,
    2) AS resolution_rate,
    RANK() OVER (
        PARTITION BY d.department_id 
        ORDER BY COUNT(CASE WHEN st.status = 'Resolved' OR st.status = 'Closed' THEN 1 ELSE NULL END) / 
                 COUNT(st.ticket_id) DESC
    ) AS department_rank,
    DENSE_RANK() OVER (
        ORDER BY COUNT(CASE WHEN st.status = 'Resolved' OR st.status = 'Closed' THEN 1 ELSE NULL END) / 
                 COUNT(st.ticket_id) DESC
    ) AS overall_rank
FROM 
    Employee e
    JOIN Department d ON e.department_id = d.department_id
    JOIN Employee_SupportTicket est ON e.employee_id = est.employee_id
    JOIN SupportTicket st ON est.ticket_id = st.ticket_id
GROUP BY 
    e.employee_id, employee_name, d.department_name, d.department_id
HAVING 
    tickets_handled > 0
ORDER BY 
    resolution_rate DESC, avg_resolution_hours ASC;

-- Query 4: Network Infrastructure Performance with Subqueries
-- This query analyzes network infrastructure performance across service areas,
-- using subqueries to calculate related metrics.
SELECT 
    sa.area_id,
    sa.area_name,
    sa.city,
    sa.state,
    sa.coverage_type,
    COUNT(ni.infrastructure_id) AS infrastructure_count,
    (
        SELECT COUNT(DISTINCT c.customer_id)
        FROM Customer_ServiceArea csa
        JOIN Customer c ON csa.customer_id = c.customer_id
        WHERE csa.area_id = sa.area_id
    ) AS customer_count,
    (
        SELECT COUNT(DISTINCT s.subscription_id)
        FROM Customer_ServiceArea csa
        JOIN Customer c ON csa.customer_id = c.customer_id
        JOIN Subscription s ON c.customer_id = s.customer_id
        WHERE csa.area_id = sa.area_id
    ) AS subscription_count,
    ROUND(
        (
            SELECT COUNT(DISTINCT s.subscription_id)
            FROM Customer_ServiceArea csa
            JOIN Customer c ON csa.customer_id = c.customer_id
            JOIN Subscription s ON c.customer_id = s.customer_id
            WHERE csa.area_id = sa.area_id
        ) / 
        NULLIF(COUNT(ni.infrastructure_id), 0),
    2) AS subscriptions_per_infrastructure,
    (
        SELECT COUNT(DISTINCT st.ticket_id)
        FROM Customer_ServiceArea csa
        JOIN Customer c ON csa.customer_id = c.customer_id
        JOIN SupportTicket st ON c.customer_id = st.customer_id
        WHERE csa.area_id = sa.area_id AND st.created_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    ) AS recent_support_tickets
FROM 
    ServiceArea sa
    LEFT JOIN NetworkInfrastructure ni ON sa.area_id = ni.area_id
GROUP BY 
    sa.area_id, sa.area_name, sa.city, sa.state, sa.coverage_type
ORDER BY 
    customer_count DESC;

-- Query 5: Customer Usage Patterns with CASE and Correlated Subqueries
-- This query analyzes customer usage patterns across different subscription types,
-- identifying high-usage customers and potential upsell opportunities.
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    st.type_name AS service_type,
    p.plan_name,
    ROUND(AVG(ur.data_used), 2) AS avg_daily_data_gb,
    ROUND(SUM(ur.data_used), 2) AS total_data_used,
    ROUND(AVG(ur.minutes_used), 2) AS avg_daily_minutes,
    ROUND(AVG(ur.texts_sent), 2) AS avg_daily_texts,
    CASE
        WHEN AVG(ur.data_used) > 2 THEN 'High Data Usage'
        WHEN AVG(ur.data_used) > 1 THEN 'Medium Data Usage'
        ELSE 'Low Data Usage'
    END AS data_usage_category,
    (
        SELECT p2.plan_name
        FROM Plan p2
        WHERE p2.service_type_id = st.service_type_id
        AND p2.monthly_cost > p.monthly_cost
        ORDER BY p2.monthly_cost ASC
        LIMIT 1
    ) AS potential_upgrade_plan,
    CASE
        WHEN AVG(ur.data_used) > 2 AND st.type_name = 'Mobile' THEN 'High Priority Upsell'
        WHEN AVG(ur.data_used) > 1 AND st.type_name = 'Mobile' THEN 'Medium Priority Upsell'
        WHEN AVG(ur.minutes_used) > 100 AND st.type_name = 'Mobile' THEN 'Medium Priority Upsell'
        ELSE 'Low Priority Upsell'
    END AS upsell_opportunity
FROM 
    Customer c
    JOIN Subscription s ON c.customer_id = s.customer_id
    JOIN Plan p ON s.plan_id = p.plan_id
    JOIN ServiceType st ON p.service_type_id = st.service_type_id
    LEFT JOIN UsageRecord ur ON s.subscription_id = ur.subscription_id
WHERE 
    s.status = 'Active'
    AND ur.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY 
    c.customer_id, customer_name, st.type_name, p.plan_name, st.service_type_id, p.monthly_cost
HAVING 
    COUNT(ur.usage_id) > 0
ORDER BY 
    avg_daily_data_gb DESC;
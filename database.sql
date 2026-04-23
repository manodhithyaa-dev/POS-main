drop database if exists salonPro;
create database salonPro;
use salonPro;

create table user_role (
	id int primary key auto_increment,
    name varchar(30) -- ADMIN, BRANCH OWNER
);

create table users (
	id int primary key auto_increment,
    name varchar(30) not null,
    email varchar(30) unique not null,
    phone varchar(30) unique not null,
    role_id int not null,
    isactive bool default(1), -- 1 means active 0 means inactive
--     companyId int not null,
--     branchId int,
    created_at datetime not null,
    updated_at datetime not null,
--     isowner bool default(1) -- 1 means brand owner 0 means franchise owner
--     foreign key(companyId) references company_details(id),
--     foreign key(branchId) references branch_details(id)
	foreign key(role_id) references user_role(id)
);

create table company_details (
	id int primary key auto_increment,
    name varchar(30) not null,
    franchise bool,
    isactive bool default(1), -- 1 means active 0 means inactive
    uid int not null,
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(uid) references users(id)
);

create table branch_details (
	id int primary key auto_increment,
    companyId int not null,
    uid int not null,
    isactive bool default(1), -- 1 means active 0 means inactive
    address_line1 varchar(255) not null,
    address_line2 varchar(255),
    city varchar(100) not null,
    state varchar(100) not null,
    state_code varchar(2) not null,          -- e.g., 33 for Tamil Nadu
    pincode varchar(10) not null,
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(companyId) references company_details(id),
    foreign key(uid) references users(id)
);

create table staff_roles (
	id int primary key auto_increment,
    name varchar(30) -- MANAGER, STYLIST, ETC
);

create table staff (
	id int primary key not null auto_increment,
    name varchar(30) not null,
    phone varchar(30) unique not null,
    email varchar(30) unique not null,
    salary int not null,
    branchId int not null,
    roleId int not null,
    isactive bool default(1), -- 1 means active 0 means inactive
    created_at datetime not null,
	updated_at datetime not null,
    foreign key(branchId) references branch_details(id),
	foreign key(roleId) references staff_roles(id)
);

create table staff_schedule (
	id int primary key auto_increment,
    staff_id int not null,
    start_time datetime not null,
    end_time datetime not null,
    isactive bool default(1), -- 1 means staff schedule active 0 means inactive
    foreign key(staff_id) references staff(id)
);

create table login_users (
	id int primary key not null auto_increment,
    user_id int unique,
    staff_id int unique,
    password varchar(30) not null,
    isactive bool default(1), -- 1 means active 0 means inactive
--     isowner bool default(1), -- 1 means user id 0 means staff id
    foreign key(user_id) references users(id),
    foreign key(staff_id) references staff(id)
);

ALTER TABLE login_users
ADD CONSTRAINT chk_only_one_entity
CHECK (
    (user_id IS NOT NULL AND staff_id IS NULL) OR
    (user_id IS NULL AND staff_id IS NOT NULL)
);

create table forgot_pass (
	id int primary key auto_increment,
    user_id int unique,
    staff_id int unique,
    otp varchar(30) not null,
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(user_id) references users(id),
    foreign key(staff_id) references staff(id)
);

create table login_log (
	id int primary key not null auto_increment,
    user_id int,
    staff_id int,
--     isowner bool not null,
    created_at datetime not null,
    foreign key(user_id) references users(id),
    foreign key(staff_id) references staff(id)
);

CREATE TABLE gst_business_details (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bussiness_id int not null,
    legal_name VARCHAR(255) NOT NULL,        -- As per GST certificate
    trade_name VARCHAR(255),                 -- Business name used publicly
    gstin VARCHAR(15) NOT NULL UNIQUE,       -- GST Identification Number
    pan VARCHAR(10) NOT NULL,                -- Extracted from GSTIN (optional but useful)
    gst_registration_type ENUM(
        'REGULAR',
        'COMPOSITION',
        'UNREGISTERED'
    ) NOT NULL DEFAULT 'REGULAR',
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    state_code VARCHAR(2) NOT NULL,          -- e.g., 33 for Tamil Nadu
    pincode VARCHAR(10) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(255),
    business_type ENUM(
        'PROPRIETORSHIP',
        'PARTNERSHIP',
        'LLP',
        'PRIVATE_LIMITED',
        'PUBLIC_LIMITED',
        'OTHER'
    ),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    foreign key(bussiness_id) references branch_details(id)
);

create table customer_sources (
	id int primary key  auto_increment,
    name varchar(30) not null
);

create table customers (
	id int primary key auto_increment,
    name varchar(30) not null,
    phone varchar(30) unique not null,
    email varchar(30) unique not null,
    branchId int not null,
    sourceId int not null,
    isactive bool default(1), -- 1 means active 0 means inactive
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(branchId) references branch_details(id),
    foreign key(sourceId) references customer_sources(id)
);

create table customer_wallet (
	id int primary key auto_increment,
	cust_id int not null,
	balance int not null,
    check(balance >= 0),
    foreign key(cust_id) references customers(id)
);

create table customer_wallet_log (
	id int primary key auto_increment,
    walletId int not null,
    amt int not null,
    iswithdrawn bool default(0), -- 0 means deposit 1 means withdrawal
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(walletId) references customer_wallet(id)
);

create table customer_feedback (
	id int primary key auto_increment,
    cust_id int not null,
    branch_id int not null,
    description varchar(30),
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(cust_id) references customers(id),
    foreign key(branch_id) references branch_details(id)
);

create table services_category (
	id int primary key auto_increment,
    name varchar(30) not null
);

create table services (
	id int primary key auto_increment,
    name varchar(30) not null,
    price int not null,
    description varchar(100) not null,
    duration varchar(30) not null,
    category int not null,
    branchId int not null,
    created_at datetime not null,
    updated_at datetime not null,
    check(price >= 0),
    foreign key(category) references services_category(id),
    foreign key(branchId) references branch_details(id)
);

create table product_category (
	id int primary key auto_increment,
    name varchar(30) not null
);

create table vendors ( -- incomplete table (need to add more columns/attributes)
	id int primary key auto_increment,
    name varchar(30) not null
);

create table products (
	id int primary key auto_increment,
    name varchar(30) not null,
    price int not null,
    description varchar(100) not null,
    category int not null,
    branchId int not null,
    qty int not null,
    vendorId int not null,
    created_at datetime not null,
    updated_at datetime not null,
    check(price >= 0),
    foreign key(category) references product_category(id),
    foreign key(branchId) references branch_details(id),
    foreign key(vendorId) references vendors(id)
);

create table sales (
	id int primary key auto_increment,
    cust_id int not null,
    branchId int not null,
    amt int not null,
	created_at datetime not null,
    updated_at datetime not null,
    check(amt >= 0),
    foreign key(cust_id) references customers(id),
    foreign key(branchId) references branch_details(id)
);

create table sales_history ( -- customer side (not owner side)
	id int primary key auto_increment,
    orderId int not null,
    item_name varchar(30),
    isService bool default(1), -- 1 means service 0 means product,
    serviceId int,
    productId int,
    created_at datetime not null,
    updated_at datetime not null,
    foreign key(orderId) references sales(id),
    foreign key(serviceId) references services(id),
    foreign key(productId) references products(id)
);

create table payment_plans (
	id int primary key auto_increment,
    name varchar(30) not null,
    description varchar(30) not null,
    price int not null,
    validity varchar(30) not null,
    discount int not null, -- in percentage (eg. 50% means input is 50)
    isdiscount bool default(0), -- 0 means no discount 1 means discount
    created_at datetime not null,
    updated_at datetime not null,
    check(price >= 0)
);

create table payment_history (
	id int primary key auto_increment,
    planId int not null,
    userId int not null,
    created_at datetime not null,
    updated_at datetime not null,
    valid_till datetime not null,
    foreign key(planId) references payment_plans(id),
    foreign key(userId) references users(id)
);

create table appointment_sources (
	id int primary key auto_increment,
    name varchar(30) not null
);

create table appointment (
	id int primary key auto_increment,
    branchId int not null,
    cust_id int not null,
    sourceId int not null,
    foreign key(branchId) references branch_details(id),
    foreign key(cust_id) references customers(id),
    foreign key(sourceId) references appointment_sources(id)
);

create table appointment_details (
	id int primary key auto_increment,
    appointmentId int not null,
    staff_id int not null,
    service_id int not null,
    foreign key(appointmentId) references appointment(id),
    foreign key(staff_id) references staff(id),
    foreign key(service_id) references services(id)
);

show tables;

-- will implement procedures, views, cursors, triggers, transactions later
use salonPro;

create or replace view login_info as
select 
	j.id, 
	j.isactive, 
    coalesce(u.name, s.name) as name, 
    coalesce(u.email, s.email) as email,
    j.password,
	case 
		when j.user_id is not null then 'USER'
        else 'STAFF'
	end as account_type,
    coalesce (ur.name, sr.name) as role_name
from login_users j
left join users u on u.id = j.user_id
left join staff s on s.id = j.staff_id	
left join user_role ur on ur.id = u.role_id
left join staff_roles sr on sr.id = s.roleId
where j.isactive is true;

-- drop view login_info;

select * from login_info 
where email = "admin@salon.com"
and password = "admin123";

-- delimiter //
-- create or update procedure update_inventory()

-- delimiter ;


-- Dummy Data
USE salonPro;

-- =============================
-- USER ROLES
-- =============================
INSERT INTO user_role (name) VALUES
('ADMIN'),
('BRANCH_OWNER');

-- =============================
-- USERS
-- =============================
INSERT INTO users VALUES
(1,'Admin','admin@salon.com','9999999991',1,1,NOW(),NOW()),
(2,'Owner Ravi','owner@salon.com','9999999992',2,1,NOW(),NOW()),
(3,'Inactive Owner','inactive@salon.com','9999999993',2,0,NOW(),NOW());

-- =============================
-- COMPANY
-- =============================
INSERT INTO company_details VALUES
(1,'SalonPro Pvt Ltd',1,1,2,NOW(),NOW()),
(2,'Closed Salon',0,0,2,NOW(),NOW());

-- =============================
-- BRANCHES
-- =============================
INSERT INTO branch_details VALUES
(1,1,2,1,'Anna Nagar','Near Metro','Chennai','Tamil Nadu','33','600040',NOW(),NOW()),
(2,1,2,0,'T Nagar','Busy Area','Chennai','Tamil Nadu','33','600017',NOW(),NOW()),
(3,2,2,1,'Coimbatore Center',NULL,'Coimbatore','Tamil Nadu','33','641001',NOW(),NOW());

-- =============================
-- STAFF ROLES
-- =============================
INSERT INTO staff_roles VALUES
(1,'MANAGER'),
(2,'STYLIST');

-- =============================
-- STAFF
-- =============================
INSERT INTO staff VALUES
(1,'Karthik','8888888881','karthik@salon.com',30000,1,1,1,NOW(),NOW()),
(2,'Arun','8888888882','arun@salon.com',20000,1,2,1,NOW(),NOW()),
(3,'Inactive Staff','8888888883','inactive@salon.com',15000,1,2,0,NOW(),NOW()),
(4,'CBE Stylist','8888888884','cbe@salon.com',22000,3,2,1,NOW(),NOW());

-- =============================
-- STAFF SCHEDULE
-- =============================
INSERT INTO staff_schedule VALUES
(1,1,NOW(),DATE_ADD(NOW(),INTERVAL 8 HOUR),1),
(2,1,NOW(),DATE_ADD(NOW(),INTERVAL 4 HOUR),0),
(3,2,NOW(),DATE_ADD(NOW(),INTERVAL 6 HOUR),1);

-- =============================
-- LOGIN USERS
-- =============================
INSERT INTO login_users (user_id,password,isactive) VALUES
(1,'admin123',1),
(2,'owner123',0);

INSERT INTO login_users (staff_id,password,isactive) VALUES
(1,'manager123',1),
(2,'stylist123',1);

-- =============================
-- FORGOT PASSWORD
-- =============================
INSERT INTO forgot_pass (user_id,otp,created_at,updated_at) VALUES
(1,'123456',NOW(),NOW());

INSERT INTO forgot_pass (staff_id,otp,created_at,updated_at) VALUES
(1,'654321',NOW(),NOW());

-- =============================
-- LOGIN LOG
-- =============================
INSERT INTO login_log (user_id,created_at) VALUES
(1,NOW()),(2,NOW());

INSERT INTO login_log (staff_id,created_at) VALUES
(1,NOW()),(2,NOW());

-- =============================
-- GST BUSINESS DETAILS
-- =============================
INSERT INTO gst_business_details 
(bussiness_id,legal_name,trade_name,gstin,pan,gst_registration_type,address_line1,city,state,state_code,pincode,phone,email,business_type,is_active)
VALUES
(1,'SalonPro Legal','SalonPro','33ABCDE1234F1Z5','ABCDE1234F','REGULAR','Anna Nagar','Chennai','Tamil Nadu','33','600040','9999999999','gst@salon.com','PRIVATE_LIMITED',1),
(3,'SalonPro CBE','SalonPro CBE','33ABCDE1234F1Z6','ABCDE1234F','COMPOSITION','CBE Road','Coimbatore','Tamil Nadu','33','641001','8888888888','cbe@salon.com','PROPRIETORSHIP',0);

-- =============================
-- CUSTOMER SOURCES
-- =============================
INSERT INTO customer_sources VALUES
(1,'Walk-in'),
(2,'Instagram'),
(3,'Referral');

-- =============================
-- CUSTOMERS
-- =============================
INSERT INTO customers VALUES
(1,'Rahul','7777777771','rahul@gmail.com',1,1,1,NOW(),NOW()),
(2,'Sneha','7777777772','sneha@gmail.com',1,2,1,NOW(),NOW()),
(3,'Inactive Cust','7777777773','inactive@gmail.com',1,3,0,NOW(),NOW()),
(4,'CBE Customer','7777777774','cbe@gmail.com',3,2,1,NOW(),NOW());

-- =============================
-- WALLET
-- =============================
INSERT INTO customer_wallet VALUES
(1,1,500),
(2,2,1000),
(3,3,0),
(4,4,200);

-- =============================
-- WALLET LOG
-- =============================
INSERT INTO customer_wallet_log VALUES
(1,1,500,0,NOW(),NOW()),
(2,2,1000,0,NOW(),NOW()),
(3,4,100,1,NOW(),NOW());

-- =============================
-- FEEDBACK
-- =============================
INSERT INTO customer_feedback VALUES
(1,1,1,'Great service',NOW(),NOW()),
(2,2,1,'Average',NOW(),NOW()),
(3,4,3,'Excellent',NOW(),NOW());

-- =============================
-- SERVICE CATEGORY
-- =============================
INSERT INTO services_category VALUES
(1,'Hair'),
(2,'Skin');

-- =============================
-- SERVICES
-- =============================
INSERT INTO services VALUES
(1,'Hair Cut',300,'Basic haircut','30 mins',1,1,NOW(),NOW()),
(2,'Facial',800,'Skin treatment','60 mins',2,1,NOW(),NOW()),
(3,'Free Consultation',0,'Promo','15 mins',1,1,NOW(),NOW());

-- =============================
-- PRODUCT CATEGORY
-- =============================
INSERT INTO product_category VALUES
(1,'Hair Products');

-- =============================
-- VENDORS
-- =============================
INSERT INTO vendors VALUES
(1,'Loreal'),
(2,'Local Supplier');

-- =============================
-- PRODUCTS
-- =============================
INSERT INTO products VALUES
(1,'Shampoo',250,'Hair shampoo',1,1,50,1,NOW(),NOW()),
(2,'Hair Oil',300,'Oil',1,1,0,2,NOW(),NOW());

-- =============================
-- SALES
-- =============================
INSERT INTO sales VALUES
(1,1,1,550,NOW(),NOW()),
(2,2,1,0,NOW(),NOW()),
(3,4,3,5000,NOW(),NOW());

-- =============================
-- SALES HISTORY
-- =============================
INSERT INTO sales_history VALUES
(1,1,'Hair Cut',1,1,NULL,NOW(),NOW()),
(2,1,'Shampoo',0,NULL,1,NOW(),NOW()),
(3,3,'Hair Oil',0,NULL,2,NOW(),NOW());

-- =============================
-- PAYMENT PLANS
-- =============================
INSERT INTO payment_plans VALUES
(1,'Basic','Monthly',999,'30 days',10,1,NOW(),NOW()),
(2,'No Discount','Basic',500,'15 days',0,0,NOW(),NOW());

-- =============================
-- PAYMENT HISTORY
-- =============================
INSERT INTO payment_history VALUES
(1,1,2,NOW(),NOW(),DATE_ADD(NOW(),INTERVAL 30 DAY)),
(2,2,2,NOW(),NOW(),DATE_SUB(NOW(),INTERVAL 1 DAY));

-- =============================
-- APPOINTMENT SOURCES
-- =============================
INSERT INTO appointment_sources VALUES
(1,'App'),
(2,'Call');

-- =============================
-- APPOINTMENTS
-- =============================
INSERT INTO appointment VALUES
(1,1,1,1),
(2,1,2,2),
(3,3,4,1);

-- =============================
-- APPOINTMENT DETAILS
-- =============================
INSERT INTO appointment_details VALUES
(1,1,1,1),
(2,2,1,2),
(3,3,4,1);

-- Quick Check of data insertion
SELECT * FROM users;
SELECT * FROM branch_details;
SELECT * FROM staff;
SELECT * FROM customers;
SELECT * FROM sales;
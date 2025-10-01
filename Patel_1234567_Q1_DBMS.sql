-- ----------------------------------------------------------------------
-- ASSIGNMENT QUESTION 1: COMPLETE DATABASE MANAGEMENT SYSTEM
-- USE CASE: E-COMMERCE STORE
-- DATABASE NAME: EcommerceDB
-- ----------------------------------------------------------------------

-- 1. CREATE DATABASE
-- -------------------
CREATE DATABASE IF NOT EXISTS EcommerceDB;
USE EcommerceDB;

-- 2. CREATE TABLES AND CONSTRAINTS
-- ---------------------------------

-- Table: Categories
-- Description: Stores distinct product categories.
-- Relationships: One-to-Many with Products.
CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_description TEXT,
    -- Constraints
    PRIMARY KEY (category_id)
);

-- Table: Products
-- Description: Stores information about individual products.
-- Relationships: Many-to-One with Categories; One-to-Many with Order_Items.
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT,
    category_id INT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    sku VARCHAR(50) UNIQUE, -- Stock Keeping Unit: Unique identifier for the product
    description TEXT,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    -- Constraints
    PRIMARY KEY (product_id),
    UNIQUE (product_name), -- Product names should ideally be unique or unique per category
    -- Foreign Key: Links Product to its Category
    FOREIGN KEY (category_id)
        REFERENCES Categories (category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT -- Prevents deleting a category if products are still assigned to it
);

-- Table: Customers
-- Description: Stores customer personal and contact information.
-- Relationships: One-to-Many with Orders.
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE, -- Email must be unique for login
    phone_number VARCHAR(20) UNIQUE,
    address_line1 VARCHAR(255),
    city VARCHAR(100),
    country VARCHAR(100),
    -- Constraints
    PRIMARY KEY (customer_id),
    UNIQUE (phone_number)
);

-- Table: Orders
-- Description: Stores the header information for customer orders.
-- Relationships: Many-to-One with Customers; One-to-Many with Order_Items.
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0),
    order_status ENUM('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled') NOT NULL DEFAULT 'Pending',
    -- Constraints
    PRIMARY KEY (order_id),
    -- Foreign Key: Links Order to the Customer who placed it
    FOREIGN KEY (customer_id)
        REFERENCES Customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT -- Prevents deleting a customer if they have existing orders
);

-- Table: Order_Items
-- Description: Junction table to represent the Many-to-Many relationship between Orders and Products.
--              Stores the specific products included in an order and their quantity/price at the time of order.
-- Relationships: Many-to-One with Orders; Many-to-One with Products.
CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL, -- Price at the time the order was placed
    -- Constraints
    PRIMARY KEY (order_item_id), -- Primary Key for the Order Item line
    -- Composite Unique Key: Ensures a product appears only once per order
    UNIQUE KEY (order_id, product_id),
    -- Foreign Key: Links item to its Order
    FOREIGN KEY (order_id)
        REFERENCES Orders (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE, -- If an Order is deleted, its items are also deleted
    -- Foreign Key: Links item to the Product purchased
    FOREIGN KEY (product_id)
        REFERENCES Products (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT -- Prevents deleting a product if it exists in any order history
);

-- Optional: Create an index on frequently searched columns
CREATE INDEX idx_product_name ON Products (product_name);
CREATE INDEX idx_customer_email ON Customers (email);
CREATE INDEX idx_order_date ON Orders (order_date);

-- END OF SQL SCRIPT
-- -------------------
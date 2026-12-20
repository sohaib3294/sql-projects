-- Ecommerce SQL Queries
CREATE TABLE customers (id INT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(100), city VARCHAR(50));
CREATE TABLE orders (id INT PRIMARY KEY AUTO_INCREMENT, customer_id INT, amount DECIMAL(10,2), status VARCHAR(20), created_at DATE, FOREIGN KEY (customer_id) REFERENCES customers(id));
-- Total revenue
SELECT SUM(amount) AS revenue FROM orders WHERE status='completed';
-- Top 5 customers by spending
SELECT c.name, SUM(o.amount) AS spent FROM customers c JOIN orders o ON o.customer_id=c.id GROUP BY c.name ORDER BY spent DESC LIMIT 5;
-- Monthly revenue
SELECT MONTH(created_at) AS month, SUM(amount) AS revenue FROM orders GROUP BY MONTH(created_at);
-- Customers who never ordered
SELECT c.name FROM customers c LEFT JOIN orders o ON o.customer_id=c.id WHERE o.id IS NULL;

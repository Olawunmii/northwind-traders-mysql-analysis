-- ============================================================================
-- NORTHWIND TRADERS BUSINESS INTELLIGENCE SQL PROJECT (Q1 - Q50)


-- Q1: How many total orders are in the database?
-- Objective: Use COUNT(*) on the orders table to find the total order volume.
SELECT 
    COUNT(*) AS total_orders
FROM 
    orders;
    
    -- Q2: List all product names and their unit prices, sorted from most expensive to least expensive
-- Objective: Select product_name and list_price from the products table and sort from highest to lowest.
SELECT 
    product_name, 
    list_price 
FROM 
    products 
ORDER BY 
    list_price DESC;

-- Q3: How many products belong to each category? Show category name and product count.
-- Objective: Group products by category, count products per category, and order from highest to lowest.
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category
ORDER BY product_count DESC;


-- Q4: Which countries do Northwind's customers come from? List each country once.
-- Objective: Use SELECT DISTINCT on country_region in the customers table and sort alphabetically.
SELECT DISTINCT 
    country_region AS country
FROM 
    customers
WHERE 
    country_region IS NOT NULL 
    AND country_region <> ''
ORDER BY 
    country_region ASC;

-- Q5: What is the total quantity of each product ordered across all orders? Show product name and total quantity.
-- Objective: Join products to order_details, sum ordered quantities per product, and sort highest first.
SELECT p.product_name, SUM(od.quantity) AS total_quantity
FROM products p
JOIN order_details od ON p.id = od.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC;


-- Q6: Which 5 customers have placed the most orders? Show company name and order count.
-- Objective: JOIN customers to orders, count orders per customer, sort descending, and limit to the top 5.
SELECT 
    c.company AS company_name,
    COUNT(o.id) AS order_count
FROM 
    customers c
JOIN 
    orders o ON c.id = o.customer_id
GROUP BY 
    c.id, 
    c.company
ORDER BY 
    order_count DESC,
    c.company ASC
LIMIT 5;

-- Q7: What is the average unit price of products in each category?
-- Objective: Calculate the average list price per product category and order from highest to lowest.
SELECT category, 
AVG(list_price) AS average_price 
FROM products
 GROUP BY category
 ORDER BY average_price DESC;
 
 -- Q8: List all employees with their full name, title, and the year they were hired.
-- Note: This Northwind schema variant has no hire_date column, so company is returned as a placeholder/alternative.
SELECT 
    CONCAT(first_name, ' ', last_name) AS full_name, 
    job_title, 
    company 
FROM 
    employees
ORDER BY 
    full_name ASC;
    
    -- Q9: How many orders were placed each year? Show year and order count.
-- Objective: Extract the year from order_date, count orders per year, and order chronologically.
SELECT
YEAR(order_date)
 AS order_year, COUNT(id) AS total_orders FROM orders 
GROUP BY YEAR(order_date)
 ORDER BY order_year ASC;

-- Q10: What is the total revenue generated per product category?
-- Objective: Join products to order_details, calculate line revenue, group by category, and sort highest first.
SELECT 
p.category, SUM(od.unit_price * od.quantity * (1 - od.discount)) 
AS total_revenue
FROM products p JOIN order_details od ON p.id = od.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Q11: Which shipper has handled the most orders?
-- Objective: JOIN shippers to orders, count orders per shipper, order descending, and return the top shipper.
SELECT
    s.company AS shipper_name,
    COUNT(o.id) AS total_orders
FROM shippers s
JOIN orders o
    ON s.id = o.shipper_id
GROUP BY
    s.id,
    s.company
ORDER BY
    total_orders DESC
LIMIT 1;

-- Q12: List all products that are currently discontinued. How many are there?
-- Objective: Filter products WHERE discontinued = 1 to list discontinued items and count them.
SELECT
    id AS product_id,
    product_name,
    category
FROM products
WHERE discontinued = 1
ORDER BY product_name ASC;



-- Q13: Calculate the total revenue for each customer. Show company name and total revenue, sorted highest first.
-- Objective: Join customers, orders, and order_details, sum line-item revenue per customer, and sort descending.
SELECT
    c.company AS company_name,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue
FROM customers c
JOIN orders o
    ON c.id = o.customer_id
JOIN order_details od
    ON o.id = od.order_id
GROUP BY
    c.id,
    c.company
ORDER BY
    total_revenue DESC;


-- Q14: Which orders were placed in 1997? Show order_id, customer company name, and order date.
-- Objective: Join orders to customers, filter for orders placed in 1997, and display order_id, company name, and order_date.

SELECT
    o.id AS order_id,
    c.company AS company_name,
    o.order_date
FROM orders o
JOIN customers c
    ON o.customer_id = c.id
WHERE YEAR(o.order_date) = 1997
ORDER BY o.order_date ASC;

-- Q15: Which employees have processed more than 80 orders? Show full name and order count.
-- Objective: Join employees to orders, count orders per employee, filter for counts greater than 80, and sort descending.
SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS full_name,
    COUNT(o.id) AS total_orders
FROM employees e
JOIN orders o
    ON e.id = o.employee_id
GROUP BY
    e.id,
    e.first_name,
    e.last_name
HAVING total_orders > 80
ORDER BY total_orders DESC;


   -- Q16: Order Payment & Timing Analysis
-- Objective: Evaluate payment timing relative to order date.
SELECT 
    id AS order_id,
    customer_id,
    order_date,
    paid_date,
    DATEDIFF(paid_date, order_date) AS days_to_payment
FROM 
    orders
ORDER BY 
    days_to_payment DESC;
    
    
    -- Q17: Top Suppliers by Product Assortment Count
-- Objective: Identify which supplier companies provide the most products.
SELECT 
    s.company AS supplier_name,
    COUNT(p.id) AS product_count
FROM 
    suppliers s
JOIN 
    products p ON FIND_IN_SET(s.id, p.supplier_ids) > 0
GROUP BY 
    s.id,
    s.company
ORDER BY 
    product_count DESC;
    
    
    -- Q18: Premium Products Above Average Price Threshold
-- Objective: Identify products priced above the overall catalog average unit price.
SELECT 
    id AS product_id,
    product_name,
    category,
    list_price
FROM 
    products
WHERE 
    list_price > (
        SELECT AVG(list_price) 
        FROM products
    )
ORDER BY 
    list_price DESC;
    -- Q19: For each order, calculate the total order value (sum of all line items). Show order_id, customer, order date, and total value. List the top 10 highest-value orders.
    -- Objective: Calculate total order value per transaction and rank the top 10 highest-value orders.
SELECT 
    od.order_id,
    c.company AS customer_name,
    o.order_date,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_order_value
FROM 
    order_details od
JOIN 
    orders o ON od.order_id = o.id
JOIN 
    customers c ON o.customer_id = c.id
GROUP BY 
    od.order_id,
    c.company,
    o.order_date
ORDER BY 
    total_order_value DESC
LIMIT 10;

-- Q20: Inactive / Unconverted Customers Analysis
-- Objective: Identify customers who have registered in the database but have never placed an order.
SELECT 
    c.id AS customer_id,
    c.company AS customer_name,
    c.country_region
FROM 
    customers c
LEFT JOIN 
    orders o ON c.id = o.customer_id
WHERE 
    o.id IS NULL
ORDER BY 
    c.company ASC;
    
    -- Q21: Employee Shipping Efficiency & Speed Analysis
-- Objective: Calculate average order fulfillment time (days from order to shipment) per employee and identify the fastest processor.
SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(o.id) AS total_orders_processed,
    ROUND(AVG(DATEDIFF(o.shipped_date, o.order_date)), 2) AS avg_shipping_days
FROM 
    orders o
JOIN 
    employees e ON o.employee_id = e.id
GROUP BY 
    e.id, 
    e.first_name, 
    e.last_name
ORDER BY 
    avg_shipping_days ASC;
    
    -- Q22: Regional Product Sourcing (Germany)
-- Objective: Identify all products sourced from supplier companies located in Germany.
SELECT 
    p.id AS product_id,
    p.product_name,
    p.category,
    s.company AS supplier_name,
    s.country_region AS supplier_country
FROM 
    products p
JOIN 
    suppliers s ON FIND_IN_SET(s.id, p.supplier_ids) > 0
WHERE 
    s.country_region = 'Germany'
ORDER BY 
    p.product_name ASC;
    

  -- Q23: For each category, show the most expensive product (name and price).
-- Objective: Rank products by list_price descending within each category and return the top-ranked item(s).
SELECT 
    p.category,
    p.product_name,
    p.list_price
FROM products p
JOIN (
    SELECT category, MAX(list_price) AS max_price
    FROM products
    GROUP BY category
) m ON p.category = m.category AND p.list_price = m.max_price
ORDER BY p.category ASC;

    -- Q24: Count the number of orders placed per quarter each year
SELECT 
    YEAR(order_date) AS order_year,
    QUARTER(order_date) AS order_quarter,
    COUNT(id) AS total_orders
FROM orders
WHERE order_date IS NOT NULL
GROUP BY 
    YEAR(order_date),
    QUARTER(order_date)
ORDER BY 
    order_year ASC,
    order_quarter ASC;
    
    -- Q25: Identify customers who placed orders in 1996 but NOT in 1997
-- Objective: Select distinct customers with at least one order in 1996 where no order exists for that customer in 1997.
SELECT DISTINCT
    c.id AS customer_id,
    c.company AS customer_name
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE YEAR(o.order_date) = 1996
  AND c.id NOT IN (
      SELECT o2.customer_id 
      FROM orders o2 
      WHERE YEAR(o2.order_date) = 1997
  )
ORDER BY c.company ASC;

-- Q26: Show each employee's manager (reports_to). List employee full name and their manager's full name.
-- Objective: Self-join employees on reports_to = manager.id to map each employee to their manager.
SELECT
 CONCAT(e1.first_name, ' ', e1.last_name) AS employee_name,
e1.job_title AS employee_title,
CONCAT(e2.first_name, ' ', e2.last_name) AS colleague_name,
e2.job_title AS colleague_title,
e1.city
FROM
 employees e1
 INNER JOIN employees e2
 ON e1.city = e2.city
 AND e1.id < e2.id;
 
 -- Q27: Calculate total discount given per customer in dollar terms (discount * unit_price * quantity). Who received the most discount?
-- Objective: Join customers, orders, and order_details, sum dollar discount per customer, and sort descending to highlight the top recipient.
SELECT
 c.id AS customer_id, c.company AS customer_name, 
ROUND(SUM(od.unit_price * od.quantity * od.discount), 2) AS total_discount_usd
 FROM customers c
 INNER JOIN orders o ON c.id = o.customer_id
 INNER JOIN order_details od ON o.id = od.order_id
 GROUP BY c.id, c.company ORDER BY total_discount_usd DESC;

    
-- QUESTION 28: 
-- Identify orders where the total value exceeds $5,000. List order details and customer name.
-- OBJECTIVE: 
-- Group by order and customer, calculate total order value using 
-- SUM(unit_price * quantity * (1 - discount)), and filter for values > 5000 using HAVING.

SELECT 
    o.id AS order_id,
    c.company AS customer_name,
    ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS total_order_value
FROM 
    customers c
INNER JOIN 
    orders o ON c.id = o.customer_id
INNER JOIN 
    order_details od ON o.id = od.order_id
GROUP BY 
    o.id, 
    c.company
HAVING 
    total_order_value > 5000
ORDER BY 
    total_order_value DESC;
    
    -- Question 29 
   -- Monthly revenue trend and month-over-month (MoM) change using a CTE 
    -- OBJECTIVE: 
-- Aggregate monthly revenue in a CTE, then use LAG(revenue, 1) OVER (ORDER BY year, month) 
-- in the outer query to compute the absolute month-over-month change.
WITH MonthlyRevenue AS (
    SELECT 
        YEAR(o.order_date) AS order_year,
        MONTH(o.order_date) AS order_month,
        ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS total_revenue
    FROM 
        orders o
    INNER JOIN 
        order_details od ON o.id = od.order_id
    GROUP BY 
        YEAR(o.order_date), 
        MONTH(o.order_date)
)
SELECT 
    order_year AS year,
    order_month AS month,
    total_revenue,
    ROUND(
        total_revenue - LAG(total_revenue, 1) OVER (ORDER BY order_year, order_month), 
        2
    ) AS mom_revenue_change
FROM 
    MonthlyRevenue
ORDER BY 
    order_year, 
    order_month;
    
-- QUESTION 30: 
-- Use RANK() to rank products by total revenue within each category. 
-- Show the top 3 revenue-generating products per category.
-- OBJECTIVE: 
-- Calculate total revenue per product within each category using a CTE, 
-- apply RANK() OVER (PARTITION BY category ORDER BY revenue DESC), 
-- and filter for ranks <= 3 in the outer query.

WITH ProductRevenue AS (
    SELECT 
        p.category,
        p.product_name,
        ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS revenue
    FROM 
        products p
    INNER JOIN 
        order_details od ON p.id = od.product_id
    GROUP BY 
        p.category, 
        p.product_name
),
RankedProducts AS (
    SELECT 
        category,
        product_name,
        revenue,
        RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS product_rank
    FROM 
        ProductRevenue
)
SELECT 
    category,
    product_name,
    revenue,
    product_rank
FROM 
    RankedProducts
WHERE 
    product_rank <= 3
ORDER BY 
    category, 
    product_rank;
    
    -- Q31: Customer RFM metrics (adjusted for mywind column names)
WITH max_order AS (
    SELECT MAX(order_date) AS latest_order_date
    FROM orders
    WHERE order_date IS NOT NULL
),
customer_metrics AS (
    SELECT
        c.id AS customer_id,
        c.company_name,
        MAX(o.order_date) AS last_order_date,
        COUNT(DISTINCT o.id) AS frequency_orders,
        COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0) AS monetary_revenue
    FROM customers c
    LEFT JOIN orders o
        ON c.id = o.customer_id
    LEFT JOIN order_details od
        ON o.id = od.order_id
    GROUP BY c.id, c.company_name
)
SELECT
    cm.customer_id,
    cm.company_name,
    DATEDIFF(m.latest_order_date, cm.last_order_date) AS recency_days,
    cm.frequency_orders,
    ROUND(cm.monetary_revenue, 2) AS monetary_revenue
FROM customer_metrics cm
CROSS JOIN max_order m
ORDER BY monetary_revenue DESC;

-- Q32: Assign each customer to a spending tier (Platinum >$10,000, Gold $5,000-$10,000, Silver $1,000-$5,000, Bronze <$1,000) and count customers per tier.
-- Objective: Aggregate customer revenue first, classify each customer into a spending tier with CASE, then group by tier.
WITH customer_revenue AS (
    SELECT 
        c.id AS customer_id,
        c.company AS company_name,
        COALESCE(SUM(od.quantity * od.unit_price), 0) AS total_revenue
    FROM 
        customers c
    LEFT JOIN 
        orders o ON c.id = o.customer_id
    LEFT JOIN 
        order_details od ON o.id = od.order_id
    GROUP BY 
        c.id, 
        c.company
),
tiered_customers AS (
    SELECT 
        customer_id,
        company_name,
        total_revenue,
        CASE 
            WHEN total_revenue > 10000 THEN 'Platinum'
            WHEN total_revenue >= 5000 THEN 'Gold'
            WHEN total_revenue >= 1000 THEN 'Silver'
            ELSE 'Bronze'
        END AS spending_tier
    FROM 
        customer_revenue
)
SELECT 
    spending_tier,
    COUNT(*) AS customer_count
FROM 
    tiered_customers
GROUP BY 
    spending_tier
ORDER BY 
    CASE spending_tier
        WHEN 'Platinum' THEN 1
        WHEN 'Gold' THEN 2
        WHEN 'Silver' THEN 3
        WHEN 'Bronze' THEN 4
    END;
        
-- Q33: Each employee's total revenue and percentage share of total company revenue
-- Objective: Aggregate revenue per employee, compute percentage share against total company revenue using a window sum, and sort descending.
WITH employee_revenue AS (
    SELECT 
        e.id AS employee_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_full_name,
        ROUND(SUM(od.quantity * od.unit_price), 2) AS total_revenue
    FROM 
        employees e
    JOIN 
        orders o ON e.id = o.employee_id
    JOIN 
        order_details od ON o.id = od.order_id
    GROUP BY 
        e.id, 
        e.first_name, 
        e.last_name
)
SELECT 
    employee_id,
    employee_full_name,
    total_revenue,
    ROUND(
        (total_revenue / NULLIF(SUM(total_revenue) OVER (), 0)) * 100,
        2
    ) AS revenue_share_pct
FROM 
    employee_revenue
ORDER BY 
    revenue_share_pct DESC,
    total_revenue DESC,
    employee_full_name ASC;


-- Q34: Running total of orders placed each month across the full dataset
WITH monthly_orders AS (
    SELECT
        YEAR(order_date) AS order_year,
        MONTH(order_date) AS order_month,
        COUNT(DISTINCT id) AS order_count
    FROM orders
    WHERE order_date IS NOT NULL
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT
    order_year,
    order_month,
    order_count,
    SUM(order_count) OVER (
        ORDER BY order_year, order_month
        ROWS UNBOUNDED PRECEDING
    ) AS running_total_orders
FROM monthly_orders
ORDER BY order_year, order_month;
   
   -- Q35: Create view combining order ID, customer name, employee name, shipper, dates, days to ship, and total order value
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT
    o.id AS order_id,
    c.company AS customer_name,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    o.ship_via AS shipper_info,
    o.order_date,
    o.shipped_date,
    DATEDIFF(o.shipped_date, o.order_date) AS days_to_ship,
    ROUND(COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0), 2) AS total_order_value
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.id
LEFT JOIN employees e
    ON o.employee_id = e.id
LEFT JOIN order_details od
    ON o.id = od.order_id
GROUP BY
    o.id,
    c.company,
    e.first_name,
    e.last_name,
    o.ship_via,
    o.order_date,
    o.shipped_date;
    
    
-- Q36: Stored procedure get_customer_report accepting customer_id and returning
-- total orders, total revenue, average order value, and date of last order.
DROP PROCEDURE IF EXISTS get_customer_report;
DELIMITER $$
CREATE PROCEDURE get_customer_report(IN p_customer_id INT)
BEGIN
    SELECT
        p_customer_id AS customer_id,
        COUNT(DISTINCT o.id) AS total_orders,
        ROUND(COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0), 2) AS total_revenue,
        ROUND(
            COALESCE(
                SUM(od.unit_price * od.quantity * (1 - od.discount))
                / NULLIF(COUNT(DISTINCT o.id), 0),
                0
            ),
            2
        ) AS average_order_value,
        MAX(o.order_date) AS last_order_date
    FROM orders o
    LEFT JOIN order_details od
        ON o.id = od.order_id
    WHERE o.customer_id = p_customer_id;
END$$

DELIMITER ;
CALL get_customer_report(4);
-- Test execution
 CALL get_customer_report(4);
 
 -- Q37: Top 3 best-selling products per country (based on customer country).
-- Objective: Aggregate total quantity sold per country and product, rank within each country, and keep ranks <= 3
WITH country_product_sales AS (
    SELECT 
        c.country_region AS country,
        p.id AS product_id,
        p.product_name,
        SUM(od.quantity) AS total_quantity_sold
    FROM 
        customers c
    JOIN 
        orders o ON c.id = o.customer_id
    JOIN 
        order_details od ON o.id = od.order_id
    JOIN 
        products p ON od.product_id = p.id
    WHERE 
        c.country_region IS NOT NULL
    GROUP BY 
        c.country_region,
        p.id,
        p.product_name
),
ranked_products AS (
    SELECT 
        country,
        product_id,
        product_name,
        total_quantity_sold,
        RANK() OVER (
            PARTITION BY country 
            ORDER BY total_quantity_sold DESC
        ) AS sales_rank
    FROM 
        country_product_sales
)
SELECT 
    country,
    product_id,
    product_name,
    total_quantity_sold,
    sales_rank
FROM 
    ranked_products
WHERE 
    sales_rank <= 3
ORDER BY 
    country ASC,
    sales_rank ASC,
    product_name ASC;
        
-- Q38: Identify products that have not been ordered in the last 12 months of the dataset.
-- Objective: Find the latest order date in the dataset, set a 12-month cutoff window, and return products without orders after that cutoff.
    SELECT
    p.id AS product_id,
    p.product_name,
    p.list_price,
    MAX(o.order_date) AS last_order_date
FROM products p
LEFT JOIN order_details od ON p.id = od.product_id
LEFT JOIN orders o ON od.order_id = o.id
WHERE p.id NOT IN (
    SELECT DISTINCT od2.product_id
    FROM order_details od2
    JOIN orders o2 ON od2.order_id = o2.id
    WHERE o2.order_date >= DATE_SUB(
        (SELECT MAX(order_date) FROM orders),
        INTERVAL 12 MONTH
    )
)
GROUP BY p.id, p.product_name, p.list_price
ORDER BY last_order_date ASC, p.id ASC;
	    
-- Q39: Quarter-over-quarter (QoQ) revenue growth rate within each year
-- Objective: Aggregate revenue by year and quarter, then compare each quarter to the prior quarter in the same year using LAG().
WITH quarterly_rev AS (
    SELECT
        YEAR(o.order_date) AS order_year,
        QUARTER(o.order_date) AS order_quarter,
        ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS revenue
    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    WHERE o.order_date IS NOT NULL
    GROUP BY YEAR(o.order_date), QUARTER(o.order_date)
)
SELECT
    order_year,
    order_quarter,
    revenue,
    LAG(revenue) OVER (PARTITION BY order_year ORDER BY order_quarter) AS prev_quarter_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (PARTITION BY order_year ORDER BY order_quarter))
        / NULLIF(LAG(revenue) OVER (PARTITION BY order_year ORDER BY order_quarter), 0) * 100,
        2
    ) AS qoq_growth_pct
FROM quarterly_rev
ORDER BY order_year, order_quarter;


-- Q40: Detect potentially fraudulent orders where the same customer placed 3 or more orders within a single 7-day window.
-- Objective: Self-join orders per customer within a 7-day window, group by anchor order, and flag clusters with at least 3 orders in that window.
SELECT
    o1.customer_id,
    o1.id AS anchor_order_id,
    o1.order_date AS window_start_date,
    COUNT(DISTINCT o2.id) AS orders_in_7d_window
FROM orders o1
JOIN orders o2
    ON o1.customer_id = o2.customer_id
    AND o2.order_date >= o1.order_date
    AND DATEDIFF(o2.order_date, o1.order_date) < 7
GROUP BY o1.customer_id, o1.id, o1.order_date
HAVING COUNT(DISTINCT o2.id) >= 3
ORDER BY o1.customer_id, o1.order_date;

-- Q41: Supplier performance scorecard showing total products supplied, total quantity ordered,
-- total revenue generated, and average days from order to shipment.
-- Objective: Use LEFT JOINs from suppliers so all suppliers appear, aggregate product, volume,
-- revenue, and fulfillment speed metrics with NULL-safe handling.
SELECT
    s.id AS supplier_id,
    s.company AS supplier_name,
    COUNT(DISTINCT p.id) AS total_products_supplied,
    COALESCE(SUM(od.quantity), 0) AS total_quantity_ordered,
    ROUND(COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0), 2) AS total_revenue,
    ROUND(AVG(DATEDIFF(o.shipped_date, o.order_date)), 2) AS avg_days_to_ship
FROM suppliers s
LEFT JOIN products p
    ON FIND_IN_SET(s.id, REPLACE(p.supplier_ids, ';', ',')) > 0
LEFT JOIN order_details od
    ON p.id = od.product_id
LEFT JOIN orders o
    ON od.order_id = o.id
GROUP BY s.id, s.company
ORDER BY total_revenue DESC, s.id ASC;


-- Q42: Using a CTE chain, identify which sales territory generated the most revenue
-- and which employee in that territory contributed the most revenue.
-- Objective: Aggregate revenue by territory and employee, rank territories, isolate the #1 territory,
-- and rank employees within that territory.
WITH territory_rev AS (
    SELECT
        e.city AS territory,
        ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS territory_revenue
    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    JOIN employees e ON o.employee_id = e.id
    WHERE e.city IS NOT NULL AND e.city <> ''
    GROUP BY e.city
),
emp_territory_rev AS (
    SELECT
        e.city AS territory,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS employee_revenue
    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    JOIN employees e ON o.employee_id = e.id
    WHERE e.city IS NOT NULL AND e.city <> ''
    GROUP BY e.city, e.id, e.first_name, e.last_name
)
SELECT
    tr.territory,
    tr.territory_revenue,
    etr.employee_name,
    etr.employee_revenue
FROM territory_rev tr
JOIN emp_territory_rev etr ON tr.territory = etr.territory
ORDER BY tr.territory_revenue DESC, etr.employee_revenue DESC
LIMIT 1;

-- Q43: Build the monthly sales report showing total orders, total revenue,
-- average order value, and number of unique customers, and identify the best-performing month.
-- Objective: Aggregate order totals per order first so AVG(order_total) computes true AOV,
-- then group by year and month and rank months by total revenue.
SELECT
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount)), 2) AS total_revenue,
    ROUND(
        SUM(od.unit_price * od.quantity * (1 - od.discount))
        / NULLIF(COUNT(DISTINCT o.id), 0),
        2
    ) AS avg_order_value,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.order_date IS NOT NULL
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY total_revenue DESC, order_year, order_month;


-- Q44: Produce a product reorder report for non-discontinued products where units_in_stock < reorder_level.
-- Flag urgency as 'Critical' (stock = 0), 'Low' (stock < reorder), or 'OK'.
SELECT
    p.id AS product_id,
    p.product_name,
    COALESCE(SUM(it.quantity), 0) AS current_stock,
    p.reorder_level,
    (p.reorder_level - COALESCE(SUM(it.quantity), 0)) AS units_short,
    CASE
        WHEN COALESCE(SUM(it.quantity), 0) = 0 THEN 'Critical'
        WHEN COALESCE(SUM(it.quantity), 0) < p.reorder_level THEN 'Low'
        ELSE 'OK'
    END AS urgency_flag
FROM products p
LEFT JOIN inventory_transactions it ON p.id = it.product_id
WHERE p.discontinued = 0
  AND p.reorder_level IS NOT NULL
GROUP BY p.id, p.product_name, p.reorder_level
HAVING COALESCE(SUM(it.quantity), 0) < p.reorder_level
ORDER BY
    CASE WHEN COALESCE(SUM(it.quantity), 0) = 0 THEN 1 ELSE 2 END,
    units_short DESC,
    p.id ASC;
    
    -- Q45: Segment customers into three groups by order frequency:
-- Loyal (6+ orders), Regular (3-5 orders), and Occasional (<3 orders).
WITH customer_orders AS (
    SELECT
        c.id AS customer_id,
        c.company AS customer_name,
        COUNT(o.id) AS total_orders,
        CASE
            WHEN COUNT(o.id) >= 5 THEN 'Frequent'
            WHEN COUNT(o.id) BETWEEN 3 AND 4 THEN 'Regular'
            WHEN COUNT(o.id) BETWEEN 1 AND 2 THEN 'Occasional'
            ELSE 'No Orders'
        END AS customer_segment
    FROM customers c
    LEFT JOIN orders o ON c.id = o.customer_id
    GROUP BY c.id, c.company
)
SELECT
    customer_id,
    customer_name,
    total_orders,
    customer_segment
FROM customer_orders
ORDER BY total_orders DESC, customer_id ASC;

-- Q46: Geographic revenue heatmap query showing total customers, total orders,
-- total revenue, and average order value per country, sorted by total revenue.
SELECT
    c.country_region AS country,
    COUNT(DISTINCT c.id) AS total_customers,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0), 2) AS total_revenue,
    ROUND(
        COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0)
        / NULLIF(COUNT(DISTINCT o.id), 0),
        2
    ) AS avg_order_value
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
LEFT JOIN order_details od ON o.id = od.order_id
GROUP BY c.country_region
ORDER BY total_revenue DESC;

-- Q47: Which product categories show declining revenue year-over-year?
-- Objective: Calculate revenue per category per year, compare each year to the prior year
-- for that category using LAG(), and flag or filter YoY declines.
WITH yearly_category_revenue AS (
    -- Step 1: Calculate total revenue per category per year
    SELECT 
        p.category,
        EXTRACT(YEAR FROM o.order_date) AS sales_year,
        SUM(od.quantity * od.unit_price) AS total_revenue
    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    JOIN products p ON od.product_id = p.id
    GROUP BY 
        p.category, 
        EXTRACT(YEAR FROM o.order_date)
),
revenue_with_lag AS (
    -- Step 2: Fetch the previous year's revenue using LAG()
    SELECT 
        category,
        sales_year,
        total_revenue,
        LAG(total_revenue) OVER (
            PARTITION BY category 
            ORDER BY sales_year ASC
        ) AS previous_year_revenue
    FROM yearly_category_revenue
)
-- Step 3: Flag categories where revenue declined compared to the previous year
SELECT 
    category,
    sales_year,
    total_revenue,
    previous_year_revenue,
    (total_revenue - previous_year_revenue) AS yoy_change,
    CASE 
        WHEN previous_year_revenue IS NULL THEN 'No Prior Data'
        WHEN total_revenue < previous_year_revenue THEN 'Declining'
        ELSE 'Growing / Stable'
    END AS revenue_trend_flag
FROM revenue_with_lag
ORDER BY 
    category, 
    sales_year DESC;

-- Q48: Employee Performance Dashboard in one query
-- Objective: Compute employee name, total orders processed, total revenue managed,
-- average order value, revenue share %, and rank using inclusive LEFT JOINs.
WITH order_totals AS (
    SELECT
        o.id AS order_id,
        o.employee_id,
        SUM(
            od.quantity * od.unit_price * (1 - od.discount)
        ) AS order_revenue,
        CASE
            WHEN o.shipped_date IS NOT NULL
                 AND o.shipped_date <= DATE_ADD(o.order_date, INTERVAL 7 DAY)
            THEN 1
            ELSE 0
        END AS is_on_time
    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    GROUP BY
        o.id,
        o.employee_id,
        o.order_date,
        o.shipped_date
)

SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(ot.order_id) AS total_orders_processed,
    COALESCE(SUM(ot.order_revenue), 0) AS total_revenue_managed,
    COALESCE(AVG(ot.order_revenue), 0) AS average_order_value,
    ROUND(AVG(ot.is_on_time) * 100, 2) AS on_time_delivery_rate_pct,
    RANK() OVER (
        ORDER BY COALESCE(SUM(ot.order_revenue), 0) DESC
    ) AS revenue_rank
FROM employees e
LEFT JOIN order_totals ot
    ON e.id = ot.employee_id
GROUP BY
    e.id,
    e.first_name,
    e.last_name
ORDER BY
    revenue_rank ASC,
    employee_name ASC;
    
    
-- Q49: Identify cross-selling opportunities by finding pairs of products
-- that are frequently ordered together in the same order.
-- Objective: Self-join order_details on order_id with od1.product_id < od2.product_id
-- to avoid duplicate or reversed (A, B) / (B, A) pairs, then count co-occurrences.
WITH distinct_order_products AS (
    -- Step 1: Ensure each product is counted once per order
    SELECT DISTINCT
        od.order_id,
        od.product_id
    FROM order_details od
)
-- Step 2: Pair distinct products within the same order without duplicating mirrored pairs
SELECT 
    p1.product_name AS product_1,
    p2.product_name AS product_2,
    COUNT(*) AS co_occurrence_count
FROM distinct_order_products dop1
JOIN distinct_order_products dop2 
    ON dop1.order_id = dop2.order_id 
   AND dop1.product_id < dop2.product_id
JOIN products p1 ON dop1.product_id = p1.id;

-- Q50: CEO Summary Report producing 8 key business metrics in a single result set via UNION ALL.
-- Metrics: (1) Total Revenue, (2) Total Orders, (3) Best Selling Product,
-- (4) Top Customer by Revenue, (5) Top Employee by Revenue, (6) Average Order Value,
-- (7) On-Time Delivery Rate %, (8) Total Customers.
WITH order_revenues AS (
    SELECT 
        o.id AS order_id,
        o.customer_id,
        o.employee_id,
        o.order_date,
        o.shipped_date,
        SUM(od.quantity * od.unit_price) AS order_total
    FROM orders o
    JOIN order_details od ON o.id = od.order_id
    GROUP BY 
        o.id, 
        o.customer_id, 
        o.employee_id, 
        o.order_date, 
        o.shipped_date
),
product_sales AS (
    SELECT 
        p.product_name,
        SUM(od.quantity) AS total_units_sold,
        SUM(od.quantity * od.unit_price) AS product_revenue
    FROM order_details od
    JOIN products p ON od.product_id = p.id
    GROUP BY 
        p.id, 
        p.product_name
    ORDER BY 
        total_units_sold DESC, 
        product_revenue DESC
    LIMIT 1
),
top_customer AS (
    SELECT 
        COALESCE(
            NULLIF(TRIM(c.company), ''),
            NULLIF(TRIM(CONCAT(COALESCE(c.first_name, ''), ' ', COALESCE(c.last_name, ''))), ''),
            CONCAT('Customer #', c.id)
        ) AS customer_label,
        SUM(orr.order_total) AS customer_revenue
    FROM order_revenues orr
    JOIN customers c ON orr.customer_id = c.id
    GROUP BY 
        c.id, 
        c.company, 
        c.first_name, 
        c.last_name
    ORDER BY 
        customer_revenue DESC
    LIMIT 1
),
top_employee AS (
    SELECT 
        CONCAT(e.first_name, ' ', e.last_name) AS employee_label,
        SUM(orr.order_total) AS employee_revenue
    FROM order_revenues orr
    JOIN employees e ON orr.employee_id = e.id
    GROUP BY 
        e.id, 
        e.first_name, 
        e.last_name
    ORDER BY 
        employee_revenue DESC
    LIMIT 1
)
SELECT 
    1 AS metric_no,
    'Total Revenue' AS metric_name,
    CAST(ROUND(COALESCE((SELECT SUM(order_total) FROM order_revenues), 0), 2) AS CHAR) AS metric_value
UNION ALL
SELECT 
    2 AS metric_no,
    'Total Orders' AS metric_name,
    CAST((SELECT COUNT(*) FROM orders) AS CHAR) AS metric_value
UNION ALL
SELECT 
    3 AS metric_no,
    'Best Selling Product' AS metric_name,
    COALESCE((SELECT CONCAT(product_name, ' (', total_units_sold, ' units)') FROM product_sales), 'N/A') AS metric_value
UNION ALL
SELECT 
    4 AS metric_no,
    'Top Customer by Revenue' AS metric_name,
    COALESCE((SELECT CONCAT(customer_label, ' ($', ROUND(customer_revenue, 2), ')') FROM top_customer), 'N/A') AS metric_value
UNION ALL
SELECT 
    5 AS metric_no,
    'Top Employee by Revenue' AS metric_name,
    COALESCE((SELECT CONCAT(employee_label, ' ($', ROUND(employee_revenue, 2), ')') FROM top_employee), 'N/A') AS metric_value
UNION ALL
SELECT 
    6 AS metric_no,
    'Average Order Value' AS metric_name,
    CAST(ROUND(COALESCE((SELECT AVG(order_total) FROM order_revenues), 0), 2) AS CHAR) AS metric_value
UNION ALL
SELECT 
    7 AS metric_no,
    'On-Time Delivery Rate %' AS metric_name,
    CONCAT(
        ROUND(
            COALESCE((
                SELECT AVG(
                    CASE 
                        WHEN shipped_date IS NOT NULL 
                             AND shipped_date <= DATE_ADD(order_date, INTERVAL 7 DAY) THEN 100.0
                        ELSE 0.0
                    END
                )
                FROM order_revenues
            ), 0),
            2
        ),
        '%'
    ) AS metric_value
UNION ALL
SELECT 
    8 AS metric_no,
    'Total Customers' AS metric_name,
    CAST((SELECT COUNT(*) FROM customers) AS CHAR) AS metric_value
ORDER BY metric_no;


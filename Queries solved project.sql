-- Basic:
-- Retrieve the total number of orders placed.
-- Calculate the total revenue generated from pizza sales.
-- Identify the highest-priced pizza.
-- Identify the most common pizza size ordered.
-- List the top 5 most ordered pizza types along with their quantities.

-- Intermediate:
-- Join the necessary tables to find the total quantity of each pizza category ordered.
-- Determine the distribution of orders by hour of the day.
-- Join relevant tables to find the category-wise distribution of pizzas.
-- Group the orders by date and calculate the average number of pizzas ordered per day.
-- Determine the top 3 most ordered pizza types based on revenue.

-- Advanced:
-- Calculate the percentage contribution of each pizza type to total revenue.
-- Analyze the cumulative revenue generated over time.
-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.


-- retreive total number of oerders places
select count(*) from orders;

-- Calculate the total revenue generated from pizza sales.
SELECT 
    ROUND(SUM((order_details.quantity * pizzas.price)),
            2) AS total_sales
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id;

-- Identify the highest-priced pizza.
SELECT 
    p.price, pt.name
FROM
    pizzas p
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
ORDER BY p.price DESC limit 1;

-- Identify the most common pizza size ordered.
SELECT 
    p.size, COUNT(od.order_details_id) AS order_count
FROM
    pizzas p
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY order_count DESC
LIMIT 1
;

-- List the top 5 most ordered pizza types along with their quantities.

SELECT 
    pt.name, sum(od.quantity) as quantity
FROM
   pizza_types pt 
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
    join order_details od on od.pizza_id=p.pizza_id
    group by pt.name
ORDER BY quantity DESC
LIMIT 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered.

SELECT 
    pt.category, sum(od.quantity) as quantity
FROM
   pizza_types pt 
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
    join order_details od on od.pizza_id=p.pizza_id
    group by pt.category;


-- Determine the distribution of orders by hour of the day.

select hour(order_time) as hour ,count(order_id) as order_count from orders
group by hour
 ;
-- same as above
select hour(order_time) as hour ,count(*) from orders
group by hour
;

 -- Join relevant tables to find the category-wise distribution of pizzas.
 select category,count(name) from pizza_types
 group by category ;
 
 -- Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT 
    AVG(quantity)
FROM
    (SELECT 
        o.order_date, SUM(od.quantity) AS quantity
    FROM
        order_details od
    JOIN orders o ON od.order_id = o.order_id
    GROUP BY o.order_date) AS order_quantity;
    
    -- Determine the top 3 most ordered pizza types based on revenue.
    SELECT 
    pt.name, round(sum((od.quantity * p.price)),2)AS revenue
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.name
order by revenue desc
limit 3;

-- Calculate the percentage contribution of each pizza type to total revenue.
SELECT 
    pt.category, sum((od.quantity * p.price))/( SELECT 
    ROUND(SUM((order_details.quantity * pizzas.price)),
            2) AS total_sales
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id)*100 as revenue
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.category
order by revenue desc;

-- Analyze the cumulative revenue generated over time.
WITH daily_revenue AS (
    SELECT 
        o.order_date,
        SUM(od.quantity * p.price) AS revenue
    FROM order_details od
    JOIN orders o ON od.order_id = o.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY o.order_date
)
SELECT 
    order_date,
    revenue,
    SUM(revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM daily_revenue;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.

WITH pizza_revenue AS (
    SELECT 
        pt.category,
        pt.name AS pizza_type,
        SUM(od.quantity * p.price) AS revenue
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
),
ranked_pizzas AS (
    SELECT *,
           RANK() OVER (
               PARTITION BY category 
               ORDER BY revenue DESC
           ) AS rnk
    FROM pizza_revenue
)
SELECT category, pizza_type, revenue
FROM ranked_pizzas
WHERE rnk <= 3
ORDER BY category, rnk;
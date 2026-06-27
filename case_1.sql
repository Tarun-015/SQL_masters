create database case_1;
use case_1;
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    dept_id INT,
    manager_id INT,
    salary INT,
    hire_date DATE
);

CREATE TABLE customers (
    cust_id INT PRIMARY KEY,
    cust_name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    cust_id INT,
    emp_id INT,
    order_date DATE,
    amount INT
);

INSERT INTO departments VALUES
(1,'Sales'),(2,'Marketing'),(3,'IT'),(4,'HR');

INSERT INTO employees VALUES
(101,'Aman',1,NULL,60000,'2021-01-15'),
(102,'Riya',1,101,45000,'2021-03-10'),
(103,'Karan',2,101,50000,'2020-07-01'),
(104,'Neha',3,NULL,70000,'2019-11-20'),
(105,'Sahil',3,104,55000,'2022-02-18'),
(106,'Priya',4,NULL,40000,'2023-05-05'),
(107,'Vikram',1,101,48000,'2022-09-12'),
(108,'Anita',2,103,52000,'2021-08-30');

INSERT INTO customers VALUES
(1,'Global Mart','Bangalore'),
(2,'Tech Solutions','Mumbai'),
(3,'Retail Hub','Delhi'),
(4,'City Traders','Bangalore'),
(5,'Alpha Corp','Chennai');

INSERT INTO orders VALUES
(1001,1,102,'2023-01-10',5000),
(1002,2,107,'2023-01-15',3000),
(1003,1,102,'2023-02-05',7000),
(1004,3,101,'2023-02-20',2000),
(1005,4,107,'2023-03-01',8000),
(1006,2,107,'2023-03-15',4500),
(1007,5,102,'2023-04-02',6000),
(1008,1,101,'2023-04-18',3500),
(1009,3,107,'2023-05-10',9000),
(1010,4,102,'2023-05-22',1500);

select * from orders;
select * from departments;
select * from employees;
select * from customers;

describe customers;

SELECT COUNT(*) FROM customers;

#1. List all employees whose salary is greater than 50,000, sorted by salary 
#descending. 
select emp_name,salary from employees
where salary>50000 
order by salary desc;

#2. Find all unique cities present in the customers table.
select distinct city from customers;

#3. Get all customers whose name starts with the letter "A" or contains the word 
#"Tech".
select cust_name from customers
where cust_name like 'A%' or cust_name like '%Tech%';

-- 4. Find all orders placed in March 2023. 
select * from orders
where month(order_date) = 3;   # why null also coming here

-- 5. Get the total number of employees in each department (no JOIN, just dept_id). 
select dept_id,count(dept_id) as 'total no.of emp' from employees
group by dept_id;

-- 6. Find the total order amount per customer.
select c.cust_name , sum(o.amount) as 'total'
from customers c 
join orders o 
on c.cust_id = o.cust_id
group by cust_name; 

-- 7. Find departments that have more than 2 employees.
select d.dept_name, count(e.dept_id) as 'total'
from departments d 
join employees e
on d.dept_id = e.dept_id
group by d.dept_name
having total > 2; 

-- 8. Find the average salary per department, only for departments where avg salary > 
-- 50,000.
select d.dept_name, avg(e.salary) as 'avg_salary'
from departments d 
join employees e
on d.dept_id = e.dept_id
group by d.dept_name
having avg_salary > 50000; 

-- 9. Find the employee(s) with the highest salary in each department (without window 
-- functions — using a subquery).
SELECT e.emp_name, e.salary FROM employees e
WHERE e.salary = (SELECT MAX(salary) FROM employees e2 WHERE e2.dept_id = e.dept_id);

#10. List each order along with the customer name and the employee name who 
-- handled it. 
select o.cust_id,c.cust_name,e.emp_name
from orders o 
join customers c 
on o.cust_id = c.cust_id
join employees e
on o.emp_id = e.emp_id;

-- 11. Find customers who have never placed an order (LEFT JOIN + IS NULL).-- 
SELECT *
FROM customers c
LEFT JOIN orders o
ON c.cust_id = o.cust_id
WHERE o.cust_id IS NULL;    #ponder on the refernce of retrival

-- 12. Using a self-join, list each employee along with their manager's name. 
select e.emp_name as emp, e2.emp_name as manager from employees e
left join employees e2
on e.manager_id = e2.emp_id;   #again on the joining condition

-- 13. Find employees who earn more than the average salary of their own department 
-- (correlated subquery). 
select e.emp_name, e.salary from employees e   #repeated
where e.salary > (select avg(salary) from employees e2 where e.dept_id = e2.dept_id);

-- 14. Find the second-highest salary in the company without using LIMIT/TOP (using a 
-- subquery). 
select max(salary) from employees
where salary < (select max(salary) from employees);   #nice approach

-- 15. Using a CTE, find the total sales handled by each employee, then filter to only 
-- employees whose total sales exceed 10,000. 
with newt as (select o.emp_id,e.emp_name,count(o.order_id) as 'order_handled', sum(o.amount) as 'sales'
from orders o
join employees e
on o.emp_id = e.emp_id
group by emp_id)
select emp_name,sales from newt
where sales > 10000;


-- 16. Using a CTE, build a department-wise salary summary (count of employees, total 
-- salary, avg salary) and then rank departments by total salary — without using a 
-- window function inside the same CTE (split logic across two CTEs). 
WITH dept_summary AS (
    SELECT dept_id, COUNT(*) AS emp_count, SUM(salary) AS total_salary, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
),
ranked AS (
    SELECT *, RANK() OVER (ORDER BY total_salary DESC) AS salary_rank
    FROM dept_summary
)
SELECT * FROM ranked;

-- 17. Rank employees within each department by salary using RANK() and 
-- DENSE_RANK() — explain the difference in your output. 
select emp_name,RANK() over(partition by dept_id order by salary desc) as rank1,
dense_rank() over(partition by dept_id order by salary desc) as rank2
from employees;

-- 18. For each customer, find their most recent order using ROW_NUMBER() OVER 
-- (PARTITION BY ... ORDER BY ...).

with newo as (select cust_id,order_date,
ROW_NUMBER() over(partition by cust_id order by order_date desc) as rn
from orders)
select c.cust_name, o.order_date from newo o 
join customers c
on o.cust_id = c.cust_id
where rn= 1;
              ## OR ##
SELECT 
    c.cust_name,
    MAX(o.order_date) as latest_date
FROM orders o 
join customers c
on o.cust_id = c.cust_id
GROUP BY o.cust_id;


-- 19. Calculate a running total (cumulative sum) of order amounts ordered by 
-- order_date, and also show the previous order's amount for each row using LAG().
select *,
sum(amount) over(partition by cust_id order by order_date) as cumulative_sum,
lag(amount) over(order by order_date) as prev_amount
from orders;

-- 20. Write a single query that: uses a CTE to calculate each employee's total handled 
-- sales, then uses RANK() to rank employees by total sales within their department, 
-- and returns only the top performer per department (rank = 1). 

WITH emp_sales AS (
    SELECT
        o.emp_id,
        e.dept_id,
        SUM(o.amount) AS total_sale,
        COUNT(*) AS total_orders
    FROM orders o
    JOIN employees e
    ON o.emp_id = e.emp_id
    GROUP BY
        o.emp_id,
        e.dept_id
),
ranking as (SELECT *,
       RANK() OVER (
           PARTITION BY dept_id
           ORDER BY total_sale DESC
       ) AS rank1
FROM emp_sales)
select * from ranking
where rank1=1;


# SQL Interview Prep — Business Analyst (Internship Level)

## How to use this
1. Copy the schema below into any free SQL sandbox: **[DB Fiddle](https://www.dbfiddle.org/)** (choose PostgreSQL) or **[SQLite Online](https://sqliteonline.com/)**.
2. Run the `CREATE TABLE` + `INSERT` statements once.
3. Attempt all 20 questions yourself first. Answer key is at the bottom — don't peek early, that's how you fool yourself into thinking you know SQL when you don't.
4. If you want a bigger public dataset to also practice on: **[Kaggle — Northwind Traders DB](https://www.kaggle.com/datasets/sergiussz/northwind-traders-db)** or **[Chinook DB](https://github.com/lerocha/chinook-database)**. Both are realistic sales/employee schemas BA interviewers love using.

---

## Dataset Schema (Employees, Departments, Orders, Customers)

```sql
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
```

---

## 20 Questions — Basic to Advanced

### Basics (Q1–Q5): SELECT, WHERE, ORDER BY, DISTINCT, LIKE
1. List all employees whose salary is greater than 50,000, sorted by salary descending.
2. Find all unique cities present in the `customers` table.
3. Get all customers whose name starts with the letter "A" or contains the word "Tech".
4. Find all orders placed in March 2023.
5. Get the total number of employees in each department (no JOIN, just `dept_id`).

### Aggregation & Grouping (Q6–Q9): GROUP BY, HAVING, aggregate functions
6. Find the total order amount per customer.
7. Find departments that have more than 2 employees.
8. Find the average salary per department, only for departments where avg salary > 50,000.
9. Find the employee(s) with the highest salary in each department (without window functions — using a subquery).

### Joins (Q10–Q12): INNER, LEFT, SELF JOIN
10. List each order along with the customer name and the employee name who handled it.
11. Find customers who have **never** placed an order (LEFT JOIN + IS NULL).
12. Using a self-join, list each employee along with their manager's name.

### Subqueries (Q13–Q14): correlated & non-correlated
13. Find employees who earn more than the average salary of their own department (correlated subquery).
14. Find the second-highest salary in the company without using `LIMIT`/`TOP` (using a subquery).

### CTEs (Q15–Q16): WITH clause, multi-step CTEs
15. Using a CTE, find the total sales handled by each employee, then filter to only employees whose total sales exceed 10,000.
16. Using a CTE, build a department-wise salary summary (count of employees, total salary, avg salary) and then rank departments by total salary — without using a window function inside the same CTE (split logic across two CTEs).

### Window Functions (Q17–Q19): ROW_NUMBER, RANK, LAG/LEAD, running total
17. Rank employees within each department by salary using `RANK()` and `DENSE_RANK()` — explain the difference in your output.
18. For each customer, find their most recent order using `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)`.
19. Calculate a running total (cumulative sum) of order amounts ordered by `order_date`, and also show the previous order's amount for each row using `LAG()`.

### Advanced / Mixed (Q20): combines everything
20. Write a single query that: uses a CTE to calculate each employee's total handled sales, then uses `RANK()` to rank employees by total sales within their department, and returns only the **top performer per department** (rank = 1).

---

## Answer Key

```sql
-- Q1
SELECT * FROM employees WHERE salary > 50000 ORDER BY salary DESC;

-- Q2
SELECT DISTINCT city FROM customers;

-- Q3
SELECT * FROM customers WHERE cust_name LIKE 'A%' OR cust_name LIKE '%Tech%';

-- Q4
SELECT * FROM orders WHERE order_date BETWEEN '2023-03-01' AND '2023-03-31';

-- Q5
SELECT dept_id, COUNT(*) AS emp_count FROM employees GROUP BY dept_id;

-- Q6
SELECT cust_id, SUM(amount) AS total_spent FROM orders GROUP BY cust_id;

-- Q7
SELECT dept_id, COUNT(*) AS emp_count FROM employees GROUP BY dept_id HAVING COUNT(*) > 2;

-- Q8
SELECT dept_id, AVG(salary) AS avg_sal FROM employees GROUP BY dept_id HAVING AVG(salary) > 50000;

-- Q9
SELECT e.* FROM employees e
WHERE e.salary = (SELECT MAX(salary) FROM employees e2 WHERE e2.dept_id = e.dept_id);

-- Q10
SELECT o.order_id, c.cust_name, e.emp_name, o.amount
FROM orders o
JOIN customers c ON o.cust_id = c.cust_id
JOIN employees e ON o.emp_id = e.emp_id;

-- Q11
SELECT c.cust_name
FROM customers c
LEFT JOIN orders o ON c.cust_id = o.cust_id
WHERE o.order_id IS NULL;

-- Q12
SELECT e.emp_name AS employee, m.emp_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Q13
SELECT e.* FROM employees e
WHERE e.salary > (SELECT AVG(salary) FROM employees e2 WHERE e2.dept_id = e.dept_id);

-- Q14
SELECT MAX(salary) FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Q15
WITH sales_per_emp AS (
    SELECT emp_id, SUM(amount) AS total_sales
    FROM orders
    GROUP BY emp_id
)
SELECT * FROM sales_per_emp WHERE total_sales > 10000;

-- Q16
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

-- Q17
SELECT emp_name, dept_id, salary,
       RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dense_rnk
FROM employees;
-- RANK() leaves gaps after ties (1,1,3); DENSE_RANK() doesn't (1,1,2)

-- Q18
WITH ranked_orders AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY cust_id ORDER BY order_date DESC) AS rn
    FROM orders
)
SELECT * FROM ranked_orders WHERE rn = 1;

-- Q19
SELECT order_id, order_date, amount,
       SUM(amount) OVER (ORDER BY order_date) AS running_total,
       LAG(amount) OVER (ORDER BY order_date) AS prev_order_amount
FROM orders;

-- Q20
WITH emp_sales AS (
    SELECT e.emp_id, e.emp_name, e.dept_id, SUM(o.amount) AS total_sales
    FROM employees e
    JOIN orders o ON e.emp_id = o.emp_id
    GROUP BY e.emp_id, e.emp_name, e.dept_id
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY dept_id ORDER BY total_sales DESC) AS rnk
    FROM emp_sales
)
SELECT * FROM ranked WHERE rnk = 1;
```

---

## Topic Checklist (self-audit before the interview)
- [ ] WHERE vs HAVING — know exactly when each filters (pre vs post aggregation)
- [ ] INNER vs LEFT vs RIGHT vs FULL JOIN — draw them, don't just memorize
- [ ] Correlated vs non-correlated subquery — explain execution order
- [ ] CTE vs subquery — when CTEs improve readability vs when they're overkill
- [ ] RANK vs DENSE_RANK vs ROW_NUMBER — the tie-handling difference is a guaranteed interview question
- [ ] Window function syntax: `OVER (PARTITION BY ... ORDER BY ...)`
- [ ] LAG/LEAD use cases (period-over-period comparison)
- [ ] Running totals / moving averages
- [ ] UNION vs UNION ALL
- [ ] Finding duplicates (`GROUP BY ... HAVING COUNT(*) > 1`)
- [ ] Finding Nth highest value (subquery, window function, and LIMIT/OFFSET approaches)

If you can explain *why* you'd choose a window function over a correlated subquery for a given problem (not just produce the right syntax), you're answering at the level interviewers actually want from a BA intern — most candidates only have the syntax memorized, not the reasoning.

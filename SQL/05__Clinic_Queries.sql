-- 06_Clinic_Queries.sql
-- All Clinic queries (SQLite-compatible)

-- 1. Revenue from each sales_channel in a given year (2021)
-- Use strftime('%Y', datetime) to filter by year in SQLite
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE strftime('%Y', datetime) = '2021'
GROUP BY sales_channel
ORDER BY total_revenue DESC;

-- 2. Top 10 most valuable customers for a given year (2021)
SELECT cs.uid, c.name, SUM(cs.amount) AS total_spent
FROM clinic_sales cs
LEFT JOIN customer c ON cs.uid = c.uid
WHERE strftime('%Y', cs.datetime) = '2021'
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Month-wise revenue, expense, profit and status (profitable / not-profitable) for 2021
-- Note: SQLite doesn't support FULL OUTER JOIN, so we union left and right to emulate it
WITH rev AS (
  SELECT strftime('%Y-%m', datetime) AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE strftime('%Y', datetime) = '2021'
  GROUP BY month
),
exp AS (
  SELECT strftime('%Y-%m', datetime) AS month, SUM(amount) AS expense
  FROM expenses
  WHERE strftime('%Y', datetime) = '2021'
  GROUP BY month
)
SELECT COALESCE(r.month, e.month) AS month,
       COALESCE(r.revenue, 0) AS revenue,
       COALESCE(e.expense, 0) AS expense,
       COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
       CASE WHEN (COALESCE(r.revenue, 0) - COALESCE(e.expense, 0)) > 0 THEN 'profitable' ELSE 'not-profitable' END AS status
FROM rev r
LEFT JOIN exp e ON r.month = e.month

UNION

SELECT COALESCE(r.month, e.month) AS month,
       COALESCE(r.revenue, 0) AS revenue,
       COALESCE(e.expense, 0) AS expense,
       COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
       CASE WHEN (COALESCE(r.revenue, 0) - COALESCE(e.expense, 0)) > 0 THEN 'profitable' ELSE 'not-profitable' END AS status
FROM rev r
RIGHT JOIN exp e ON r.month = e.month
ORDER BY month;

-- 4. For each city find the most profitable clinic for each month (2021)
WITH clinic_rev AS (
  SELECT cid, strftime('%Y-%m', datetime) AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE strftime('%Y', datetime) = '2021'
  GROUP BY cid, month
),
clinic_exp AS (
  SELECT cid, strftime('%Y-%m', datetime) AS month, SUM(amount) AS expense
  FROM expenses
  WHERE strftime('%Y', datetime) = '2021'
  GROUP BY cid, month
),
cid_months AS (
  SELECT cid, month FROM clinic_rev
  UNION
  SELECT cid, month FROM clinic_exp
),
clinic_profit AS (
  SELECT c.cid, c.clinic_name, c.city, m.month,
         COALESCE(cr.revenue,0) AS revenue,
         COALESCE(ce.expense,0) AS expense,
         COALESCE(cr.revenue,0) - COALESCE(ce.expense,0) AS profit
  FROM clinics c
  JOIN cid_months m ON c.cid = m.cid
  LEFT JOIN clinic_rev cr ON cr.cid = m.cid AND cr.month = m.month
  LEFT JOIN clinic_exp ce ON ce.cid = m.cid AND ce.month = m.month
),
max_profit AS (
  SELECT city, month, MAX(profit) AS max_profit
  FROM clinic_profit
  GROUP BY city, month
)
SELECT cp.city, cp.month, cp.cid, cp.clinic_name, cp.revenue, cp.expense, cp.profit
FROM clinic_profit cp
JOIN max_profit mp ON cp.city = mp.city AND cp.month = mp.month AND cp.profit = mp.max_profit
ORDER BY cp.city, cp.month;

-- 5. For each state find the second least profitable clinic for each month (2021)
WITH clinic_rev AS (
  SELECT cid, strftime('%Y-%m', datetime) AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE strftime('%Y', datetime) = '2021'
  GROUP BY cid, month
),
clinic_exp AS (
  SELECT cid, strftime('%Y-%m', datetime) AS month, SUM(amount) AS expense
  FROM expenses
  WHERE strftime('%Y', datetime) = '2021'
  GROUP BY cid, month
),
cid_months AS (
  SELECT cid, month FROM clinic_rev
  UNION
  SELECT cid, month FROM clinic_exp
),
clinic_profit AS (
  SELECT c.cid, c.clinic_name, c.city, c.state, m.month,
         COALESCE(cr.revenue,0) AS revenue,
         COALESCE(ce.expense,0) AS expense,
         COALESCE(cr.revenue,0) - COALESCE(ce.expense,0) AS profit
  FROM clinics c
  JOIN cid_months m ON c.cid = m.cid
  LEFT JOIN clinic_rev cr ON cr.cid = m.cid AND cr.month = m.month
  LEFT JOIN clinic_exp ce ON ce.cid = m.cid AND ce.month = m.month
),
distinct_profits AS (
  SELECT state, month, profit
  FROM clinic_profit
  GROUP BY state, month, profit
),
second_min AS (
  SELECT dp.state, dp.month, MIN(dp.profit) AS second_least_profit
  FROM distinct_profits dp
  WHERE dp.profit > (
    SELECT MIN(p2.profit)
    FROM distinct_profits p2
    WHERE p2.state = dp.state
      AND p2.month = dp.month
  )
  GROUP BY dp.state, dp.month
)
SELECT cp.state, cp.month, cp.cid, cp.clinic_name, cp.revenue, cp.expense, cp.profit
FROM clinic_profit cp
JOIN second_min sm ON cp.state = sm.state AND cp.month = sm.month AND cp.profit = sm.second_least_profit
ORDER BY cp.state, cp.month;

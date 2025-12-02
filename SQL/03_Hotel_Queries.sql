-- 1. For every user in the system, get the user_id and last booked room_no 

SELECT b.user_id, b.room_no
FROM bookings b
JOIN (
    SELECT user_id, MAX(booking_date) AS last_date
    FROM bookings
    GROUP BY user_id
) x
ON b.user_id = x.user_id AND b.booking_date = x.last_date;

-- 2. Get booking_id and total billing amount of every booking created in November, 2021 

SELECT b.booking_id,
       SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE strftime('%Y-%m', b.booking_date) = '2021-11'
GROUP BY b.booking_id;

-- 3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount > 1000

SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE strftime('%Y-%m', bc.bill_date) = '2021-10'
GROUP BY bc.bill_id
HAVING bill_amount > 1000;

-- 4. Determine the most ordered and least ordered item of each month of year 2021 

-- Most Ordered:

WITH totals AS (
  SELECT strftime('%Y-%m', bc.bill_date) AS month,
         bc.item_id,
         SUM(bc.item_quantity) AS qty
  FROM booking_commercials bc
  GROUP BY month, item_id
),
max_qty AS (
  SELECT month, MAX(qty) AS max_qty
  FROM totals
  GROUP BY month
)
SELECT t.month, t.item_id, t.qty
FROM totals t
JOIN max_qty m ON t.month = m.month AND t.qty = m.max_qty;

-- Least ordered:

WITH totals AS (
  SELECT strftime('%Y-%m', bc.bill_date) AS month,
         bc.item_id,
         SUM(bc.item_quantity) AS qty
  FROM booking_commercials bc
  GROUP BY month, item_id
),
min_qty AS (
  SELECT month, MIN(qty) AS min_qty
  FROM totals
  GROUP BY month
)
SELECT t.month, t.item_id, t.qty
FROM totals t
JOIN min_qty m ON t.month = m.month AND t.qty = m.min_qty;

-- 5. Find the customers with the second highest bill value of each month of year 2021 

WITH monthly_bill AS (
  SELECT b.user_id,
         strftime('%Y-%m', bc.bill_date) AS month,
         SUM(bc.item_quantity * i.item_rate) AS total_bill
  FROM booking_commercials bc
  JOIN bookings b ON b.booking_id = bc.booking_id
  JOIN items i ON bc.item_id = i.item_id
  GROUP BY month, b.user_id
)
SELECT mb1.*
FROM monthly_bill mb1
WHERE (
    SELECT COUNT(*)
    FROM monthly_bill mb2
    WHERE mb2.month = mb1.month AND mb2.total_bill > mb1.total_bill
) = 1;

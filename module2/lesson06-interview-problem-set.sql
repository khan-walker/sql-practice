-- Module 2 · Interview problem set
-- Date: 02/12/2026
-- Course database: agents, tours, bookings, payments

-- Exercise 1 ✓ solved
-- Second highest. What is the second highest tour price (equal prices count as one price)? Return one number.
WITH tour AS (SELECT price_usd, DENSE_RANK() OVER (ORDER BY price_usd DESC) AS RANK
  FROM tours
  ORDER BY price_usd DESC)
SELECT price_usd
FROM tour
WHERE RANK = 2;

-- Exercise 2 ✓ solved
-- Top per group. In each country, which agent has the highest confirmed revenue on that country's tours? Show country, agent_name and that revenue (SUM of total_usd), one row per country; if two agents are equal, take the lower agent_id.
WITH tab AS (SELECT tours.country AS c, agents.agent_name AS a, SUM(bookings.total_usd) AS revenue, RANK() OVER (PARTITION BY tours.country ORDER BY SUM(bookings.total_usd) DESC) AS rn
  FROM bookings
  JOIN tours ON bookings.tour_id = tours.tour_id
  JOIN agents ON agents.agent_id = bookings.agent_id
  WHERE status = 'confirmed'
  GROUP BY tours.country, agents.agent_name)
SELECT c, a, revenue
FROM tab
WHERE rn = 1;

-- Exercise 3 ✓ solved
-- Never did X. Which agents never booked an Antalya tour (no booking of any status)? Show agent_name.
SELECT agent_name
FROM agents
WHERE NOT EXISTS (SELECT 1
  FROM bookings
  JOIN tours ON tours.tour_id = bookings.tour_id
  WHERE tours.destination = 'Antalya' AND agents.agent_id = bookings.agent_id);

-- Exercise 4 ✓ solved
-- Above own average. Which confirmed bookings are bigger than their own agent's average confirmed booking? Each agent has its own average (AVG of total_usd of that agent's confirmed bookings). Show booking_id, agent_id and total_usd.
WITH b AS (SELECT agent_id, AVG(total_usd) AS revenue
  FROM bookings
  WHERE status = 'confirmed'
  GROUP BY agent_id)
SELECT bookings.booking_id, bookings.agent_id, bookings.total_usd
FROM bookings
JOIN b ON b.agent_id = bookings.agent_id
WHERE bookings.total_usd > b.revenue
  AND status = 'confirmed';

-- Exercise 5 ✓ solved
-- First event. When did each agent make its first booking (any status)? Show agent_name and the earliest booking_date as first_booking.
WITH b AS (SELECT agents.agent_name AS an, bookings.booking_date AS bb, RANK() OVER (PARTITION BY agents.agent_id ORDER BY booking_date) AS r
  FROM agents
  JOIN bookings ON agents.agent_id = bookings.agent_id)
SELECT b.an, b.bb
FROM b
WHERE r = 1;

-- Exercise 6 ✓ solved
-- Percent of total. What percent of the company's total confirmed revenue comes from each country? For every country: its confirmed revenue ÷ the confirmed revenue of ALL countries × 100, rounded to 1 decimal. Show country and that share, biggest first.
SELECT tours.country AS country, ROUND(100.0 * SUM(total_usd) / (SELECT SUM(total_usd)
    FROM bookings
    WHERE status = 'confirmed'), 1) AS revenue
FROM tours
JOIN bookings ON bookings.tour_id = tours.tour_id
WHERE status = 'confirmed'
GROUP BY tours.country
ORDER BY revenue DESC;

-- Exercise 7 ✓ solved
-- Rising value (uses LAG). Tours that cost more than the previous tour to the same destination (previous = earlier start_date): destination, start_date, price_usd, prev_price.
WITH tour AS (SELECT destination, start_date, price_usd, LAG(price_usd) OVER (PARTITION BY destination ORDER BY start_date) AS prev_price
  FROM tours)
SELECT *
FROM tour
WHERE price_usd > prev_price;

-- Exercise 8 ✓ solved
-- Never happened. Tours that have no bookings at all: tour_id, destination, start_date.
SELECT tour_id, destination, start_date
FROM tours
WHERE NOT EXISTS (SELECT 1
  FROM bookings
  WHERE bookings.tour_id = tours.tour_id);

-- Exercise 9 ✓ solved
-- Duplicates. Cities that have more than one agent: city, agents.
SELECT city, COUNT(*)
FROM agents
GROUP BY city
HAVING COUNT(city) >= 2;

-- Exercise 10 ✓ solved
-- Rate per group. Cancellation rate per agent in percent, rounded to 1 decimal: agent_id, cancel_pct. Highest first.
SELECT agent_id, ROUND(100.0 * SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) / COUNT(agent_id), 1) AS cancel_pct
FROM bookings
GROUP BY agent_id
ORDER BY cancel_pct DESC;

-- Exercise 11 ✓ solved
-- Monthly active. Number of different agents who made a booking in each month: month (YYYY-MM), active_agents. Oldest month first.
SELECT STRFTIME('%Y-%m', booking_date) AS month, COUNT(DISTINCT agent_id)
FROM bookings
GROUP BY month;

-- Exercise 12 ✓ solved
-- Running total. Confirmed revenue per month and the running total: month, revenue, running_total. Oldest first.
SELECT month,
       revenue,
       SUM(revenue) OVER (ORDER BY month) AS running_total
FROM (
  SELECT substr(booking_date, 1, 7) AS month,
         SUM(total_usd) AS revenue
  FROM bookings
  WHERE status = 'confirmed'
  GROUP BY substr(booking_date, 1, 7)
)
ORDER BY month;

-- Exercise 13 ✓ solved
-- Gap between events. For each agent, the longest gap in days between two of their bookings in a row: agent_id, max_gap.
WITH gaps AS (
  SELECT agent_id,
         julianday(booking_date)
           - julianday(LAG(booking_date) OVER (PARTITION BY agent_id
                                               ORDER BY booking_date)) AS gap
  FROM bookings
)
SELECT agent_id,
       CAST(MAX(gap) AS INTEGER) AS max_gap
FROM gaps
GROUP BY agent_id;

-- Exercise 14 ✓ solved
-- Paid vs owed. Confirmed bookings with no payment row at all: booking_id, total_usd.
select booking_id, total_usd from bookings
where not exists
(
  select 1
  from payments
  where bookings.booking_id = payments.booking_id
) and status = 'confirmed';

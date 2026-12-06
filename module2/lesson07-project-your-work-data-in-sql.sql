-- Module 2 · Project: your work data in SQL
-- Date: 06/12/2026
-- Course database: agents, tours, bookings, payments

-- Task 1 ✓ solved
-- Which payments point to a booking that does not exist, or to a booking that is not confirmed? Show payment_id and booking_id.
SELECT payments.payment_id, payments.booking_id
FROM payments
LEFT JOIN bookings ON payments.booking_id = bookings.booking_id
WHERE bookings.status NOT IN ('confirmed')
  OR bookings.booking_id IS NULL;

-- Task 2 ✓ solved
-- Which confirmed bookings have no payment at all? Show booking_id and total_usd.
SELECT bookings.booking_id, bookings.total_usd
FROM bookings
LEFT JOIN payments ON payments.booking_id = bookings.booking_id
WHERE payments.payment_id IS NULL
  AND bookings.status = 'confirmed';

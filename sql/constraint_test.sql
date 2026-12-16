BEGIN;

INSERT INTO tickets
    (showtime_id, seat_id, customer_id, price_paid, purchased_at)
SELECT showtime_id, seat_id, customer_id, price_paid, purchased_at
FROM tickets
ORDER BY ticket_id
LIMIT 1;

ROLLBACK;

SELECT COUNT(*) AS ticket_count FROM tickets;

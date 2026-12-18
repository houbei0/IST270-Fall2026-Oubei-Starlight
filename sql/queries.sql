-- IST 270 Final Project — Part 2
-- Student: Haroun Oubei
-- See docs/QUESTIONS.md. For each answer include the question,
-- your SQL, and a brief explanation of its business value.
-- Question 15 must end with ROLLBACK.


-- Q1: List all showtimes for Dune: Part Two on December 5, 2026, ordered by start time.
SELECT s.showtime_id, m.title, s.show_date, s.start_time, s.auditorium_id, s.ticket_price
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
WHERE m.title = 'Dune: Part Two'
  AND s.show_date = DATE '2026-12-05'
ORDER BY s.start_time;

-- Q2: Show daily ticket revenue for December 2026, ordered by show date.
SELECT s.show_date, SUM(t.price_paid) AS ticket_revenue
FROM tickets t
JOIN showtimes s ON s.showtime_id = t.showtime_id
WHERE s.show_date >= DATE '2026-12-01'
  AND s.show_date <  DATE '2027-01-01'
GROUP BY s.show_date
ORDER BY s.show_date;

-- Q3: Show the three most attended showtimes by tickets sold, with movie titles; showtime_id breaks ties.
SELECT s.showtime_id, m.title, s.show_date, s.start_time, COUNT(t.ticket_id) AS tickets_sold
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY s.showtime_id, m.title, s.show_date, s.start_time
ORDER BY tickets_sold DESC, s.showtime_id
LIMIT 3;

-- Q4: List movies with total ticket revenue above $20.
SELECT m.movie_id, m.title, SUM(t.price_paid) AS total_revenue
FROM movies m
JOIN showtimes s ON s.movie_id = m.movie_id
JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY m.movie_id, m.title
HAVING SUM(t.price_paid) > 20
ORDER BY total_revenue DESC;

-- Q5: List customers whose total ticket spending is above the average for customers with at least one ticket (guests excluded).
WITH customer_spending AS (
    SELECT customer_id, SUM(price_paid) AS total_spent
    FROM tickets
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT c.customer_id, c.first_name, c.last_name, cs.total_spent
FROM customer_spending cs
JOIN customers c ON c.customer_id = cs.customer_id
WHERE cs.total_spent > (SELECT AVG(total_spent) FROM customer_spending)
ORDER BY cs.total_spent DESC, c.customer_id;

-- Q6: Using a CTE, compute total ticket and concession spending per registered customer and show the top five; customer_id breaks ties.
WITH ticket_totals AS (
    SELECT customer_id, SUM(price_paid) AS ticket_spending
    FROM tickets
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
concession_totals AS (
    SELECT sa.customer_id, SUM(si.quantity * si.unit_price) AS concession_spending
    FROM sales sa
    JOIN sale_items si ON si.sale_id = sa.sale_id
    WHERE sa.customer_id IS NOT NULL
    GROUP BY sa.customer_id
)
SELECT c.customer_id, c.first_name, c.last_name,
       COALESCE(tt.ticket_spending, 0) AS ticket_spending,
       COALESCE(ct.concession_spending, 0) AS concession_spending,
       COALESCE(tt.ticket_spending, 0) + COALESCE(ct.concession_spending, 0) AS total_spending
FROM customers c
LEFT JOIN ticket_totals tt ON tt.customer_id = c.customer_id
LEFT JOIN concession_totals ct ON ct.customer_id = c.customer_id
ORDER BY total_spending DESC, c.customer_id
LIMIT 5;

-- Q7: Rank movies by ticket revenue within each genre using RANK().
WITH movie_revenue AS (
    SELECT s.movie_id, SUM(t.price_paid) AS revenue
    FROM showtimes s
    JOIN tickets t ON t.showtime_id = s.showtime_id
    GROUP BY s.movie_id
)
SELECT g.genre_name, m.title, COALESCE(mr.revenue, 0) AS revenue,
       RANK() OVER (PARTITION BY g.genre_id ORDER BY COALESCE(mr.revenue, 0) DESC) AS genre_rank
FROM movie_genres mg
JOIN genres g ON g.genre_id = mg.genre_id
JOIN movies m ON m.movie_id = mg.movie_id
LEFT JOIN movie_revenue mr ON mr.movie_id = mg.movie_id
ORDER BY g.genre_name, genre_rank, m.title;

-- Q8: Show daily ticket revenue and its running total for December 2026, ordered by show date.
WITH daily AS (
    SELECT s.show_date, SUM(t.price_paid) AS daily_revenue
    FROM tickets t
    JOIN showtimes s ON s.showtime_id = t.showtime_id
    WHERE s.show_date >= DATE '2026-12-01'
      AND s.show_date <  DATE '2027-01-01'
    GROUP BY s.show_date
)
SELECT show_date, daily_revenue,
       SUM(daily_revenue) OVER (ORDER BY show_date) AS running_total
FROM daily
ORDER BY show_date;

-- Q13: Find customers whose email uses gmail.com or whose last name starts with J (case-insensitive, missing emails handled).
SELECT customer_id, first_name, last_name, email
FROM customers
WHERE LOWER(COALESCE(email, '')) LIKE '%@gmail.com'
   OR LOWER(last_name) LIKE 'j%'
ORDER BY customer_id;

-- Q14: Count weekday versus weekend showtimes in December 2026 using EXTRACT(DOW FROM show_date).
SELECT CASE WHEN EXTRACT(DOW FROM show_date) IN (0, 6) THEN 'Weekend'
            ELSE 'Weekday' END AS day_type,
       COUNT(*) AS showtime_count
FROM showtimes
WHERE show_date >= DATE '2026-12-01'
  AND show_date <  DATE '2027-01-01'
GROUP BY day_type
ORDER BY day_type;
-- Q1. Free seats in each session for a period.
-- One row = one non-cancelled session: capacity, taken seats (all bookings except cancelled and rescheduled) and free seats.
SELECT s.session_id,
       c.name AS center,
       c.city,
       s.starts_at,
       s.capacity,
       COUNT(b.booking_id) AS taken_seats,
       s.capacity - COUNT(b.booking_id) AS free_seats
FROM test_session s
JOIN service_center c
  ON c.center_id = s.center_id
LEFT JOIN booking b
  ON b.session_id = s.session_id
 AND b.status_code NOT IN ('cancelled', 'rescheduled')
WHERE s.cancelled_at IS NULL
  AND s.starts_at >= '2026-11-01'
  AND s.starts_at < '2027-01-01'
GROUP BY s.session_id, c.center_id
ORDER BY s.starts_at;


-- Q2. Attempt history of one candidate.
-- One row = one booking of the candidate: session, status, exam outcome and the new booking if it was rescheduled.
SELECT b.booking_id,
       s.starts_at,
       c.name AS center,
       b.channel_code,
       b.status_code,
       b.cancelled_by,
       o.outcome_code,
       r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s
  ON s.session_id = b.session_id
JOIN service_center c
  ON c.center_id = s.center_id
LEFT JOIN test_outcome o
  ON o.booking_id = b.booking_id
LEFT JOIN reschedule r
  ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 4
ORDER BY b.booked_at;


-- Q3. Pass rate per examiner for one month.
-- One row = one examiner: number of exams with an outcome, how many were passed and the pass rate in percent.
SELECT e.examiner_id,
       e.full_name,
       COUNT(*) AS attempts,
       COUNT(*) FILTER (WHERE o.outcome_code = 'passed') AS passed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE o.outcome_code = 'passed') / COUNT(*), 1) AS pass_rate_pct
FROM test_outcome o
JOIN booking b
  ON b.booking_id = o.booking_id
JOIN test_session s
  ON s.session_id = b.session_id
JOIN examiner e
  ON e.examiner_id = s.examiner_id
WHERE s.starts_at >= '2026-11-01'
  AND s.starts_at < '2026-12-01'
GROUP BY e.examiner_id
ORDER BY pass_rate_pct DESC, e.examiner_id;


-- Q4. Cancellations, no-shows and reschedules per service center per month.
-- One row = one center in one month: all bookings, cancellations by the candidate (not by the center), no-shows and reschedules.
SELECT c.center_id,
       c.name AS center,
       date_trunc('month', s.starts_at)::date AS month,
       COUNT(*) AS bookings,
       COUNT(*) FILTER (WHERE b.status_code = 'cancelled' AND b.cancelled_by = 'candidate') AS cancelled_by_candidate,
       COUNT(*) FILTER (WHERE b.status_code = 'no_show') AS no_shows,
       COUNT(*) FILTER (WHERE b.status_code = 'rescheduled') AS rescheduled
FROM booking b
JOIN test_session s
  ON s.session_id = b.session_id
JOIN service_center c
  ON c.center_id = s.center_id
GROUP BY c.center_id, date_trunc('month', s.starts_at)::date
ORDER BY month, c.center_id;
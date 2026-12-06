-- Index experiment. Run on the large data (02_bulk_seed.sql), step by step.
-- Parameters: Q2 candidate_id = 12345; Q1 period = one day, 2026-11-01.
-- booking_one_active (partial UNIQUE on candidate_id) is part of the model and is never dropped.


-- Step 0. Clean start (run VACUUM on its own)
DROP INDEX IF EXISTS idx_booking_candidate;
DROP INDEX IF EXISTS idx_booking_candidate_booked;
DROP INDEX IF EXISTS idx_booking_booked_candidate;
DROP INDEX IF EXISTS idx_booking_session;
DROP INDEX IF EXISTS idx_session_starts;

VACUUM ANALYZE;

SELECT 'booking' AS table_name, COUNT(*) AS row_count FROM booking
UNION ALL SELECT 'test_session', COUNT(*) FROM test_session
UNION ALL SELECT 'test_outcome', COUNT(*) FROM test_outcome
UNION ALL SELECT 'candidate', COUNT(*) FROM candidate;


-- A0. Q2 result before indexes (must match A5)
SELECT b.booking_id, s.starts_at, c.name AS center, b.channel_code, b.status_code,
       b.cancelled_by, o.outcome_code, r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s ON s.session_id = b.session_id
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN test_outcome o ON o.booking_id = b.booking_id
LEFT JOIN reschedule r ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 12345
ORDER BY b.booked_at;


-- A1. Baseline: only booking_one_active exists; it covers active bookings only, so Q2 cannot use it
EXPLAIN (ANALYZE, BUFFERS)
SELECT b.booking_id, s.starts_at, c.name AS center, b.channel_code, b.status_code,
       b.cancelled_by, o.outcome_code, r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s ON s.session_id = b.session_id
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN test_outcome o ON o.booking_id = b.booking_id
LEFT JOIN reschedule r ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 12345
ORDER BY b.booked_at;


-- A1b. Contrast: booking_one_active is used when the query asks only for active bookings
EXPLAIN (ANALYZE, BUFFERS)
SELECT b.booking_id, b.session_id, b.status_code
FROM booking b
WHERE b.candidate_id = 12345
  AND b.status_code IN ('booked', 'checked_in');


-- A2. Variant 1: (candidate_id)
CREATE INDEX idx_booking_candidate ON booking (candidate_id);
ANALYZE booking;

EXPLAIN (ANALYZE, BUFFERS)
SELECT b.booking_id, s.starts_at, c.name AS center, b.channel_code, b.status_code,
       b.cancelled_by, o.outcome_code, r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s ON s.session_id = b.session_id
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN test_outcome o ON o.booking_id = b.booking_id
LEFT JOIN reschedule r ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 12345
ORDER BY b.booked_at;

DROP INDEX idx_booking_candidate;


-- A3. Variant 2: wrong column order (booked_at, candidate_id)
CREATE INDEX idx_booking_booked_candidate ON booking (booked_at, candidate_id);
ANALYZE booking;

EXPLAIN (ANALYZE, BUFFERS)
SELECT b.booking_id, s.starts_at, c.name AS center, b.channel_code, b.status_code,
       b.cancelled_by, o.outcome_code, r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s ON s.session_id = b.session_id
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN test_outcome o ON o.booking_id = b.booking_id
LEFT JOIN reschedule r ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 12345
ORDER BY b.booked_at;

DROP INDEX idx_booking_booked_candidate;


-- A4. Variant 3: right column order (candidate_id, booked_at), kept
CREATE INDEX idx_booking_candidate_booked ON booking (candidate_id, booked_at);
ANALYZE booking;

EXPLAIN (ANALYZE, BUFFERS)
SELECT b.booking_id, s.starts_at, c.name AS center, b.channel_code, b.status_code,
       b.cancelled_by, o.outcome_code, r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s ON s.session_id = b.session_id
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN test_outcome o ON o.booking_id = b.booking_id
LEFT JOIN reschedule r ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 12345
ORDER BY b.booked_at;


-- A5. Q2 result after the index (compare with A0)
SELECT b.booking_id, s.starts_at, c.name AS center, b.channel_code, b.status_code,
       b.cancelled_by, o.outcome_code, r.new_booking_id AS rescheduled_to
FROM booking b
JOIN test_session s ON s.session_id = b.session_id
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN test_outcome o ON o.booking_id = b.booking_id
LEFT JOIN reschedule r ON r.old_booking_id = b.booking_id
WHERE b.candidate_id = 12345
ORDER BY b.booked_at;


-- B1. Q1 baseline: no index on booking.session_id and test_session.starts_at
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.session_id, c.name AS center, c.city, s.starts_at, s.capacity,
       COUNT(b.booking_id) AS taken_seats,
       s.capacity - COUNT(b.booking_id) AS free_seats
FROM test_session s
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN booking b ON b.session_id = s.session_id AND b.status_code NOT IN ('cancelled', 'rescheduled')
WHERE s.cancelled_at IS NULL
  AND s.starts_at >= '2026-11-01'
  AND s.starts_at < '2026-11-02'
GROUP BY s.session_id, c.center_id
ORDER BY s.starts_at;


-- B2. Q1 + index on booking (session_id)
CREATE INDEX idx_booking_session ON booking (session_id);
ANALYZE booking;

EXPLAIN (ANALYZE, BUFFERS)
SELECT s.session_id, c.name AS center, c.city, s.starts_at, s.capacity,
       COUNT(b.booking_id) AS taken_seats,
       s.capacity - COUNT(b.booking_id) AS free_seats
FROM test_session s
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN booking b ON b.session_id = s.session_id AND b.status_code NOT IN ('cancelled', 'rescheduled')
WHERE s.cancelled_at IS NULL
  AND s.starts_at >= '2026-11-01'
  AND s.starts_at < '2026-11-02'
GROUP BY s.session_id, c.center_id
ORDER BY s.starts_at;


-- B3. Q1 + index on test_session (starts_at)
CREATE INDEX idx_session_starts ON test_session (starts_at);
ANALYZE test_session;

EXPLAIN (ANALYZE, BUFFERS)
SELECT s.session_id, c.name AS center, c.city, s.starts_at, s.capacity,
       COUNT(b.booking_id) AS taken_seats,
       s.capacity - COUNT(b.booking_id) AS free_seats
FROM test_session s
JOIN service_center c ON c.center_id = s.center_id
LEFT JOIN booking b ON b.session_id = s.session_id AND b.status_code NOT IN ('cancelled', 'rescheduled')
WHERE s.cancelled_at IS NULL
  AND s.starts_at >= '2026-11-01'
  AND s.starts_at < '2026-11-02'
GROUP BY s.session_id, c.center_id
ORDER BY s.starts_at;


-- C1. Index cost: disk space
SELECT pg_size_pretty(pg_relation_size('booking')) AS booking_table_size;

SELECT indexrelname AS index_name,
       relname AS table_name,
       pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE relname IN ('booking', 'test_session')
ORDER BY relname, indexrelname;


-- C2. Index cost: insert 20 000 bookings with the new indexes (rolled back)
BEGIN;
EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO booking (candidate_id, session_id, status_code, channel_code, booked_at, closed_at)
SELECT (i % 50000) + 1, (i % 100000) + 1, 'no_show', 'online', now(), now()
FROM generate_series(1, 20000) AS i;
ROLLBACK;


-- C3. Same insert without the new indexes (the drop is rolled back too)
BEGIN;
DROP INDEX idx_booking_candidate_booked;
DROP INDEX idx_booking_session;
EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO booking (candidate_id, session_id, status_code, channel_code, booked_at, closed_at)
SELECT (i % 50000) + 1, (i % 100000) + 1, 'no_show', 'online', now(), now()
FROM generate_series(1, 20000) AS i;
ROLLBACK;

-- Remove dead rows left by C2 and C3 (run on its own)
VACUUM ANALYZE booking;


-- D. Final indexes
-- Kept: booking_one_active (business rule), idx_booking_candidate_booked (Q2),
--       idx_booking_session (Q1, capacity check), idx_session_starts (Q1).
-- Rejected: (candidate_id) alone, (booked_at, candidate_id), index on status_code, indexes for Q3/Q4.
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename IN ('booking', 'test_session')
  AND (indexname LIKE 'idx_%' OR indexname = 'booking_one_active')
ORDER BY indexname;
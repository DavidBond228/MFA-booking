-- centers, eximiner, candidates
INSERT INTO service_center (center_id, name, city) VALUES
    (1, 'ТSC 8041', 'Kyiv'),
    (2, 'ТSC 8043', 'Lviv');

INSERT INTO examiner (examiner_id, full_name) VALUES
    (1, 'Ivan Petrenko'),
    (2, 'Olena Koval');

INSERT INTO candidate (candidate_id, full_name) VALUES
    (1,'David Tepanian'), (2,'Ostap Yakymenko'), (3,'Liubomur Ferii'),
    (4,'Ihor Kucher'), (5,'Nazar Melnyk'), (6,'Olena Kravchuk'),
    (7,'Yurii Polishchuk'), (8,'Kateryna Savchenko');

-- sessions
INSERT INTO test_session (session_id, center_id, examiner_id, starts_at, ends_at, capacity) VALUES
    (10, 1, 1, '2026-03-02 09:00+02', '2026-03-02 12:00+02', 3),
    (11, 1, 1, '2026-03-16 09:00+02', '2026-03-16 12:00+02', 3),
    (12, 2, 2, '2026-03-23 09:00+02', '2026-03-23 12:00+02', 3),
    (13, 1, 1, '2026-04-06 09:00+02', '2026-04-06 12:00+02', 3),
    (14, 2, 2, '2026-05-18 09:00+02', '2026-05-18 12:00+02', 3),
    (15, 1, 1, '2026-05-20 09:00+02', '2026-05-20 12:00+02', 3);


-- bookings and outcome
INSERT INTO booking (booking_id, candidate_id, session_id, status_code, channel_code, booked_at) VALUES
    (1, 1, 10, 'completed', 'online',   '2026-02-27'),
    (2, 2, 10, 'completed', 'terminal', '2026-02-28'),
    (3, 3, 10, 'completed', 'online',   '2026-02-28');

INSERT INTO test_outcome (booking_id, outcome_code, recorded_at) VALUES
    (1, 'passed', '2026-03-02'),
    (2, 'failed', '2026-03-02'),
    (3, 'passed', '2026-03-02');

--  Candidate 2 did not pass, but later passed after 11 days
INSERT INTO booking (booking_id, candidate_id, session_id, status_code, channel_code, booked_at) VALUES
    (4, 2, 12, 'completed', 'online', '2026-03-18');

INSERT INTO test_outcome (booking_id, outcome_code, recorded_at) VALUES
    (4, 'passed', '2026-03-23');

-- absents and cancelletions 
INSERT INTO booking (booking_id, candidate_id, session_id, status_code, channel_code, booked_at) VALUES
    (5, 4, 11, 'completed', 'online', '2026-03-10'),
    (6, 5, 11, 'no_show',   'online', '2026-03-11');

INSERT INTO test_outcome (booking_id, outcome_code, recorded_at) VALUES
    (5, 'failed', '2026-03-16');

INSERT INTO booking (booking_id, candidate_id, session_id, status_code, channel_code, booked_at, cancelled_by) VALUES
    (7, 6, 12, 'cancelled', 'online', '2026-03-18', 'candidate');

-- future bookings 
INSERT INTO booking (booking_id, candidate_id, session_id, status_code, channel_code, booked_at) VALUES
    (8,  4, 13, 'completed', 'online',   '2026-04-01');

INSERT INTO test_outcome (booking_id, outcome_code, recorded_at) VALUES
    (8, 'failed', '2026-04-06');

INSERT INTO booking (booking_id, candidate_id, session_id, status_code, channel_code, booked_at) VALUES
    (9,  7, 14, 'active', 'online',   '2026-05-05'),
    (10, 8, 15, 'active', 'terminal', '2026-05-06'),
    (11, 4, 14, 'active', 'online',   '2026-05-08');
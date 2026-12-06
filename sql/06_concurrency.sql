INSERT INTO service_center(name,city) VALUES ('Race','Kyiv');
INSERT INTO examiner(full_name) VALUES ('Race ex');
INSERT INTO candidate(full_name) VALUES ('Cand A'),('Cand B');
INSERT INTO booking_status(code,label)  VALUES ('booked','Booked')  ON CONFLICT DO NOTHING;
INSERT INTO booking_channel(code,label) VALUES ('online','Online') ON CONFLICT DO NOTHING;
INSERT INTO test_session(center_id,examiner_id,starts_at,ends_at,capacity)
VALUES (1,1, now()+interval '1 day', now()+interval '1 day 1 hour', 1);

-- T1
BEGIN;
SELECT capacity FROM test_session WHERE session_id=1 FOR UPDATE;
INSERT INTO booking(candidate_id,session_id,status_code,channel_code)
SELECT 1,1,'booked','online'
WHERE (SELECT count(*) FROM booking WHERE session_id=1 AND status_code='booked')
      < (SELECT capacity FROM test_session WHERE session_id=1);
COMMIT;

-- T2
BEGIN;
SELECT capacity FROM test_session WHERE session_id=1 FOR UPDATE;
INSERT INTO booking(candidate_id,session_id,status_code,channel_code)
SELECT 2,1,'booked','online'
WHERE (SELECT count(*) FROM booking WHERE session_id=1 AND status_code='booked')
      < (SELECT capacity FROM test_session WHERE session_id=1);
COMMIT;


SELECT count(*) AS bookings FROM booking WHERE session_id=1 AND status_code='booked';
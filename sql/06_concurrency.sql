INSERT INTO booking_status(code,label)  VALUES ('booked','Booked')  ON CONFLICT DO NOTHING;
INSERT INTO booking_channel(code,label) VALUES ('online','Online') ON CONFLICT DO NOTHING;
INSERT INTO service_center(name,city) VALUES ('Race','Kyiv') RETURNING center_id \gset
INSERT INTO examiner(full_name) VALUES ('Race ex') RETURNING examiner_id \gset
INSERT INTO candidate(full_name) VALUES ('Cand A') RETURNING candidate_id AS cand_a \gset
INSERT INTO candidate(full_name) VALUES ('Cand B') RETURNING candidate_id AS cand_b \gset
INSERT INTO test_session(center_id,examiner_id,starts_at,ends_at,capacity)
VALUES (:center_id, :examiner_id, now()+interval '1 day', now()+interval '1 day 1 hour', 1) RETURNING session_id \gset

-- T1: 
BEGIN;
SELECT capacity FROM test_session WHERE session_id=:session_id FOR UPDATE;
INSERT INTO booking(candidate_id,session_id,status_code,channel_code)
SELECT :cand_a,:session_id,'booked','online'
WHERE (SELECT count(*) FROM booking WHERE session_id=:session_id AND status_code='booked')
      < (SELECT capacity FROM test_session WHERE session_id=:session_id);
COMMIT;

-- T2:  
BEGIN;
SELECT capacity FROM test_session WHERE session_id=:session_id FOR UPDATE;
INSERT INTO booking(candidate_id,session_id,status_code,channel_code)
SELECT :cand_b,:session_id,'booked','online'
WHERE (SELECT count(*) FROM booking WHERE session_id=:session_id AND status_code='booked')
      < (SELECT capacity FROM test_session WHERE session_id=:session_id);
COMMIT;


SELECT count(*) AS bookings FROM booking WHERE session_id=:session_id AND status_code='booked';
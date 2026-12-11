INSERT INTO booking_status(code,label)  VALUES ('booked','Booked'),('cancelled','Cancelled') ON CONFLICT DO NOTHING;
INSERT INTO booking_channel(code,label) VALUES ('online','Online') ON CONFLICT DO NOTHING;
INSERT INTO service_center(name,city)   VALUES ('Demo','Kyiv') RETURNING center_id \gset
INSERT INTO examiner(full_name)         VALUES ('Demo examiner') RETURNING examiner_id \gset
INSERT INTO candidate(full_name)        VALUES ('Demo candidate') RETURNING candidate_id \gset
INSERT INTO test_session(center_id,examiner_id,starts_at,ends_at,capacity)
VALUES (:center_id, :examiner_id, now()+interval '1 day', now()+interval '1 day 1 hour', 2) RETURNING session_id \gset


BEGIN;
  SELECT capacity FROM test_session WHERE session_id = :session_id FOR UPDATE;   -- lock ("key")
  SELECT count(*) AS taken_before FROM booking WHERE session_id = :session_id AND status_code = 'booked';
  INSERT INTO booking (candidate_id, session_id, status_code, channel_code)
  VALUES (:candidate_id, :session_id, 'booked', 'online');
COMMIT;
SELECT count(*) AS taken_after_commit FROM booking WHERE session_id = :session_id AND status_code = 'booked';

SELECT count(*) AS before FROM booking WHERE session_id = :session_id AND status_code = 'booked';
BEGIN;
  INSERT INTO booking (candidate_id, session_id, status_code, channel_code)
  VALUES (:candidate_id, :session_id, 'booked', 'online');
  SELECT count(*) AS inside_tx FROM booking WHERE session_id = :session_id AND status_code = 'booked';
ROLLBACK;
SELECT count(*) AS after_rollback FROM booking WHERE session_id = :session_id AND status_code = 'booked';
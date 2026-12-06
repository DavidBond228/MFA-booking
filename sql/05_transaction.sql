INSERT INTO booking_status(code,label)  VALUES ('booked','Booked'),('cancelled','Cancelled') ON CONFLICT DO NOTHING;
INSERT INTO booking_channel(code,label) VALUES ('online','Online') ON CONFLICT DO NOTHING;
INSERT INTO service_center(name,city)   VALUES ('Demo','Kyiv');
INSERT INTO examiner(full_name)         VALUES ('Demo examiner');
INSERT INTO candidate(full_name)        VALUES ('Demo candidate');
INSERT INTO test_session(center_id,examiner_id,starts_at,ends_at,capacity)
VALUES (1,1, now()+interval '1 day', now()+interval '1 day 1 hour', 2);


BEGIN;
  SELECT capacity FROM test_session WHERE session_id = 1 FOR UPDATE;   -- lock ("key")
  SELECT count(*) AS taken_before FROM booking WHERE session_id = 1 AND status_code = 'booked';
  INSERT INTO booking (candidate_id, session_id, status_code, channel_code)
  VALUES (1, 1, 'booked', 'online');
COMMIT;
SELECT count(*) AS taken_after_commit FROM booking WHERE session_id = 1 AND status_code = 'booked';

SELECT count(*) AS before FROM booking WHERE session_id = 1 AND status_code = 'booked';
BEGIN;
  INSERT INTO booking (candidate_id, session_id, status_code, channel_code)
  VALUES (1, 1, 'booked', 'online');
  SELECT count(*) AS inside_tx FROM booking WHERE session_id = 1 AND status_code = 'booked';
ROLLBACK;
SELECT count(*) AS after_rollback FROM booking WHERE session_id = 1 AND status_code = 'booked';
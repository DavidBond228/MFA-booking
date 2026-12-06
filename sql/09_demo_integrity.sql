-- 
INSERT INTO booking_status (code,label) VALUES
  ('booked','Booked'),('checked_in','Checked in'),('completed','Completed'),
  ('cancelled','Cancelled'),('no_show','No show') ON CONFLICT DO NOTHING;
INSERT INTO booking_channel (code,label) VALUES
  ('online','E-queue'),('terminal','Terminal') ON CONFLICT DO NOTHING;
INSERT INTO outcome_type (code,label) VALUES
  ('passed','Passed'),('failed','Failed') ON CONFLICT DO NOTHING;
INSERT INTO service_center (center_id,name,city) VALUES (100,'Demo','Kyiv') ON CONFLICT DO NOTHING;
INSERT INTO examiner (examiner_id,full_name) VALUES (100,'Demo examiner') ON CONFLICT DO NOTHING;
INSERT INTO candidate (candidate_id,full_name) VALUES
  (101,'Demo A'),(102,'Demo B'),(103,'Demo C'),(104,'Demo D') ON CONFLICT DO NOTHING;
INSERT INTO test_session (session_id,center_id,examiner_id,starts_at,ends_at,capacity) VALUES
  (110,100,100,'2026-03-02 09:00+02','2026-03-02 12:00+02',2),
  (120,100,100,'2026-03-03 09:00+02','2026-03-03 12:00+02',50),
  (121,100,100,'2026-03-05 09:00+02','2026-03-05 12:00+02',50),
  (122,100,100,'2026-03-10 09:00+02','2026-03-10 12:00+02',50),
  (123,100,100,'2026-03-15 09:00+02','2026-03-15 12:00+02',50),
  (124,100,100,'2026-03-20 09:00+02','2026-03-20 12:00+02',50),
  (130,100,100,'2026-04-01 09:00+02','2026-04-01 12:00+02',50),
  (131,100,100,'2026-04-06 09:00+02','2026-04-06 12:00+02',50) ON CONFLICT DO NOTHING;

-- ПРАВИЛО 1
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code) VALUES (201,101,110,'booked','online');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code) VALUES (202,102,110,'booked','terminal');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code) VALUES (203,103,110,'booked','online');   

-- ПРАВИЛО 2
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at) VALUES (204,104,120,'booked','online','2026-03-03');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at) VALUES (205,104,121,'booked','online','2026-03-05');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at) VALUES (206,104,122,'booked','online','2026-03-10');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at) VALUES (207,104,123,'booked','online','2026-03-15');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at) VALUES (208,104,124,'booked','online','2026-03-20');  

-- ПРАВИЛО 3
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,checked_in_at,closed_at)
  VALUES (500,101,130,'completed','online','2026-03-28','2026-04-01 09:00+02','2026-04-01 12:00+02');
INSERT INTO test_outcome (booking_id,outcome_code,recorded_at) VALUES (500,'failed','2026-04-01');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code) VALUES (209,101,131,'booked','online');  
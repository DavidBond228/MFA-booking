
INSERT INTO booking_status (code,label) VALUES
  ('booked','Booked'),('checked_in','Checked in'),('completed','Completed'),
  ('cancelled','Cancelled'),('no_show','No show');
INSERT INTO booking_channel (code,label) VALUES
  ('online','E-queue (web/app)'),('terminal','Self-service terminal');
INSERT INTO outcome_type (code,label) VALUES
  ('passed','Passed'),('failed','Failed');
INSERT INTO service_center (center_id,name,city) VALUES (1,'TSC 8041','Kyiv'),(2,'TSC 8043','Lviv');
INSERT INTO examiner (examiner_id,full_name) VALUES (1,'Ivan Petrenko'),(2,'Olena Koval');
INSERT INTO candidate (candidate_id,full_name) VALUES
  (1,'David Tepanian'),(2,'Ostap Yakymenko'),(3,'Liubomyr Ferii'),(4,'Ihor Kucher'),
  (5,'Nazar Melnyk'),(6,'Olena Kravchuk'),(7,'Yurii Polishchuk'),(8,'Kateryna Savchenko');
INSERT INTO test_session (session_id,center_id,examiner_id,starts_at,ends_at,capacity) VALUES
  (10,1,1,'2026-03-02 09:00+02','2026-03-02 12:00+02',3),
  (11,1,1,'2026-03-16 09:00+02','2026-03-16 12:00+02',3),
  (12,2,2,'2026-03-23 09:00+02','2026-03-23 12:00+02',3),
  (13,1,1,'2026-04-06 09:00+02','2026-04-06 12:00+02',3),
  (14,2,2,'2026-05-18 09:00+02','2026-05-18 12:00+02',3),
  (15,1,1,'2026-05-20 09:00+02','2026-05-20 12:00+02',3);

INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,checked_in_at,closed_at) VALUES
  (1,1,10,'completed','online',  '2026-02-27','2026-03-02 09:00+02','2026-03-02 12:00+02'),
  (2,2,10,'completed','terminal','2026-02-28','2026-03-02 09:00+02','2026-03-02 12:00+02'),
  (3,3,10,'completed','online',  '2026-02-28','2026-03-02 09:00+02','2026-03-02 12:00+02');
INSERT INTO test_outcome (booking_id,outcome_code,recorded_at) VALUES
  (1,'passed','2026-03-02'),(2,'failed','2026-03-02'),(3,'passed','2026-03-02');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,checked_in_at,closed_at) VALUES
  (4,2,12,'completed','online','2026-03-18','2026-03-23 09:00+02','2026-03-23 12:00+02');

INSERT INTO test_outcome (booking_id,outcome_code,recorded_at) VALUES (4,'passed','2026-03-23');
INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,checked_in_at,closed_at) VALUES
  (5,4,11,'completed','online','2026-03-10','2026-03-16 09:00+02','2026-03-16 12:00+02');

INSERT INTO test_outcome (booking_id,outcome_code,recorded_at) VALUES (5,'failed','2026-03-16');

INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,closed_at) VALUES
  (6,5,11,'no_show','online','2026-03-11','2026-03-16 12:00+02');

INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,closed_at,cancelled_by) VALUES
  (7,6,12,'cancelled','online','2026-03-18','2026-03-20 10:00+02','candidate');

INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at,checked_in_at,closed_at) VALUES
  (8,4,13,'completed','online','2026-04-01','2026-04-06 09:00+02','2026-04-06 12:00+02');
INSERT INTO test_outcome (booking_id,outcome_code,recorded_at) VALUES (8,'failed','2026-04-06');

INSERT INTO booking (booking_id,candidate_id,session_id,status_code,channel_code,booked_at) VALUES
  (9,7,14,'booked','online','2026-05-05'),
  (10,8,15,'booked','terminal','2026-05-06'),
  (11,4,14,'booked','online','2026-05-08');


SELECT setval(('service_center_center_id_seq'), (SELECT MAX(center_id) FROM service_center));
SELECT setval(('booking_booking_id_seq'), (SELECT MAX(booking_id) FROM booking));
SELECT setval(('examiner_examiner_id_seq'), (SELECT MAX(examiner_id) FROM examiner));
SELECT setval(('test_session_session_id_seq'), (SELECT MAX(session_id) FROM test_session));
SELECT setval(('candidate_candidate_id_seq'), (SELECT MAX(candidate_id) FROM candidate));




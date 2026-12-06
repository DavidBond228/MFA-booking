-- A specific candidate wants to reshedule his booking 
BEGIN;

UPDATE booking
SET status_code = 'cancelled',
    cancelled_by = 'scheduler',
    closed_at = now()
WHERE booking_id = 9;

INSERT INTO booking (booking_id, candidate_id, session_id, 
                      status_code, channel_code, booked_at) VALUES
                    (20, 7, 15, 'booked', 'online', '2026-05-10');
INSERT INTO reschedule (old_booking_id, new_booking_id) VALUES
                      (9, 20)

COMMIT;
ROLLBACK;


-- check
SELECT * FROM reschedule;
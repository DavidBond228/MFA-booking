-- Rule 1: amount of active bookings has to be lower or equal to capacity
CREATE OR REPLACE FUNCTION check_capacity() RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT COUNT(*) FROM booking
         WHERE session_id = NEW.session_id AND status_code IN ('booked', 'checked_in'))
       >= (SELECT capacity FROM test_session WHERE session_id = NEW.session_id)
    THEN
        RAISE EXCEPTION 'session % is full', NEW.session_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_capacity
BEFORE INSERT ON booking
FOR EACH ROW
WHEN (NEW.status_code = 'booked')
EXECUTE FUNCTION check_capacity();
-- Rule 2: Maximum 4 bookings for one month per candidate cancelled orders does not count 
CREATE OR REPLACE FUNCTION monthly_limit() RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT COUNT(*) FROM booking 
        WHERE candidate_id = NEW.candidate_id
        AND status_code <> 'cancelled'
        AND date_trunc('month', booked_at) = date_trunc('month', NEW.booked_at)) >= 4
    THEN RAISE EXCEPTION 'candidate % has exceeded his/her monthly limit', NEW.candidate_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_limit
BEFORE INSERT ON booking 
FOR EACH ROW 
EXECUTE FUNCTION monthly_limit();
-- Rule 3: New session can be created only after 11 days after failed attempt 
CREATE OR REPLACE FUNCTION check_11days_rule() RETURNS trigger AS $$
BEGIN
    IF (SELECT starts_at::date FROM test_session WHERE session_id = NEW.session_id) <=
       (SELECT max(s.starts_at::date) + 10
             FROM booking b
             JOIN test_outcome o ON o.booking_id = b.booking_id
             JOIN test_session s ON s.session_id = b.session_id
            WHERE b.candidate_id = NEW.candidate_id
              AND o.outcome_code = 'failed')
    THEN RAISE EXCEPTION '11 day rule, you can not create a new booking yet';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_11daysrule
BEFORE INSERT ON booking
FOR EACH ROW 
EXECUTE FUNCTION check_11days_rule();
        
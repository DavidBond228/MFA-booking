CREATE TABLE "service_center" (
  "center_id" SERIAL PRIMARY KEY,
  "name" text NOT NULL,
  "city" text NOT NULL
);

CREATE TABLE "candidate" (
  "candidate_id" SERIAL PRIMARY KEY,
  "full_name" text NOT NULL,
  "theory_passed" boolean NOT NULL DEFAULT false,
  "practical_training_completed" boolean NOT NULL DEFAULT false
);

CREATE TABLE "examiner" (
  "examiner_id" SERIAL PRIMARY KEY,
  "full_name" text NOT NULL
);

CREATE TABLE "booking_status" (
  "code" text PRIMARY KEY,
  "label" text NOT NULL
);

CREATE TABLE "booking_channel" (
  "code" text PRIMARY KEY,
  "label" text NOT NULL
);

CREATE TABLE "outcome_type" (
  "code" text PRIMARY KEY,
  "label" text NOT NULL
);

CREATE TABLE "test_session" (
  "session_id" SERIAL PRIMARY KEY,
  "center_id" integer NOT NULL,
  "examiner_id" integer NOT NULL,
  "starts_at" timestamptz NOT NULL,
  "ends_at" timestamptz NOT NULL,
  "capacity" integer NOT NULL,
  "cancelled_at" timestamptz,
  CONSTRAINT session_time_valid CHECK (ends_at > starts_at),
  CONSTRAINT session_capacity_positive CHECK (capacity > 0)
);

CREATE TABLE "booking" (
  "booking_id" SERIAL PRIMARY KEY,
  "candidate_id" integer NOT NULL,
  "session_id" integer NOT NULL,
  "status_code" text NOT NULL,
  "channel_code" text NOT NULL,
  "booked_at" timestamptz NOT NULL DEFAULT (now()),
  "checked_in_at" timestamptz,
  "closed_at" timestamptz,
  "cancelled_by" text,
  CONSTRAINT chk_checked_in CHECK ((status_code IN ('checked_in', 'completed')) = (checked_in_at IS NOT NULL)),
  CONSTRAINT chk_closed     CHECK ((status_code IN ('booked', 'checked_in')) = (closed_at IS NULL)),
  CONSTRAINT chk_cancelled  CHECK ((status_code = 'cancelled') = (cancelled_by IS NOT NULL)),
  CONSTRAINT chk_cancel_by  CHECK (cancelled_by IS NULL OR cancelled_by IN ('candidate', 'scheduler')),
  CONSTRAINT chk_checkin_ts CHECK (checked_in_at IS NULL OR checked_in_at >= booked_at),
  CONSTRAINT chk_closed_ts  CHECK (closed_at IS NULL OR closed_at >= COALESCE(checked_in_at, booked_at))
);

CREATE TABLE "test_outcome" (
  "booking_id" integer PRIMARY KEY,
  "outcome_code" text NOT NULL,
  "recorded_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "reschedule" (
  "old_booking_id" integer PRIMARY KEY,
  "new_booking_id" integer NOT NULL UNIQUE,
  "rescheduled_at" timestamptz NOT NULL DEFAULT (now()),
  CONSTRAINT chk_resched_distinct CHECK (old_booking_id <> new_booking_id)
);

ALTER TABLE "test_session" ADD FOREIGN KEY ("center_id")   REFERENCES "service_center" ("center_id");
ALTER TABLE "test_session" ADD FOREIGN KEY ("examiner_id") REFERENCES "examiner" ("examiner_id");
ALTER TABLE "booking" ADD FOREIGN KEY ("candidate_id") REFERENCES "candidate" ("candidate_id");
ALTER TABLE "booking" ADD FOREIGN KEY ("session_id")   REFERENCES "test_session" ("session_id");
ALTER TABLE "booking" ADD FOREIGN KEY ("status_code")  REFERENCES "booking_status" ("code");
ALTER TABLE "booking" ADD FOREIGN KEY ("channel_code") REFERENCES "booking_channel" ("code");
ALTER TABLE "test_outcome" ADD FOREIGN KEY ("booking_id")   REFERENCES "booking" ("booking_id");
ALTER TABLE "test_outcome" ADD FOREIGN KEY ("outcome_code") REFERENCES "outcome_type" ("code");
ALTER TABLE "reschedule" ADD FOREIGN KEY ("old_booking_id") REFERENCES "booking" ("booking_id");
ALTER TABLE "reschedule" ADD FOREIGN KEY ("new_booking_id") REFERENCES "booking" ("booking_id");
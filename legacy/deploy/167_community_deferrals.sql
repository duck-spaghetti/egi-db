BEGIN;
CREATE TABLE community.deferrals(
 finding text PRIMARY KEY,
 actor text NOT NULL,
 deferred_at timestamptz NOT NULL DEFAULT now()
);
COMMIT;

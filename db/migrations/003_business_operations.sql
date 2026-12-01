-- Business-specific behaviour for the shared Joe number. All data remains
-- isolated inside the joe schema and is keyed by workspace.

BEGIN;

CREATE TABLE IF NOT EXISTS joe.workspace_settings (
  workspace_id uuid PRIMARY KEY REFERENCES joe.workspaces(id) ON DELETE CASCADE,
  business_description text,
  services jsonb NOT NULL DEFAULT '[]'::jsonb,
  faqs jsonb NOT NULL DEFAULT '[]'::jsonb,
  business_hours jsonb NOT NULL DEFAULT '{"start":"10:00","end":"18:00","days":[1,2,3,4,5,6]}'::jsonb,
  owner_whatsapp_jid text,
  handoff_enabled boolean NOT NULL DEFAULT true,
  default_booking_minutes smallint NOT NULL DEFAULT 30 CHECK (default_booking_minutes BETWEEN 5 AND 240),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS joe.lead_handoffs (
  id uuid PRIMARY KEY,
  workspace_id uuid NOT NULL REFERENCES joe.workspaces(id) ON DELETE CASCADE,
  contact_id uuid NOT NULL REFERENCES joe.contacts(id) ON DELETE CASCADE,
  reason text NOT NULL,
  summary text NOT NULL,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'acknowledged', 'closed')),
  notified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS lead_handoffs_workspace_status_idx
  ON joe.lead_handoffs(workspace_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS calendar_events_workspace_times_idx
  ON joe.calendar_events(workspace_id, starts_at, ends_at)
  WHERE status = 'created';

COMMIT;
